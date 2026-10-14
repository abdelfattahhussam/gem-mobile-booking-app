import { env } from "cloudflare:test";
import { beforeEach, describe, expect, it } from "vitest";
import {
  listTicketTypes,
  listUpcomingSlots,
  type CairoNow,
} from "../src/catalog";
import { buildQuote } from "../src/pricing";

const db = (env as unknown as { DB: D1Database }).DB;

const NOW: CairoNow = { date: "2026-10-14", time: "12:00" };
const FUTURE_DATE = "2099-01-01";
const PAST_DATE = "2000-01-01";
beforeEach(async () => {
  // Children first: foreign keys use ON DELETE RESTRICT.
  await db.batch([
    db.prepare("DELETE FROM payment_attempts"),
    db.prepare("DELETE FROM booking_items"),
    db.prepare("DELETE FROM bookings"),
    db.prepare("DELETE FROM visit_slots"),
    db.prepare("DELETE FROM ticket_types"),
  ]);
});

async function addSlot(
  id: string,
  date: string,
  capacity: number,
  active = 1,
): Promise<void> {
  await db
    .prepare(
      `INSERT INTO visit_slots (id, visit_date, start_time, capacity, is_active)
       VALUES (?1, ?2, '11:00', ?3, ?4)`,
    )
    .bind(id, date, capacity, active)
    .run();
}

async function addType(
  id: string,
  category: string,
  visitor: string,
  price: number,
  active = 1,
): Promise<void> {
  await db
    .prepare(
      `INSERT INTO ticket_types
         (id, nationality_category, visitor_type, name_ar, name_en,
          price_piasters, is_active)
       VALUES (?1, ?2, ?3, 'اسم', 'Name', ?4, ?5)`,
    )
    .bind(id, category, visitor, price, active)
    .run();
}

// Inserts a pending hold. expiresInSeconds < 0 means already expired.
async function addHold(
  bookingId: string,
  slotId: string,
  visitors: number,
  expiresInSeconds: number,
): Promise<void> {
  await db
    .prepare(
      `INSERT INTO bookings
         (booking_id, user_id, slot_id, visitor_count, total_piasters,
          status, hold_expires_at)
       VALUES (?1, 'user-1', ?2, ?3, 0, 'pending', unixepoch() + ?4)`,
    )
    .bind(bookingId, slotId, visitors, expiresInSeconds)
    .run();
}

function request(slotId: string, items: [string, number][]) {
  return {
    slotId,
    items: items.map(([ticketTypeId, quantity]) => ({
      ticketTypeId,
      quantity,
    })),
  };
}

describe("buildQuote on a real D1 database", () => {
  it("calculates the total from database prices", async () => {
    await addSlot("s1", FUTURE_DATE, 100);
    await addType("t_eg_adult", "egyptian", "adult", 10000);
    await addType("t_arab_adult", "arab", "adult", 40000);

    const result = await buildQuote(
      db,
      request("s1", [
        ["t_eg_adult", 2],
        ["t_arab_adult", 1],
      ]),
      NOW,
    );

    if (!result.ok) throw new Error(result.error);

    expect(result.quote.slotId).toBe("s1");
    expect(result.quote.totalPiasters).toBe(60000);
    expect(result.quote.subtotalPiasters).toBe(60000);
    expect(result.quote.discountPiasters).toBe(0);
    expect(result.quote.visitorCount).toBe(3);
    expect(result.quote.remainingCapacity).toBe(100);
    expect(result.quote.reservesSeats).toBe(false);
    expect(result.quote.items[0]?.lineTotalPiasters).toBe(20000);
  });

  it("supports free tickets", async () => {
    await addSlot("s1", FUTURE_DATE, 100);
    await addType("t_eg_child", "egyptian", "child", 0);

    const result = await buildQuote(db, request("s1", [["t_eg_child", 3]]), NOW);

    if (!result.ok) throw new Error(result.error);
    expect(result.quote.totalPiasters).toBe(0);
  });

  it("rejects an unknown or inactive slot", async () => {
    await addType("t_eg_adult", "egyptian", "adult", 10000);
    await addSlot("s_off", FUTURE_DATE, 100, 0);

    for (const slotId of ["missing", "s_off"]) {
      const result = await buildQuote(
        db,
        request(slotId, [["t_eg_adult", 1]]),
        NOW,
      );
      expect(result).toMatchObject({
        ok: false,
        status: 404,
        error: "slot_not_found",
      });
    }
  });

  it("rejects a slot in the past", async () => {
    await addSlot("s_past", PAST_DATE, 100);
    await addType("t_eg_adult", "egyptian", "adult", 10000);

    const result = await buildQuote(
      db,
      request("s_past", [["t_eg_adult", 1]]),
      NOW,
    );

    expect(result).toMatchObject({
      ok: false,
      status: 409,
      error: "slot_in_past",
    });
  });

  it("rejects unknown or inactive ticket types", async () => {
    await addSlot("s1", FUTURE_DATE, 100);
    await addType("t_off", "egyptian", "adult", 10000, 0);

    for (const typeId of ["nope", "t_off"]) {
      const result = await buildQuote(db, request("s1", [[typeId, 1]]), NOW);
      expect(result).toMatchObject({
        ok: false,
        status: 422,
        error: "ticket_type_not_available",
      });
    }
  });

  it("rejects when the request exceeds remaining capacity", async () => {
    await addSlot("s_small", FUTURE_DATE, 5);
    await addType("t_eg_adult", "egyptian", "adult", 10000);

    const result = await buildQuote(
      db,
      request("s_small", [["t_eg_adult", 6]]),
      NOW,
    );

    expect(result).toMatchObject({
      ok: false,
      status: 409,
      error: "insufficient_capacity",
      remaining: 5,
    });
  });

  it("counts a live hold against capacity", async () => {
    await addSlot("s_hold", FUTURE_DATE, 10);
    await addType("t_eg_adult", "egyptian", "adult", 10000);
    await addHold("b1", "s_hold", 8, 600);

    const tooMany = await buildQuote(
      db,
      request("s_hold", [["t_eg_adult", 3]]),
      NOW,
    );
    expect(tooMany).toMatchObject({
      ok: false,
      error: "insufficient_capacity",
      remaining: 2,
    });

    const fits = await buildQuote(
      db,
      request("s_hold", [["t_eg_adult", 2]]),
      NOW,
    );
    expect(fits.ok).toBe(true);
  });

  it("does not count an expired hold", async () => {
    await addSlot("s_exp", FUTURE_DATE, 10);
    await addType("t_eg_adult", "egyptian", "adult", 10000);
    await addHold("b_expired", "s_exp", 8, -60);

    const result = await buildQuote(
      db,
      request("s_exp", [["t_eg_adult", 10]]),
      NOW,
    );

    if (!result.ok) throw new Error(result.error);
    expect(result.quote.remainingCapacity).toBe(10);
  });

  it("counts a confirmed booking against capacity", async () => {
    await addSlot("s_conf", FUTURE_DATE, 10);
    await addType("t_eg_adult", "egyptian", "adult", 10000);
    await addHold("b_conf", "s_conf", 7, 600);

    await db
      .prepare(
        `UPDATE bookings
         SET status = 'confirmed',
             payment_status = 'mock_succeeded',
             ticket_token = ?1
         WHERE booking_id = 'b_conf'`,
      )
      .bind("a".repeat(40))
      .run();

    const result = await buildQuote(
      db,
      request("s_conf", [["t_eg_adult", 4]]),
      NOW,
    );

    expect(result).toMatchObject({
      ok: false,
      error: "insufficient_capacity",
      remaining: 3,
    });
  });
});

describe("catalog queries on a real D1 database", () => {
  it("lists only active ticket types", async () => {
    await addType("t_on", "egyptian", "adult", 10000);
    await addType("t_off", "arab", "adult", 40000, 0);

    const ids = (await listTicketTypes(db)).map((row) => row.id);

    expect(ids).toContain("t_on");
    expect(ids).not.toContain("t_off");
  });

  it("lists only future active slots with remaining capacity", async () => {
    await addSlot("s_future", FUTURE_DATE, 10);
    await addSlot("s_past", PAST_DATE, 10);
    await addSlot("s_off", FUTURE_DATE.replace("01-01", "01-02"), 10, 0);
    await addHold("b1", "s_future", 4, 600);
    await addHold("b2", "s_future", 3, -60);

    const slots = await listUpcomingSlots(db, NOW);
    const future = slots.find((slot) => slot.id === "s_future");

    expect(future?.remaining).toBe(6);
    expect(slots.some((slot) => slot.id === "s_past")).toBe(false);
    expect(slots.some((slot) => slot.id === "s_off")).toBe(false);
  });
});