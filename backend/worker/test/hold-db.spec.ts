import {
  env,
  createExecutionContext,
  waitOnExecutionContext,
} from "cloudflare:test";
import { beforeEach, describe, expect, it } from "vitest";

import worker from "../src/index";
import { getActiveSlot, type CairoNow } from "../src/catalog";
import {
  MAX_LIVE_HOLDS_PER_USER,
  createHold,
  parseHoldRequest,
  type HoldRequest,
} from "../src/holds";

const db = (env as unknown as { DB: D1Database }).DB;
const IncomingRequest = Request<unknown, IncomingRequestCfProperties>;

const NOW: CairoNow = { date: "2026-10-14", time: "12:00" };
const FUTURE_DATE = "2099-01-01";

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
       VALUES ('t_adult', 'egyptian', 'adult', 'بالغ', 'Adult', 10000, 1),
              ('t_student', 'egyptian', 'student', 'طالب', 'Student', 5000, 1)`,
    )
    .run();
});

async function addSlot(id: string, capacity: number): Promise<void> {
  await db
    .prepare(
      `INSERT INTO visit_slots (id, visit_date, start_time, capacity, is_active)
       VALUES (?1, ?2, '11:00', ?3, 1)`,
    )
    .bind(id, FUTURE_DATE, capacity)
    .run();
}

function hold(
  slotId: string,
  key: string,
  items: [string, number][] = [["t_adult", 1]],
): HoldRequest {
  return {
    slotId,
    idempotencyKey: key,
    items: items.map(([ticketTypeId, quantity]) => ({
      ticketTypeId,
      quantity,
    })),
  };
}

const KEY_A = "key-aaaaaaaaaaaaaaaa";
const KEY_B = "key-bbbbbbbbbbbbbbbb";
const KEY_C = "key-cccccccccccccccc";

describe("createHold", () => {
  it("creates a pending hold for 10 minutes with a price snapshot", async () => {
    await addSlot("s1", 100);

    const result = await createHold(
      db,
      "user-1",
      hold("s1", KEY_A, [
        ["t_adult", 2],
        ["t_student", 1],
      ]),
      NOW,
    );

    if (!result.ok) throw new Error(result.error);

    expect(result.replayed).toBe(false);
    expect(result.hold.status).toBe("pending");
    expect(result.hold.totalPiasters).toBe(25000);
    expect(result.hold.visitorCount).toBe(3);
    expect(result.hold.items).toHaveLength(2);

    const row = await db
      .prepare(
        `SELECT hold_expires_at - unixepoch() AS ttl, payment_status,
                ticket_token
         FROM bookings WHERE booking_id = ?1`,
      )
      .bind(result.hold.bookingId)
      .first<{
        ttl: number;
        payment_status: string;
        ticket_token: string | null;
      }>();

    expect(row?.ttl).toBeGreaterThan(590);
    expect(row?.ttl).toBeLessThanOrEqual(600);
    expect(row?.payment_status).toBe("not_started");
    expect(row?.ticket_token).toBeNull();
  });

  it("reduces the remaining capacity of the slot", async () => {
    await addSlot("s1", 10);

    await createHold(db, "user-1", hold("s1", KEY_A, [["t_adult", 4]]), NOW);

    expect((await getActiveSlot(db, "s1"))?.remaining).toBe(6);
  });

  it("returns the same booking when the same request is repeated", async () => {
    await addSlot("s1", 100);

    const first = await createHold(db, "user-1", hold("s1", KEY_A), NOW);
    const second = await createHold(db, "user-1", hold("s1", KEY_A), NOW);

    if (!first.ok || !second.ok) throw new Error("hold failed");

    expect(second.replayed).toBe(true);
    expect(second.hold.bookingId).toBe(first.hold.bookingId);

    const count = await db
      .prepare("SELECT COUNT(*) AS n FROM bookings")
      .first<{ n: number }>();

    expect(count?.n).toBe(1);
  });

  it("rejects the same key with a different request", async () => {
    await addSlot("s1", 100);

    await createHold(db, "user-1", hold("s1", KEY_A), NOW);

    const result = await createHold(
      db,
      "user-1",
      hold("s1", KEY_A, [["t_adult", 3]]),
      NOW,
    );

    expect(result).toMatchObject({
      ok: false,
      status: 409,
      error: "idempotency_key_reused",
    });
  });

  it("does not share idempotency keys between users", async () => {
    await addSlot("s1", 100);

    const a = await createHold(db, "user-1", hold("s1", KEY_A), NOW);
    const b = await createHold(db, "user-2", hold("s1", KEY_A), NOW);

    if (!a.ok || !b.ok) throw new Error("hold failed");

    expect(b.replayed).toBe(false);
    expect(b.hold.bookingId).not.toBe(a.hold.bookingId);
  });

  it("rejects a hold larger than the remaining capacity", async () => {
    await addSlot("s1", 5);

    await createHold(db, "user-1", hold("s1", KEY_A, [["t_adult", 4]]), NOW);

    const result = await createHold(
      db,
      "user-2",
      hold("s1", KEY_B, [["t_adult", 2]]),
      NOW,
    );

    expect(result).toMatchObject({
      ok: false,
      status: 409,
      error: "insufficient_capacity",
      remaining: 1,
    });
  });

  it("lets only one of two simultaneous holds take the last seats", async () => {
    await addSlot("s1", 5);

    const results = await Promise.all([
      createHold(db, "user-1", hold("s1", KEY_A, [["t_adult", 3]]), NOW),
      createHold(db, "user-2", hold("s1", KEY_B, [["t_adult", 3]]), NOW),
    ]);

    expect(results.filter((r) => r.ok)).toHaveLength(1);
    expect(results.find((r) => !r.ok)).toMatchObject({
      status: 409,
      error: "insufficient_capacity",
    });

    const total = await db
      .prepare(
        "SELECT COALESCE(SUM(visitor_count), 0) AS n FROM bookings WHERE status = 'pending'",
      )
      .first<{ n: number }>();

    expect(total?.n).toBe(3);
  });

  it("ignores an expired hold when checking capacity", async () => {
    await addSlot("s1", 5);

    await db
      .prepare(
        `INSERT INTO bookings
           (booking_id, user_id, slot_id, visitor_count, total_piasters,
            status, hold_expires_at)
         VALUES ('old', 'user-9', 's1', 5, 0, 'pending', unixepoch() - 60)`,
      )
      .run();

    const result = await createHold(
      db,
      "user-1",
      hold("s1", KEY_A, [["t_adult", 5]]),
      NOW,
    );

    expect(result.ok).toBe(true);
  });

  it("limits the number of live holds per user", async () => {
    await addSlot("s1", 100);

    const keys = [KEY_A, KEY_B, KEY_C];
    const results = [];

    for (const key of keys) {
      results.push(await createHold(db, "user-1", hold("s1", key), NOW));
    }

    expect(MAX_LIVE_HOLDS_PER_USER).toBe(2);
    expect(results[0]?.ok).toBe(true);
    expect(results[1]?.ok).toBe(true);
    expect(results[2]).toMatchObject({
      ok: false,
      status: 429,
      error: "too_many_active_holds",
    });
  });

  it("ignores any client-sent price", async () => {
    await addSlot("s1", 100);

    const parsed = parseHoldRequest({
      slotId: "s1",
      idempotencyKey: KEY_A,
      totalPiasters: 1,
      items: [{ ticketTypeId: "t_adult", quantity: 1, pricePiasters: 1 }],
    });

    if (!parsed.ok) throw new Error(parsed.error);

    const result = await createHold(db, "user-1", parsed.value, NOW);

    if (!result.ok) throw new Error(result.error);

    expect(result.hold.totalPiasters).toBe(10000);
  });
});

describe("parseHoldRequest", () => {
  const base = {
    slotId: "s1",
    items: [{ ticketTypeId: "t_adult", quantity: 1 }],
  };

  it("requires a well-formed idempotency key", () => {
    for (const key of [undefined, "", "short", "has spaces in the key!!", 5]) {
      expect(parseHoldRequest({ ...base, idempotencyKey: key })).toEqual({
        ok: false,
        error: "invalid_idempotency_key",
      });
    }
  });

  it("accepts a valid request", () => {
    expect(parseHoldRequest({ ...base, idempotencyKey: KEY_A }).ok).toBe(true);
  });
});

describe("hold route", () => {
  async function call(request: Request): Promise<Response> {
    const ctx = createExecutionContext();
    const response = await worker.fetch(
      request as unknown as InstanceType<typeof IncomingRequest>,
      env,
      ctx,
    );

    await waitOnExecutionContext(ctx);

    return response;
  }

  it("rejects a request without a token", async () => {
    const response = await call(
      new IncomingRequest("http://example.com/api/bookings/hold", {
        method: "POST",
        body: "{}",
      }),
    );

    expect(response.status).toBe(401);
  });

  it("rejects a GET request", async () => {
    const response = await call(
      new IncomingRequest("http://example.com/api/bookings/hold"),
    );

    expect(response.status).toBe(405);
  });
});
