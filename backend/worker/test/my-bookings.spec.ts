import { env } from "cloudflare:test";
import { beforeEach, describe, expect, it } from "vitest";

import {
  evaluateQrEligibility,
  listUserTickets,
  type ListUserBookingsResult,
} from "../src/booking-routes";

const db = (env as unknown as { DB: D1Database }).DB;

const CONFIRMED = "confirmed";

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
       VALUES ('s1', '2026-10-20', '13:00', 100, 1),
              ('s2', '2026-11-01', '10:00', 100, 1),
              ('s3', '2026-12-01', '10:00', 100, 1)`,
    )
    .run();
});

async function addBooking(
  bookingId: string,
  userId: string,
  slotId: string,
  status: string,
  ticketToken: string | null = null,
): Promise<void> {
  // The schema forbids inserting rows directly as 'confirmed' (the
  // 0002/0004 confirmation guard); seeds must confirm through a live hold.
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

  if (status !== "pending") {
    await db
      .prepare(
        `UPDATE bookings
         SET status = ?2, payment_status = 'paymob_test_succeeded',
             ticket_token = ?3
         WHERE booking_id = ?1`,
      )
      .bind(bookingId, status, ticketToken)
      .run();
  }
}

async function addItem(
  bookingId: string,
  ticketTypeId: string,
  nameEn: string,
  nameAr: string,
  quantity: number,
): Promise<void> {
  await db
    .prepare(
      `INSERT INTO booking_items
         (booking_id, ticket_type_id, ticket_name_en, ticket_name_ar,
          nationality_category, visitor_type, quantity,
          unit_price_piasters, line_total_piasters)
       VALUES (?1, ?2, ?3, ?4, 'egyptian', 'adult', ?5, 10000, ?6)`,
    )
    .bind(bookingId, ticketTypeId, nameEn, nameAr, quantity, 10000 * quantity)
    .run();
}

function assertListed(
  result: ListUserBookingsResult,
): asserts result is Extract<ListUserBookingsResult, { ok: true }> {
  expect(result.ok).toBe(true);
  if (!result.ok) throw new Error(result.error);
}

describe("listUserTickets", () => {
  it("returns only the user's confirmed bookings with items and tokens", async () => {
    // Confirmed bookings for the requesting user.
    await addBooking("b-old", "user-1", "s1", CONFIRMED, "tok-old-0123456789abcdef0123456789abcdef");
    await addItem("b-old", "t_adult", "Adult", "بالغ", 2);
    await addBooking("b-new", "user-1", "s2", CONFIRMED, "tok-new-0123456789abcdef0123456789abcdef");
    await addItem("b-new", "t_adult", "Adult", "بالغ", 1);

    // Same user but not confirmed: pending and expired are never tickets.
    await addBooking("b-pending", "user-1", "s3", "pending");
    // Another user's confirmed booking must never leak.
    await addBooking("b-other", "user-2", "s3", CONFIRMED, "tok-other-0123456789abcdef01234567abcdef");

    const result = await listUserTickets(db, "user-1");
    assertListed(result);

    expect(result.bookings).toHaveLength(2);
    // Latest visit first.
    expect(result.bookings.map((b) => b.bookingId)).toEqual(["b-new", "b-old"]);

    const latest = result.bookings[0];
    expect(latest.status).toBe("confirmed");
    expect(latest.paymentStatus).toBe("paymob_test_succeeded");
    expect(latest.totalPiasters).toBe(10000);
    expect(latest.currency).toBe("EGP");
    expect(latest.ticketToken).toBe("tok-new-0123456789abcdef0123456789abcdef");
    expect(latest.visitDate).toBe("2026-11-01");
    expect(latest.startTime).toBe("10:00");
    expect(latest.items).toEqual([
      { nameEn: "Adult", nameAr: "بالغ", quantity: 1 },
    ]);
    // A confirmed, unused booking with a future slot is QR-eligible.
    expect(latest.used).toBe(false);
    expect(latest.qrEligible).toBe(true);
    expect(latest.qrReason).toBeNull();
  });

  it("returns an empty list for a user without tickets", async () => {
    await addBooking("b-pending", "user-1", "s1", "pending");

    const result = await listUserTickets(db, "user-1");
    assertListed(result);

    expect(result.bookings).toEqual([]);
  });

  it("returns cancelled bookings with a disabled QR reason", async () => {
    await addBooking("b-cancelled", "user-1", "s2", "cancelled",
      "tok-cancelled-0123456789abcdef0123456789abcdef");

    // Pending bookings stay hidden even when a cancelled one is shown.
    await addBooking("b-pending", "user-1", "s3", "pending");

    const result = await listUserTickets(db, "user-1");
    assertListed(result);

    expect(result.bookings).toHaveLength(1);
    const cancelled = result.bookings[0];
    expect(cancelled.status).toBe("cancelled");
    expect(cancelled.qrEligible).toBe(false);
    expect(cancelled.qrReason).toBe("booking_cancelled");
  });

  it("returns used (checked-in) bookings with a disabled QR reason", async () => {
    await addBooking("b-used", "user-1", "s2", CONFIRMED,
      "tok-used-0123456789abcdef0123456789abcdef");
    await db
      .prepare("UPDATE bookings SET checked_in_at = 1700000000 WHERE booking_id = ?1")
      .bind("b-used")
      .run();

    const result = await listUserTickets(db, "user-1");
    assertListed(result);

    expect(result.bookings).toHaveLength(1);
    expect(result.bookings[0].used).toBe(true);
    expect(result.bookings[0].qrEligible).toBe(false);
    expect(result.bookings[0].qrReason).toBe("ticket_used");
  });

  it("disables the QR once the visit slot has ended (Cairo time)", async () => {
    await db
      .prepare(
        `INSERT INTO visit_slots (id, visit_date, start_time, capacity, is_active)
         VALUES ('s-past', '2026-01-15', '10:00', 100, 1)`,
      )
      .run();
    await addBooking("b-past", "user-1", "s-past", CONFIRMED,
      "tok-past-0123456789abcdef0123456789abcdef");

    const result = await listUserTickets(db, "user-1");
    assertListed(result);

    expect(result.bookings).toHaveLength(1);
    expect(result.bookings[0].status).toBe("confirmed");
    expect(result.bookings[0].qrEligible).toBe(false);
    expect(result.bookings[0].qrReason).toBe("visit_ended");
  });

  it("disables the QR the moment the end time passes on the visit day", () => {
    const booking = {
      status: "confirmed",
      checkedInAt: null,
      visitDate: "2026-10-19",
      startTime: "10:00",
      endTime: "12:30",
    };

    expect(evaluateQrEligibility(booking, { date: "2026-10-19", time: "10:00" }))
      .toEqual({ eligible: true, reason: null });
    expect(evaluateQrEligibility(booking, { date: "2026-10-19", time: "12:29" }))
      .toEqual({ eligible: true, reason: null });
    expect(evaluateQrEligibility(booking, { date: "2026-10-19", time: "12:30" }))
      .toEqual({ eligible: false, reason: "visit_ended" });
    expect(evaluateQrEligibility(booking, { date: "2026-10-20", time: "08:00" }))
      .toEqual({ eligible: false, reason: "visit_ended" });
  });

  it("keeps the QR valid until 23:59 Cairo time when end_time is missing", () => {
    const booking = {
      status: "confirmed",
      checkedInAt: null,
      visitDate: "2026-10-19",
      startTime: "17:00",
      endTime: null,
    };

    // Long after the start time, still within the visit day.
    expect(evaluateQrEligibility(booking, { date: "2026-10-19", time: "20:00" }))
      .toEqual({ eligible: true, reason: null });
    expect(evaluateQrEligibility(booking, { date: "2026-10-19", time: "23:58" }))
      .toEqual({ eligible: true, reason: null });
    expect(evaluateQrEligibility(booking, { date: "2026-10-19", time: "23:59" }))
      .toEqual({ eligible: false, reason: "visit_ended" });
    expect(evaluateQrEligibility(booking, { date: "2026-10-20", time: "00:00" }))
      .toEqual({ eligible: false, reason: "visit_ended" });
  });
});
