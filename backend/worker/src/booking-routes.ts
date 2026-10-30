import { verifyFirebaseIdToken } from "./firebase-auth";
import { cairoNow, listTicketTypes, listUpcomingSlots } from "./catalog";
import { cancelConfirmedBooking } from "./cancel";
import { createHold, parseHoldRequest } from "./holds";
import { buildQuote, parseQuoteRequest } from "./pricing";
import {
  getPaymentAttemptStatus,
  initiatePaymobPayment,
  parseInitiatePaymentRequest,
  processPaymobWebhook,
} from "./payments";

const MAX_BODY_BYTES = 4096;
const MAX_WEBHOOK_BODY_BYTES = 262144; // Paymob callbacks are several KB.

interface UserBookingItemRow {
  ticket_name_en: string;
  ticket_name_ar: string;
  quantity: number;
}

export interface UserBookingView {
  bookingId: string;
  status: string;
  paymentStatus: string;
  totalPiasters: number;
  currency: string;
  ticketToken: string | null;
  visitDate: string;
  startTime: string;
  used: boolean;
  qrEligible: boolean;
  qrReason: string | null;
  items: UserBookingItemRow[];
}

export interface QrEligibility {
  eligible: boolean;
  reason: string | null;
}

// Decides whether a booking may currently show its entry QR, using Cairo
// time (never the visitor's device clock): valid while the booking is
// confirmed, unused and its visit slot has not ended. A cancelled booking
// or an already-checked-in one is permanently invalid.
export function evaluateQrEligibility(
  booking: {
    status: string | null;
    checkedInAt: number | null;
    visitDate: string;
    startTime: string;
    endTime: string | null;
  },
  now: CairoNow = cairoNow(),
): QrEligibility {
  if (booking.status === "cancelled") {
    return { eligible: false, reason: "booking_cancelled" };
  }
  if (booking.checkedInAt !== null) {
    return { eligible: false, reason: "ticket_used" };
  }
  // The slot stays drawable while the visit is running (the QR is shown at
  // the gate); it becomes invalid once the visit has ended. When the slot
  // carries no end_time (the seed data has only start_time, no documented
  // visit duration), the QR stays valid for the whole Cairo visit day
  // (until 23:59) instead of turning off at start_time.
  const entryEnd = booking.endTime ?? "23:59";
  const visitEnded =
    booking.visitDate < now.date ||
    (booking.visitDate === now.date && entryEnd <= now.time);

  if (visitEnded) {
    return { eligible: false, reason: "visit_ended" };
  }

  return { eligible: true, reason: null };
}

export type ListUserBookingsResult =
  | { ok: true; bookings: UserBookingView[] }
  | { ok: false; status: number; error: string };

// Loads the authenticated user's tickets: CONFIRMED bookings (eligible or
// not, so the app can label used/expired-visit ones) plus CANCELLED ones,
// each with an explicit QR eligibility. Pending failures and expired holds
// (payment never completed) are never exposed as tickets.
export async function listUserTickets(
  db: D1Database,
  userId: string,
): Promise<ListUserBookingsResult> {
  const rows = await db
    .prepare(
      `SELECT b.booking_id, b.status, b.payment_status, b.total_piasters,
              b.currency, b.ticket_token, b.checked_in_at,
              s.visit_date, s.start_time, s.end_time,
              bi.ticket_name_en, bi.ticket_name_ar, bi.quantity
       FROM bookings b
       JOIN visit_slots s ON s.id = b.slot_id
       LEFT JOIN booking_items bi ON bi.booking_id = b.booking_id
       WHERE b.user_id = ?1 AND b.status IN ('confirmed', 'cancelled')
       ORDER BY s.visit_date DESC, b.created_at DESC, bi.rowid ASC`,
    )
    .bind(userId)
    .all<{
      booking_id: string;
      status: string;
      payment_status: string;
      total_piasters: number;
      currency: string;
      ticket_token: string | null;
      checked_in_at: number | null;
      visit_date: string;
      start_time: string;
      end_time: string | null;
      ticket_name_en: string | null;
      ticket_name_ar: string | null;
      quantity: number | null;
    }>();

  const bookings = new Map<string, UserBookingView>();
  const now = cairoNow();

  for (const row of rows.results ?? []) {
    let booking = bookings.get(row.booking_id);

    if (!booking) {
      const eligibility = evaluateQrEligibility(
        {
          status: row.status,
          checkedInAt: row.checked_in_at,
          visitDate: row.visit_date,
          startTime: row.start_time,
          endTime: row.end_time,
        },
        now,
      );

      booking = {
        bookingId: row.booking_id,
        status: row.status,
        paymentStatus: row.payment_status,
        totalPiasters: row.total_piasters,
        currency: row.currency,
        ticketToken: row.ticket_token,
        visitDate: row.visit_date,
        startTime: row.start_time,
        used: row.checked_in_at !== null,
        qrEligible: eligibility.eligible,
        qrReason: eligibility.reason,
        items: [],
      };
      bookings.set(row.booking_id, booking);
    }

    if (
      row.ticket_name_en !== null &&
      row.ticket_name_ar !== null &&
      row.quantity !== null
    ) {
      booking.items.push({
        nameEn: row.ticket_name_en,
        nameAr: row.ticket_name_ar,
        quantity: row.quantity,
      });
    }
  }

  return { ok: true, bookings: [...bookings.values()] };
}

function json(
  body: Record<string, unknown>,
  status = 200,
  headers: Record<string, string> = {},
): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      "Content-Type": "application/json; charset=utf-8",
      "Cache-Control": "no-store",
      ...headers,
    },
  });
}

function bearerToken(request: Request): string | null {
  const match = request.headers
    .get("Authorization")
    ?.match(/^Bearer\s+(\S+)$/i);

  return match?.[1] ?? null;
}

// Returns the verified Firebase uid, or an error Response.
async function authenticate(request: Request): Promise<string | Response> {
  const token = bearerToken(request);

  if (!token) {
    return json({ error: "missing_or_invalid_bearer_token" }, 401);
  }

  try {
    const identity = await verifyFirebaseIdToken(token);

    return identity.uid;
  } catch {
    return json({ error: "invalid_or_expired_firebase_id_token" }, 401);
  }
}

// Returns the parsed JSON body, or an error Response.
async function readJson(
  request: Request,
  maxBytes: number = MAX_BODY_BYTES,
): Promise<unknown | Response> {
  const text = await request.text();

  if (text.length > maxBytes) {
    return json({ error: "request_too_large" }, 413);
  }

  try {
    return JSON.parse(text);
  } catch {
    return json({ error: "invalid_json" }, 400);
  }
}

// Returns null when the path is not a booking route.
export async function handleBookingRoutes(
  request: Request,
  env: Env,
  url: URL,
): Promise<Response | null> {
  if (url.pathname === "/api/catalog") {
    if (request.method !== "GET") {
      return json({ error: "method_not_allowed" }, 405, { Allow: "GET" });
    }

    try {
      const now = cairoNow();
      const [ticketTypes, slots] = await Promise.all([
        listTicketTypes(env.DB),
        listUpcomingSlots(env.DB, now),
      ]);

      return json({
        ticketTypes: ticketTypes.map((row) => ({
          id: row.id,
          nationalityCategory: row.nationality_category,
          visitorType: row.visitor_type,
          nameAr: row.name_ar,
          nameEn: row.name_en,
          descriptionAr: row.description_ar,
          descriptionEn: row.description_en,
          pricePiasters: row.price_piasters,
          currency: row.currency,
          requiresEligibilityProof: row.requires_eligibility_proof === 1,
          eligibilityNotesAr: row.eligibility_notes_ar,
          eligibilityNotesEn: row.eligibility_notes_en,
        })),
        slots: slots.map((row) => ({
          id: row.id,
          date: row.visit_date,
          startTime: row.start_time,
          endTime: row.end_time,
          capacity: row.capacity,
          remaining: row.remaining,
        })),
      });
    } catch {
      return json({ error: "database_error" }, 500);
    }
  }

  if (url.pathname === "/api/bookings/quote") {
    if (request.method !== "POST") {
      return json({ error: "method_not_allowed" }, 405, { Allow: "POST" });
    }

    const auth = await authenticate(request);

    if (auth instanceof Response) return auth;

    const body = await readJson(request);

    if (body instanceof Response) return body;

    const parsed = parseQuoteRequest(body);

    if (!parsed.ok) {
      return json({ error: parsed.error }, 400);
    }

    try {
      const result = await buildQuote(env.DB, parsed.value, cairoNow());

      if (!result.ok) {
        return json(
          {
            error: result.error,
            ...(result.remaining !== undefined
              ? { remaining: result.remaining }
              : {}),
          },
          result.status,
        );
      }

      return json({ quote: result.quote });
    } catch {
      return json({ error: "database_error" }, 500);
    }
  }

  if (url.pathname === "/api/bookings/hold") {
    if (request.method !== "POST") {
      return json({ error: "method_not_allowed" }, 405, { Allow: "POST" });
    }

    const auth = await authenticate(request);

    if (auth instanceof Response) return auth;

    const body = await readJson(request);

    if (body instanceof Response) return body;

    const parsed = parseHoldRequest(body);

    if (!parsed.ok) {
      return json({ error: parsed.error }, 400);
    }

    try {
      const result = await createHold(env.DB, auth, parsed.value, cairoNow());

      if (!result.ok) {
        return json(
          {
            error: result.error,
            ...(result.remaining !== undefined
              ? { remaining: result.remaining }
              : {}),
          },
          result.status,
        );
      }

      return json(
        { replayed: result.replayed, hold: result.hold },
        result.replayed ? 200 : 201,
      );
    } catch {
      return json({ error: "database_error" }, 500);
    }
  }

  // 1. Paymob Checkout Initiation
  if (
    url.pathname === "/api/bookings/payment/initiate" ||
    url.pathname === "/api/bookings/paymob/initiate"
  ) {
    if (request.method !== "POST") {
      return json({ error: "method_not_allowed" }, 405, { Allow: "POST" });
    }

    const auth = await authenticate(request);
    if (auth instanceof Response) return auth;

    const body = await readJson(request);
    if (body instanceof Response) return body;

    const parsed = parseInitiatePaymentRequest(body);
    if (!parsed.ok) {
      return json({ error: parsed.error }, 400);
    }

    try {
      const result = await initiatePaymobPayment(
        env.DB,
        env as unknown as Record<string, unknown>,
        auth,
        parsed.value,
      );

      if (!result.ok) {
        return json({ error: result.error }, result.status);
      }

      return json(
        {
          replayed: result.replayed,
          paymentAttemptId: result.paymentAttemptId,
          bookingId: result.bookingId,
          checkoutUrl: result.checkoutUrl,
          clientSecret: result.clientSecret,
          status: result.status,
          amountPiasters: result.amountPiasters,
          currency: result.currency,
          holdExpiresAt: result.holdExpiresAt,
        },
        result.replayed ? 200 : 201,
      );
    } catch {
      return json({ error: "database_error" }, 500);
    }
  }

  // 2. Paymob Webhook Callback
  if (
    url.pathname === "/api/payments/paymob/webhook" ||
    url.pathname === "/api/paymob/webhook"
  ) {
    if (request.method !== "POST") {
      return json({ error: "method_not_allowed" }, 405, { Allow: "POST" });
    }

    const body = await readJson(request, MAX_WEBHOOK_BODY_BYTES);
    if (body instanceof Response) return body;

    try {
      const result = await processPaymobWebhook(
        env.DB,
        env as unknown as Record<string, unknown>,
        url,
        body,
      );

      if (!result.ok) {
        return json({ error: result.error }, result.status);
      }

      return json(
        {
          success: true,
          replayed: result.replayed ?? false,
          paymentStatus: result.paymentStatus,
          bookingStatus: result.bookingStatus,
          bookingConfirmed: result.bookingConfirmed ?? false,
          ...(result.error ? { reason: result.error } : {}),
        },
        200,
      );
    } catch {
      return json({ error: "database_error" }, 500);
    }
  }

  // 3. Authenticated Payment Status
  const paymentStatusMatch = url.pathname.match(
    /^\/api\/payments\/([^/]+)\/status$/,
  );

  const isQueryPaymentStatus =
    url.pathname === "/api/bookings/payment/status" ||
    url.pathname === "/api/payments/status";

  if (paymentStatusMatch || isQueryPaymentStatus) {
    if (request.method !== "GET") {
      return json({ error: "method_not_allowed" }, 405, { Allow: "GET" });
    }

    const auth = await authenticate(request);
    if (auth instanceof Response) return auth;

    const paymentAttemptId = paymentStatusMatch
      ? paymentStatusMatch[1]
      : url.searchParams.get("paymentAttemptId");

    if (!paymentAttemptId || paymentAttemptId.trim().length === 0) {
      return json({ error: "missing_payment_attempt_id" }, 400);
    }

    try {
      const result = await getPaymentAttemptStatus(
        env.DB,
        auth,
        paymentAttemptId.trim(),
      );

      if (!result.ok) {
        return json({ error: result.error }, result.status);
      }

      return json({
        paymentAttemptId: result.paymentAttemptId,
        bookingId: result.bookingId,
        paymentStatus: result.paymentStatus,
        bookingStatus: result.bookingStatus,
        amountPiasters: result.amountPiasters,
        currency: result.currency,
        checkoutUrl: result.checkoutUrl,
        holdExpiresAt: result.holdExpiresAt,
        ticketToken: result.ticketToken,
        error: result.error,
      });
    } catch {
      return json({ error: "database_error" }, 500);
    }
  }

  // 4. Authenticated listing of the current user's tickets with an
  //    explicit per-booking QR eligibility (Cairo time).
  if (url.pathname === "/api/bookings/my") {
    if (request.method !== "GET") {
      return json({ error: "method_not_allowed" }, 405, { Allow: "GET" });
    }

    const auth = await authenticate(request);
    if (auth instanceof Response) return auth;

    try {
      const result = await listUserTickets(env.DB, auth);

      return json({ bookings: result.bookings });
    } catch {
      return json({ error: "database_error" }, 500);
    }
  }

  // 5. Authenticated cancellation of a confirmed booking.
  if (url.pathname === "/api/bookings/cancel") {
    if (request.method !== "POST") {
      return json({ error: "method_not_allowed" }, 405, { Allow: "POST" });
    }

    const auth = await authenticate(request);
    if (auth instanceof Response) return auth;

    const body = await readJson(request);
    if (body instanceof Response) return body;

    const bookingId =
      typeof (body as Record<string, unknown>)?.bookingId === "string"
        ? ((body as Record<string, unknown>).bookingId as string).trim()
        : "";

    if (bookingId.length === 0) {
      return json({ error: "missing_or_invalid_booking_id" }, 400);
    }

    try {
      const result = await cancelConfirmedBooking(
        env.DB,
        auth,
        bookingId,
        cairoNow(),
      );

      if (!result.ok) {
        return json({ error: result.error }, result.status);
      }

      return json({ success: true, bookingId: result.bookingId });
    } catch {
      return json({ error: "database_error" }, 500);
    }
  }

  // 6. Paymob Redirection Return (User-facing redirect landing page)
  if (
    url.pathname === "/api/payments/paymob/return" ||
    url.pathname === "/payment/complete"
  ) {
    if (request.method !== "GET") {
      return json({ error: "method_not_allowed" }, 405, { Allow: "GET" });
    }

    return new Response(
      `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>GEM Booking - Payment Status</title>
  <style>
    body { font-family: sans-serif; text-align: center; padding: 40px 20px; background: #0f141c; color: #fff; }
    .card { max-width: 420px; margin: 0 auto; background: #1b2230; padding: 30px; border-radius: 12px; }
    h1 { font-size: 20px; margin-bottom: 12px; }
    p { color: #a0aec0; font-size: 14px; line-height: 1.5; }
  </style>
</head>
<body>
  <div class="card">
    <h1>Payment Finished</h1>
    <p>Please return to the GEM Mobile Booking app to view your booking confirmation and tickets.</p>
  </div>
</body>
</html>`,
      {
        status: 200,
        headers: {
          "Content-Type": "text/html; charset=utf-8",
          "Cache-Control": "no-store",
        },
      },
    );
  }

  return null;
}