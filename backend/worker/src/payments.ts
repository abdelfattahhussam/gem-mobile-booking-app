import type { CairoNow } from "./catalog";
import {
  createPaymobIntention,
  getPaymobConfig,
  verifyPaymobTransactionHmac,
  type CustomerBillingData,
  type PaymobConfig,
} from "./paymob";

export interface InitiatePaymentRequest {
  bookingId: string;
  billingData: CustomerBillingData;
  idempotencyKey?: string;
}

export type InitiatePaymentParse =
  | { ok: true; value: InitiatePaymentRequest }
  | { ok: false; error: string };

export function parseInitiatePaymentRequest(
  body: unknown,
): InitiatePaymentParse {
  if (typeof body !== "object" || body === null || Array.isArray(body)) {
    return { ok: false, error: "invalid_request" };
  }

  const { bookingId, billingData, idempotencyKey } = body as Record<
    string,
    unknown
  >;

  if (typeof bookingId !== "string" || bookingId.trim().length === 0) {
    return { ok: false, error: "missing_or_invalid_booking_id" };
  }

  if (
    typeof billingData !== "object" ||
    billingData === null ||
    Array.isArray(billingData)
  ) {
    return { ok: false, error: "missing_or_invalid_billing_data" };
  }

  const b = billingData as Record<string, unknown>;

  if (typeof b.firstName !== "string" || b.firstName.trim().length === 0) {
    return { ok: false, error: "missing_first_name" };
  }
  if (typeof b.lastName !== "string" || b.lastName.trim().length === 0) {
    return { ok: false, error: "missing_last_name" };
  }
  if (typeof b.email !== "string" || !b.email.includes("@")) {
    return { ok: false, error: "missing_or_invalid_email" };
  }
  if (typeof b.phoneNumber !== "string" || b.phoneNumber.trim().length === 0) {
    return { ok: false, error: "missing_phone_number" };
  }

  let validKey: string | undefined;
  if (idempotencyKey !== undefined) {
    if (
      typeof idempotencyKey !== "string" ||
      !/^[A-Za-z0-9_-]{16,64}$/.test(idempotencyKey)
    ) {
      return { ok: false, error: "invalid_idempotency_key" };
    }
    validKey = idempotencyKey;
  }

  return {
    ok: true,
    value: {
      bookingId: bookingId.trim(),
      billingData: {
        firstName: b.firstName.trim(),
        lastName: b.lastName.trim(),
        email: b.email.trim(),
        phoneNumber: b.phoneNumber.trim(),
        street: typeof b.street === "string" ? b.street.trim() : undefined,
        building:
          typeof b.building === "string" ? b.building.trim() : undefined,
        floor: typeof b.floor === "string" ? b.floor.trim() : undefined,
        apartment:
          typeof b.apartment === "string" ? b.apartment.trim() : undefined,
        city: typeof b.city === "string" ? b.city.trim() : undefined,
        state: typeof b.state === "string" ? b.state.trim() : undefined,
        country: typeof b.country === "string" ? b.country.trim() : undefined,
      },
      idempotencyKey: validKey,
    },
  };
}

interface BookingRecord {
  booking_id: string;
  user_id: string;
  slot_id: string;
  visitor_count: number;
  total_piasters: number;
  currency: string;
  status: string;
  payment_status: string;
  hold_expires_at: number | null;
  ticket_token: string | null;
}

interface BookingItemRecord {
  ticket_type_id: string;
  ticket_name_ar: string;
  ticket_name_en: string;
  quantity: number;
  unit_price_piasters: number;
  line_total_piasters: number;
}

interface PaymentAttemptRecord {
  payment_attempt_id: string;
  booking_id: string;
  user_id: string;
  provider: string;
  status: string;
  amount_piasters: number;
  currency: string;
  idempotency_key: string;
  provider_reference: string | null;
  paymob_intention_id: string | null;
  paymob_order_id: string | null;
  paymob_transaction_id: string | null;
  checkout_url: string | null;
  notes: string | null;
}

export type InitiatePaymentResult =
  | {
      ok: true;
      replayed: boolean;
      paymentAttemptId: string;
      bookingId: string;
      checkoutUrl: string;
      clientSecret?: string;
      status: string;
      amountPiasters: number;
      currency: string;
      holdExpiresAt: number | null;
    }
  | {
      ok: false;
      status: number;
      error: string;
    };

export async function initiatePaymobPayment(
  db: D1Database,
  env: Record<string, unknown>,
  userId: string,
  request: InitiatePaymentRequest,
  nowSeconds = Math.floor(Date.now() / 1000),
  fetchFn: typeof fetch = fetch,
): Promise<InitiatePaymentResult> {
  // 1. Fetch booking record
  const booking = await db
    .prepare(
      `SELECT booking_id, user_id, slot_id, visitor_count, total_piasters,
              currency, status, payment_status, hold_expires_at, ticket_token
       FROM bookings
       WHERE booking_id = ?1`,
    )
    .bind(request.bookingId)
    .first<BookingRecord>();

  if (!booking) {
    return { ok: false, status: 404, error: "booking_not_found" };
  }

  // 2. Authorization: Hold must belong to authenticated user
  if (booking.user_id !== userId) {
    return { ok: false, status: 403, error: "forbidden" };
  }

  // 3. Status checks: Hold must be pending, not cancelled or confirmed
  if (booking.status === "confirmed") {
    return { ok: false, status: 409, error: "booking_already_confirmed" };
  }
  if (booking.status === "cancelled") {
    return { ok: false, status: 409, error: "booking_cancelled" };
  }
  if (booking.status !== "pending") {
    return { ok: false, status: 409, error: "booking_not_pending" };
  }

  // 4. Expiration check: hold must still be alive
  if (booking.hold_expires_at === null || booking.hold_expires_at <= nowSeconds) {
    return { ok: false, status: 409, error: "hold_expired" };
  }

  // 5. Payment status check: ensure not already paid
  if (booking.payment_status === "paymob_test_succeeded") {
    return { ok: false, status: 409, error: "already_paid" };
  }

  // 6. Idempotency handling
  if (request.idempotencyKey) {
    const existing = await db
      .prepare(
        `SELECT * FROM payment_attempts
         WHERE user_id = ?1 AND idempotency_key = ?2`,
      )
      .bind(userId, request.idempotencyKey)
      .first<PaymentAttemptRecord>();

    if (existing) {
      if (existing.booking_id !== request.bookingId) {
        return { ok: false, status: 409, error: "idempotency_key_reused" };
      }

      if (
        (existing.status === "pending" || existing.status === "succeeded") &&
        existing.checkout_url
      ) {
        return {
          ok: true,
          replayed: true,
          paymentAttemptId: existing.payment_attempt_id,
          bookingId: booking.booking_id,
          checkoutUrl: existing.checkout_url,
          status: existing.status,
          amountPiasters: existing.amount_piasters,
          currency: existing.currency,
          holdExpiresAt: booking.hold_expires_at,
        };
      }

      return { ok: false, status: 409, error: "idempotency_key_already_used" };
    }
  }

  // 7. Load booking items from DB (trusted source of truth)
  const items = await db
    .prepare(
      `SELECT ticket_type_id, ticket_name_ar, ticket_name_en, quantity,
              unit_price_piasters, line_total_piasters
       FROM booking_items
       WHERE booking_id = ?1`,
    )
    .bind(booking.booking_id)
    .all<BookingItemRecord>();

  if (!items.results || items.results.length === 0) {
    return { ok: false, status: 400, error: "booking_has_no_items" };
  }

  const paymentAttemptId = crypto.randomUUID();
  const idempotencyKey = request.idempotencyKey || paymentAttemptId;

  // 8. Create initial payment attempt record in D1
  await db
    .prepare(
      `INSERT INTO payment_attempts
         (payment_attempt_id, booking_id, user_id, provider, status,
          amount_piasters, currency, idempotency_key, billing_data)
       VALUES (?1, ?2, ?3, 'paymob_test', 'created', ?4, ?5, ?6, ?7)`,
    )
    .bind(
      paymentAttemptId,
      booking.booking_id,
      userId,
      booking.total_piasters,
      booking.currency,
      idempotencyKey,
      JSON.stringify(request.billingData),
    )
    .run();

  // 9. Call Paymob Intention API
  const config = getPaymobConfig(env);

  try {
    const intention = await createPaymobIntention(
      config,
      {
        amountPiasters: booking.total_piasters,
        currency: booking.currency,
        specialReference: paymentAttemptId,
        billingData: request.billingData,
        items: items.results.map((line) => ({
          name: line.ticket_name_en,
          // Paymob requires the per-unit price here and multiplies it by
          // quantity itself; sending the line total triggers
          // 406 unmatched_item_prices whenever quantity > 1.
          amount: line.unit_price_piasters,
          description: line.ticket_name_ar,
          quantity: line.quantity,
        })),
      },
      fetchFn,
    );

    // 10. Update payment attempt with intention details
    await db
      .prepare(
        `UPDATE payment_attempts
         SET status = 'pending',
             provider_reference = ?1,
             paymob_intention_id = ?1,
             paymob_order_id = ?2,
             checkout_url = ?3,
             updated_at = unixepoch()
         WHERE payment_attempt_id = ?4`,
      )
      .bind(
        intention.intentionId,
        intention.paymobOrderId ?? null,
        intention.checkoutUrl,
        paymentAttemptId,
      )
      .run();

    return {
      ok: true,
      replayed: false,
      paymentAttemptId,
      bookingId: booking.booking_id,
      checkoutUrl: intention.checkoutUrl,
      clientSecret: intention.clientSecret,
      status: "pending",
      amountPiasters: booking.total_piasters,
      currency: booking.currency,
      holdExpiresAt: booking.hold_expires_at,
    };
  } catch (error) {
    const message = error instanceof Error ? error.message : String(error);

    await db
      .prepare(
        `UPDATE payment_attempts
         SET status = 'failed',
             notes = ?1,
             updated_at = unixepoch()
         WHERE payment_attempt_id = ?2`,
      )
      .bind(message, paymentAttemptId)
      .run();

    return { ok: false, status: 502, error: "paymob_api_error" };
  }
}

export type WebhookProcessResult =
  | {
      ok: true;
      status: 200;
      replayed?: boolean;
      paymentStatus: string;
      bookingStatus?: string;
      bookingConfirmed?: boolean;
      ticketToken?: string;
      error?: string;
    }
  | {
      ok: false;
      status: number;
      error: string;
    };

function generateTicketToken(): string {
  const bytes = crypto.getRandomValues(new Uint8Array(32));

  return Array.from(bytes, (b) => b.toString(16).padStart(2, "0")).join("");
}

export async function processPaymobWebhook(
  db: D1Database,
  env: Record<string, unknown>,
  url: URL,
  body: unknown,
  nowSeconds = Math.floor(Date.now() / 1000),
): Promise<WebhookProcessResult> {
  const receivedHmac = url.searchParams.get("hmac");

  if (!receivedHmac) {
    return { ok: false, status: 401, error: "missing_hmac" };
  }

  if (typeof body !== "object" || body === null || !("obj" in body)) {
    return { ok: false, status: 400, error: "invalid_payload" };
  }

  const obj = (body as { obj: unknown }).obj;
  if (typeof obj !== "object" || obj === null) {
    return { ok: false, status: 400, error: "invalid_payload" };
  }

  const txnObj = obj as Record<string, unknown>;
  const config = getPaymobConfig(env);

  const isValid = verifyPaymobTransactionHmac(
    txnObj,
    receivedHmac,
    config.hmacSecret,
  );

  if (!isValid) {
    return { ok: false, status: 401, error: "invalid_hmac" };
  }

  const txnId = txnObj.id !== undefined ? String(txnObj.id) : null;
  const rawOrder = txnObj.order as Record<string, unknown> | undefined;
  const paymobOrderId = rawOrder?.id !== undefined ? String(rawOrder.id) : null;
  const amountCents = Number(txnObj.amount_cents);
  const currency = String(txnObj.currency ?? "");
  const isSuccess =
    txnObj.success === true &&
    txnObj.is_voided !== true &&
    txnObj.is_refunded !== true;
  const isPending = txnObj.pending === true;

  const specialReference = String(
    txnObj.special_reference || rawOrder?.merchant_order_id || "",
  ).trim();

  // Find payment attempt
  let attempt: PaymentAttemptRecord | null = null;

  if (specialReference) {
    attempt = await db
      .prepare(`SELECT * FROM payment_attempts WHERE payment_attempt_id = ?1`)
      .bind(specialReference)
      .first<PaymentAttemptRecord>();
  }

  if (!attempt && paymobOrderId) {
    attempt = await db
      .prepare(`SELECT * FROM payment_attempts WHERE paymob_order_id = ?1`)
      .bind(paymobOrderId)
      .first<PaymentAttemptRecord>();
  }

  if (!attempt) {
    return { ok: false, status: 404, error: "payment_attempt_not_found" };
  }

  // Validate amount and currency
  if (
    attempt.amount_piasters !== amountCents ||
    attempt.currency !== currency
  ) {
    return { ok: false, status: 400, error: "amount_or_currency_mismatch" };
  }

  // Idempotency check: already recorded with this transaction ID
  if (
    txnId &&
    attempt.paymob_transaction_id === txnId &&
    (attempt.status === "succeeded" || attempt.status === "failed")
  ) {
    return {
      ok: true,
      status: 200,
      replayed: true,
      paymentStatus: attempt.status,
    };
  }

  const booking = await db
    .prepare(`SELECT * FROM bookings WHERE booking_id = ?1`)
    .bind(attempt.booking_id)
    .first<BookingRecord>();

  if (!booking) {
    return { ok: false, status: 404, error: "booking_not_found" };
  }

  if (isSuccess) {
    const isHoldValid =
      booking.status === "pending" &&
      booking.hold_expires_at !== null &&
      booking.hold_expires_at > nowSeconds;

    if (isHoldValid) {
      const ticketToken = generateTicketToken();

      await db.batch([
        db
          .prepare(
            `UPDATE payment_attempts
             SET status = 'succeeded',
                 paymob_transaction_id = ?1,
                 paymob_order_id = COALESCE(paymob_order_id, ?2),
                 updated_at = unixepoch()
             WHERE payment_attempt_id = ?3`,
          )
          .bind(txnId, paymobOrderId, attempt.payment_attempt_id),
        db
          .prepare(
            `UPDATE bookings
             SET status = 'confirmed',
                 payment_status = 'paymob_test_succeeded',
                 ticket_token = ?1,
                 updated_at = unixepoch()
             WHERE booking_id = ?2`,
          )
          .bind(ticketToken, booking.booking_id),
      ]);

      return {
        ok: true,
        status: 200,
        paymentStatus: "succeeded",
        bookingStatus: "confirmed",
        bookingConfirmed: true,
        ticketToken,
      };
    }

    // Payment succeeded, but hold expired or is no longer fulfillable!
    // Safely record payment success on the attempt, mark notes, but do NOT confirm booking or issue QR!
    await db.batch([
      db
        .prepare(
          `UPDATE payment_attempts
           SET status = 'succeeded',
               paymob_transaction_id = ?1,
               paymob_order_id = COALESCE(paymob_order_id, ?2),
               notes = 'hold_expired',
               updated_at = unixepoch()
           WHERE payment_attempt_id = ?3`,
        )
        .bind(txnId, paymobOrderId, attempt.payment_attempt_id),
      db
        .prepare(
          `UPDATE bookings
           SET status = CASE WHEN status = 'pending' THEN 'expired' ELSE status END,
               payment_status = 'paymob_test_succeeded',
               updated_at = unixepoch()
           WHERE booking_id = ?1`,
        )
        .bind(booking.booking_id),
    ]);

    return {
      ok: true,
      status: 200,
      paymentStatus: "succeeded",
      bookingStatus: booking.status === "pending" ? "expired" : booking.status,
      bookingConfirmed: false,
      error: "hold_expired",
    };
  }

  if (!isPending) {
    // Payment failed
    const errorNote =
      typeof txnObj.data_message === "string"
        ? txnObj.data_message
        : "payment_declined";

    await db.batch([
      db
        .prepare(
          `UPDATE payment_attempts
           SET status = 'failed',
               paymob_transaction_id = ?1,
               paymob_order_id = COALESCE(paymob_order_id, ?2),
               notes = ?3,
               updated_at = unixepoch()
           WHERE payment_attempt_id = ?4`,
        )
        .bind(txnId, paymobOrderId, errorNote, attempt.payment_attempt_id),
      db
        .prepare(
          `UPDATE bookings
           SET payment_status = 'paymob_test_failed',
               updated_at = unixepoch()
           WHERE booking_id = ?1 AND status = 'pending'`,
        )
        .bind(booking.booking_id),
    ]);

    return {
      ok: true,
      status: 200,
      paymentStatus: "failed",
      bookingStatus: booking.status,
      bookingConfirmed: false,
      error: errorNote,
    };
  }

  // Pending
  return {
    ok: true,
    status: 200,
    paymentStatus: "pending",
    bookingStatus: booking.status,
    bookingConfirmed: false,
  };
}

export type PaymentAttemptStatusResult =
  | {
      ok: true;
      status: 200;
      paymentAttemptId: string;
      bookingId: string;
      paymentStatus: string;
      bookingStatus: string;
      amountPiasters: number;
      currency: string;
      checkoutUrl: string | null;
      holdExpiresAt: number | null;
      ticketToken: string | null;
      error: string | null;
    }
  | {
      ok: false;
      status: number;
      error: string;
    };

export async function getPaymentAttemptStatus(
  db: D1Database,
  userId: string,
  paymentAttemptId: string,
): Promise<PaymentAttemptStatusResult> {
  interface Row {
    payment_attempt_id: string;
    booking_id: string;
    user_id: string;
    provider: string;
    payment_status: string;
    amount_piasters: number;
    currency: string;
    checkout_url: string | null;
    notes: string | null;
    booking_status: string;
    booking_payment_status: string;
    hold_expires_at: number | null;
    ticket_token: string | null;
  }

  const row = await db
    .prepare(
      `SELECT
         p.payment_attempt_id, p.booking_id, p.user_id, p.provider,
         p.status AS payment_status, p.amount_piasters, p.currency,
         p.checkout_url, p.notes,
         b.status AS booking_status, b.payment_status AS booking_payment_status,
         b.hold_expires_at, b.ticket_token
       FROM payment_attempts p
       JOIN bookings b ON p.booking_id = b.booking_id
       WHERE p.payment_attempt_id = ?1`,
    )
    .bind(paymentAttemptId)
    .first<Row>();

  if (!row) {
    return { ok: false, status: 404, error: "payment_attempt_not_found" };
  }

  if (row.user_id !== userId) {
    return { ok: false, status: 404, error: "payment_attempt_not_found" };
  }

  const effectiveError =
    row.notes ||
    (row.booking_status === "expired" && row.payment_status === "succeeded"
      ? "hold_expired"
      : null);

  return {
    ok: true,
    status: 200,
    paymentAttemptId: row.payment_attempt_id,
    bookingId: row.booking_id,
    paymentStatus: row.payment_status,
    bookingStatus: row.booking_status,
    amountPiasters: row.amount_piasters,
    currency: row.currency,
    checkoutUrl: row.checkout_url,
    holdExpiresAt: row.hold_expires_at,
    // Ticket token / QR is ONLY returned when booking is confirmed!
    ticketToken: row.booking_status === "confirmed" ? row.ticket_token : null,
    error: effectiveError,
  };
}
