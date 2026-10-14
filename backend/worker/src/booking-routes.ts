import { verifyFirebaseIdToken } from "./firebase-auth";
import { cairoNow, listTicketTypes, listUpcomingSlots } from "./catalog";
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

  // 4. Paymob Redirection Return (User-facing redirect landing page)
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