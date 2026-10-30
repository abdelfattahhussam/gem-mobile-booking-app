import { cairoNow, type CairoNow } from "./catalog";

export type CancelBookingResult =
  | { ok: true; status: 200; bookingId: string }
  | { ok: false; status: number; error: string };

// Cancels the authenticated user's CONFIRMED booking.
//
// Allowed only when:
// - the booking belongs to the caller,
// - it is still confirmed (never cancelled/expired/pending),
// - it was not used (no check-in),
// - its visit slot has not started yet (Cairo time).
//
// Cancelling frees the slot capacity automatically, because capacity
// accounting only counts confirmed bookings and live pending holds.
// Sandbox payments only: no refund is attempted or promised here.
export async function cancelConfirmedBooking(
  db: D1Database,
  userId: string,
  bookingId: string,
  now: CairoNow = cairoNow(),
): Promise<CancelBookingResult> {
  const booking = await db
    .prepare(
      `SELECT b.booking_id, b.user_id, b.status, b.checked_in_at,
              s.visit_date, s.start_time
       FROM bookings b
       JOIN visit_slots s ON s.id = b.slot_id
       WHERE b.booking_id = ?1`,
    )
    .bind(bookingId)
    .first<{
      booking_id: string;
      user_id: string;
      status: string;
      checked_in_at: number | null;
      visit_date: string;
      start_time: string;
    }>();

  if (!booking) {
    return { ok: false, status: 404, error: "booking_not_found" };
  }

  if (booking.user_id !== userId) {
    return { ok: false, status: 403, error: "forbidden" };
  }

  if (booking.status === "cancelled") {
    return { ok: false, status: 409, error: "booking_already_cancelled" };
  }

  if (booking.status !== "confirmed") {
    return { ok: false, status: 409, error: "booking_not_cancellable" };
  }

  if (booking.checked_in_at !== null) {
    return { ok: false, status: 409, error: "booking_already_used" };
  }

  const visitStarted =
    booking.visit_date < now.date ||
    (booking.visit_date === now.date && booking.start_time <= now.time);

  if (visitStarted) {
    return { ok: false, status: 409, error: "visit_already_started" };
  }

  const result = await db
    .prepare(
      `UPDATE bookings
       SET status = 'cancelled', updated_at = unixepoch()
       WHERE booking_id = ?1 AND user_id = ?2 AND status = 'confirmed'
         AND checked_in_at IS NULL`,
    )
    .bind(bookingId, userId)
    .run();

  if (!result.meta.changes) {
    // Raced with another request (check-in or status change).
    return { ok: false, status: 409, error: "booking_not_cancellable" };
  }

  return { ok: true, status: 200, bookingId: booking.booking_id };
}
