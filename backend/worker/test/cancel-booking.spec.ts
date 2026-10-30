import { env } from "cloudflare:test";
import { beforeEach, describe, expect, it } from "vitest";

import { getActiveSlot } from "../src/catalog";
import { cancelConfirmedBooking, type CancelBookingResult } from "../src/cancel";

const db = (env as unknown as { DB: D1Database }).DB;

const NOW = { date: "2026-10-19", time: "12:00" };
const TOKEN = "tok-cancel-0123456789abcdef0123456789abcdef";

beforeEach(async () => {
  await db.batch([
    db.prepare("DELETE FROM payment_attempts"),
    db.prepare("DELETE FROM booking_items"),
    db.prepare("DELETE FROM bookings"),
    db.prepare("DELETE FROM visit_slots"),
    db.prepare("DELETE FROM ticket_types"),
  ]);

  await db
    .prepare(
      `INSERT INTO ticket_types
         (id, nationality_category, visitor_type, name_ar, name_en,
          price_piasters, is_active)
       VALUES ('t_adult', 'egyptian', 'adult', 'بالغ', 'Adult', 10000, 1)`,
    )
    .run();
  await db
    .prepare(
      `INSERT INTO visit_slots (id, visit_date, start_time, capacity, is_active)
       VALUES ('s-future', '2026-10-25', '13:00', 1, 1),
              ('s-past', '2026-10-10', '13:00', 10, 1),
              ('s-today-started', '2026-10-19', '11:00', 10, 1),
              ('s-today-later', '2026-10-19', '15:00', 10, 1)`,
    )
    .run();
});

async function seedConfirmedBooking(
  bookingId: string,
  userId: string,
  slotId: string,
): Promise<void> {
  // The confirmation guard requires going through a live pending hold.
  await db
    .prepare(
      `INSERT INTO bookings
         (booking_id, user_id, slot_id, visitor_count, total_piasters,
          currency, status, payment_status, hold_expires_at, ticket_token)
       VALUES (?1, ?2, ?3, 1, 10000, 'EGP', 'pending', 'not_started',
               9999999999, NULL)`,
    )
    .bind(bookingId, userId, slotId)
    .run();
  await db
    .prepare(
      `UPDATE bookings
       SET status = 'confirmed', payment_status = 'paymob_test_succeeded',
           ticket_token = ?2
       WHERE booking_id = ?1`,
    )
    .bind(bookingId, TOKEN)
    .run();
}

function assertOk(
  result: CancelBookingResult,
): asserts result is Extract<CancelBookingResult, { ok: true }> {
  expect(result.ok).toBe(true);
  if (!result.ok) throw new Error(result.error);
}

describe("cancelConfirmedBooking", () => {
  it("cancels an eligible confirmed booking and frees the slot capacity", async () => {
    await seedConfirmedBooking("b-1", "user-1", "s-future");
    // Capacity 1 is fully consumed by the confirmed booking.
    expect((await getActiveSlot(db, "s-future"))?.remaining).toBe(0);

    const result = await cancelConfirmedBooking(db, "user-1", "b-1", NOW);
    assertOk(result);
    expect(result.bookingId).toBe("b-1");

    const row = await db
      .prepare(
        `SELECT status, ticket_token FROM bookings WHERE booking_id = 'b-1'`,
      )
      .first<{ status: string; ticket_token: string | null }>();
    expect(row?.status).toBe("cancelled");

    // The freed capacity is available again.
    expect((await getActiveSlot(db, "s-future"))?.remaining).toBe(1);
  });

  it("rejects another user's booking", async () => {
    await seedConfirmedBooking("b-1", "user-1", "s-future");

    const result = await cancelConfirmedBooking(db, "user-2", "b-1", NOW);
    expect(result).toEqual({ ok: false, status: 403, error: "forbidden" });
  });

  it("rejects non-confirmed bookings", async () => {
    await db
      .prepare(
        `INSERT INTO bookings
           (booking_id, user_id, slot_id, visitor_count, total_piasters,
            currency, status, payment_status, hold_expires_at, ticket_token)
         VALUES ('b-pending', 'user-1', 's-future', 1, 10000, 'EGP',
                 'pending', 'not_started', 9999999999, NULL)`,
      )
      .run();

    const result = await cancelConfirmedBooking(db, "user-1", "b-pending", NOW);
    expect(result).toEqual({
      ok: false,
      status: 409,
      error: "booking_not_cancellable",
    });
  });

  it("rejects bookings whose visit date has passed", async () => {
    await seedConfirmedBooking("b-past", "user-1", "s-past");

    const result = await cancelConfirmedBooking(db, "user-1", "b-past", NOW);
    expect(result).toEqual({
      ok: false,
      status: 409,
      error: "visit_already_started",
    });
  });

  it("rejects bookings whose time slot already started today", async () => {
    await seedConfirmedBooking("b-started", "user-1", "s-today-started");

    const result = await cancelConfirmedBooking(
      db,
      "user-1",
      "b-started",
      NOW,
    );
    expect(result).toEqual({
      ok: false,
      status: 409,
      error: "visit_already_started",
    });
  });

  it("allows cancelling a later slot on the same day", async () => {
    await seedConfirmedBooking("b-later", "user-1", "s-today-later");

    const result = await cancelConfirmedBooking(db, "user-1", "b-later", NOW);
    assertOk(result);
  });

  it("rejects used (checked-in) bookings", async () => {
    await seedConfirmedBooking("b-used", "user-1", "s-future");
    await db
      .prepare(
        `UPDATE bookings SET checked_in_at = unixepoch()
         WHERE booking_id = 'b-used'`,
      )
      .run();

    const result = await cancelConfirmedBooking(db, "user-1", "b-used", NOW);
    expect(result).toEqual({
      ok: false,
      status: 409,
      error: "booking_already_used",
    });
  });

  it("returns 404 for unknown bookings", async () => {
    const result = await cancelConfirmedBooking(db, "user-1", "nope", NOW);
    expect(result).toEqual({
      ok: false,
      status: 404,
      error: "booking_not_found",
    });
  });
});
