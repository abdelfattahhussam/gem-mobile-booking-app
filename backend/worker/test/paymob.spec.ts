import {
  env,
  createExecutionContext,
  waitOnExecutionContext,
} from "cloudflare:test";
import { beforeEach, describe, expect, it } from "vitest";

import worker from "../src/index";

import {
  computePaymobHmac,
  getPaymobConfig,
  verifyPaymobTransactionHmac,
  buildPaymobCheckoutUrl,
  createPaymobIntention,
} from "../src/paymob";
import {
  getPaymentAttemptStatus,
  initiatePaymobPayment,
  parseInitiatePaymentRequest,
  processPaymobWebhook,
} from "../src/payments";

const db = (env as unknown as { DB: D1Database }).DB;

const TEST_SECRET_KEY = "sk_test_mock_secret_key";
const TEST_PUBLIC_KEY = "pk_test_mock_public_key";
const TEST_HMAC_SECRET = "mock_hmac_secret_123456";
const TEST_INTEGRATION_ID = 5985812;

const mockEnv: Record<string, unknown> = {
  PAYMOB_BASE_URL: "https://accept.paymob.com",
  PAYMOB_SECRET_KEY: TEST_SECRET_KEY,
  PAYMOB_PUBLIC_KEY: TEST_PUBLIC_KEY,
  PAYMOB_HMAC_SECRET: TEST_HMAC_SECRET,
  PAYMOB_INTEGRATION_ID: String(TEST_INTEGRATION_ID),
  APP_URL: "https://worker.test",
};

const SAMPLE_BILLING = {
  firstName: "Ahmed",
  lastName: "Hassan",
  email: "ahmed@example.com",
  phoneNumber: "+201012345678",
  city: "Cairo",
  state: "Cairo",
  country: "EGY",
};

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
       VALUES ('t_adult', 'egyptian', 'adult', 'تذكرة بالغ', 'Adult Ticket', 10000, 1),
              ('t_student', 'egyptian', 'student', 'تذكرة طالب', 'Student Ticket', 5000, 1)`,
    )
    .run();

  await db
    .prepare(
      `INSERT INTO visit_slots (id, visit_date, start_time, capacity, is_active)
       VALUES ('slot_1', '2099-01-01', '10:00', 50, 1)`,
    )
    .run();
});

async function createTestBooking(
  bookingId: string,
  userId: string,
  options: {
    status?: string;
    paymentStatus?: string;
    totalPiasters?: number;
    ttlSeconds?: number;
  } = {},
): Promise<void> {
  const status = options.status ?? "pending";
  const paymentStatus = options.paymentStatus ?? "not_started";
  const totalPiasters = options.totalPiasters ?? 15000;
  const ttl = options.ttlSeconds ?? 600;

  await db
    .prepare(
      `INSERT INTO bookings
         (booking_id, user_id, slot_id, visitor_count, total_piasters,
          currency, status, payment_status, hold_expires_at)
       VALUES (?1, ?2, 'slot_1', 2, ?3, 'EGP', ?4, ?5, unixepoch() + ?6)`,
    )
    .bind(bookingId, userId, totalPiasters, status, paymentStatus, ttl)
    .run();

  await db
    .prepare(
      `INSERT INTO booking_items
         (booking_id, ticket_type_id, ticket_name_ar, ticket_name_en,
          nationality_category, visitor_type, quantity, unit_price_piasters, line_total_piasters)
       VALUES (?1, 't_adult', 'تذكرة بالغ', 'Adult Ticket', 'egyptian', 'adult', 1, 10000, 10000),
              (?1, 't_student', 'تذكرة طالب', 'Student Ticket', 'egyptian', 'student', 1, 5000, 5000)`,
    )
    .bind(bookingId)
    .run();
}

function mockPaymobFetch(
  intentionId = "int_12345",
  clientSecret = "cs_live_secret_mock",
  orderId = 987654,
): typeof fetch {
  return async (input: RequestInfo | URL, init?: RequestInit): Promise<Response> => {
    const url = typeof input === "string" ? input : input.toString();

    if (url.includes("/v1/intention/")) {
      const headers = new Headers(init?.headers);
      const auth = headers.get("Authorization");

      if (auth !== `Token ${TEST_SECRET_KEY}`) {
        return new Response(JSON.stringify({ error: "unauthorized" }), {
          status: 401,
          headers: { "Content-Type": "application/json" },
        });
      }

      return new Response(
        JSON.stringify({
          id: intentionId,
          client_secret: clientSecret,
          intention_order_id: orderId,
        }),
        {
          status: 201,
          headers: { "Content-Type": "application/json" },
        },
      );
    }

    return new Response("Not found", { status: 404 });
  };
}

describe("parseInitiatePaymentRequest", () => {
  it("accepts a valid payment initiation request", () => {
    const result = parseInitiatePaymentRequest({
      bookingId: "book-123",
      billingData: SAMPLE_BILLING,
      idempotencyKey: "idem-key-1234567890",
    });

    expect(result.ok).toBe(true);
    if (result.ok) {
      expect(result.value.bookingId).toBe("book-123");
      expect(result.value.billingData.firstName).toBe("Ahmed");
      expect(result.value.idempotencyKey).toBe("idem-key-1234567890");
    }
  });

  it("rejects missing bookingId or billingData", () => {
    expect(parseInitiatePaymentRequest({})).toEqual({
      ok: false,
      error: "missing_or_invalid_booking_id",
    });

    expect(parseInitiatePaymentRequest({ bookingId: "b1" })).toEqual({
      ok: false,
      error: "missing_or_invalid_billing_data",
    });

    expect(
      parseInitiatePaymentRequest({
        bookingId: "b1",
        billingData: { ...SAMPLE_BILLING, phoneNumber: "" },
      }),
    ).toEqual({
      ok: false,
      error: "missing_phone_number",
    });

    expect(
      parseInitiatePaymentRequest({
        bookingId: "b1",
        billingData: { ...SAMPLE_BILLING, email: "invalid-email" },
      }),
    ).toEqual({
      ok: false,
      error: "missing_or_invalid_email",
    });
  });

  it("validates idempotency key format when provided", () => {
    expect(
      parseInitiatePaymentRequest({
        bookingId: "b1",
        billingData: SAMPLE_BILLING,
        idempotencyKey: "too short",
      }),
    ).toEqual({
      ok: false,
      error: "invalid_idempotency_key",
    });
  });
});

describe("HMAC calculation and verification", () => {
  const sampleTxn: Record<string, unknown> = {
    amount_cents: 15000,
    created_at: "2026-10-14T10:00:00.000000",
    currency: "EGP",
    error_occured: false,
    has_parent_transaction: false,
    id: 99887766,
    integration_id: TEST_INTEGRATION_ID,
    is_3d_secure: true,
    is_auth: false,
    is_capture: false,
    is_refunded: false,
    is_standalone_payment: true,
    is_voided: false,
    order: { id: 112233, merchant_order_id: "pay_att_123" },
    owner: 1001,
    pending: false,
    source_data: { pan: "2346", sub_type: "MasterCard", type: "card" },
    success: true,
  };

  it("computes and verifies HMAC using SHA-512 in constant time", () => {
    const computedHmac = computePaymobHmac(sampleTxn, TEST_HMAC_SECRET);
    expect(computedHmac).toHaveLength(128); // 512 bits in hex = 128 characters

    const isValid = verifyPaymobTransactionHmac(
      sampleTxn,
      computedHmac,
      TEST_HMAC_SECRET,
    );
    expect(isValid).toBe(true);
  });

  it("rejects invalid or tampered HMAC", () => {
    const computedHmac = computePaymobHmac(sampleTxn, TEST_HMAC_SECRET);
    const tampered = computedHmac.slice(0, -2) + "00";

    const isValid = verifyPaymobTransactionHmac(
      sampleTxn,
      tampered,
      TEST_HMAC_SECRET,
    );
    expect(isValid).toBe(false);
  });

  it("rejects when received HMAC is missing or empty", () => {
    expect(verifyPaymobTransactionHmac(sampleTxn, null, TEST_HMAC_SECRET)).toBe(
      false,
    );
    expect(verifyPaymobTransactionHmac(sampleTxn, "", TEST_HMAC_SECRET)).toBe(
      false,
    );
  });

  it("rejects when secret key is different", () => {
    const computedHmac = computePaymobHmac(sampleTxn, TEST_HMAC_SECRET);
    const isValid = verifyPaymobTransactionHmac(
      sampleTxn,
      computedHmac,
      "different_secret",
    );
    expect(isValid).toBe(false);
  });
});

describe("initiatePaymobPayment", () => {
  it("fails when booking does not exist", async () => {
    const result = await initiatePaymobPayment(
      db,
      mockEnv,
      "user-1",
      { bookingId: "nonexistent", billingData: SAMPLE_BILLING },
      Math.floor(Date.now() / 1000),
      mockPaymobFetch(),
    );

    expect(result).toEqual({
      ok: false,
      status: 404,
      error: "booking_not_found",
    });
  });

  it("fails when booking belongs to another user (forbidden)", async () => {
    await createTestBooking("book-b", "user-2");

    const result = await initiatePaymobPayment(
      db,
      mockEnv,
      "user-1", // Different user
      { bookingId: "book-b", billingData: SAMPLE_BILLING },
      Math.floor(Date.now() / 1000),
      mockPaymobFetch(),
    );

    expect(result).toEqual({
      ok: false,
      status: 403,
      error: "forbidden",
    });
  });

  it("fails when booking hold is already expired", async () => {
    await createTestBooking("book-exp", "user-1", { ttlSeconds: -10 });

    const result = await initiatePaymobPayment(
      db,
      mockEnv,
      "user-1",
      { bookingId: "book-exp", billingData: SAMPLE_BILLING },
      Math.floor(Date.now() / 1000),
      mockPaymobFetch(),
    );

    expect(result).toEqual({
      ok: false,
      status: 409,
      error: "hold_expired",
    });
  });

  it("fails when booking is already confirmed or paid", async () => {
    await createTestBooking("book-conf", "user-1", {
      status: "pending",
      paymentStatus: "not_started",
    });

    await db
      .prepare(
        `UPDATE bookings
         SET status = 'confirmed',
             payment_status = 'paymob_test_succeeded',
             ticket_token = ?1
         WHERE booking_id = 'book-conf'`,
      )
      .bind("t".repeat(32))
      .run();

    const result = await initiatePaymobPayment(
      db,
      mockEnv,
      "user-1",
      { bookingId: "book-conf", billingData: SAMPLE_BILLING },
      Math.floor(Date.now() / 1000),
      mockPaymobFetch(),
    );

    expect(result).toEqual({
      ok: false,
      status: 409,
      error: "booking_already_confirmed",
    });
  });

  it("creates payment attempt with server-calculated amount and returns checkout URL", async () => {
    await createTestBooking("book-1", "user-1", { totalPiasters: 15000 });

    let sentPayload: Record<string, unknown> | null = null;
    const trackingFetch: typeof fetch = async (input, init) => {
      sentPayload = JSON.parse(init?.body as string);
      return mockPaymobFetch("int_999", "secret_999", 555444)(input, init);
    };

    const result = await initiatePaymobPayment(
      db,
      mockEnv,
      "user-1",
      { bookingId: "book-1", billingData: SAMPLE_BILLING },
      Math.floor(Date.now() / 1000),
      trackingFetch,
    );

    expect(result.ok).toBe(true);
    if (!result.ok) throw new Error(result.error);

    expect(result.replayed).toBe(false);
    expect(result.amountPiasters).toBe(15000);
    expect(result.currency).toBe("EGP");
    expect(result.status).toBe("pending");
    expect(result.checkoutUrl).toBe(
      "https://accept.paymob.com/unifiedcheckout/?publicKey=pk_test_mock_public_key&clientSecret=secret_999",
    );

    // Verify sent payload to Paymob
    expect(sentPayload).not.toBeNull();
    const payload = sentPayload!;
    expect(payload.amount).toBe(15000); // Server calculated, not client
    expect(payload.currency).toBe("EGP");
    expect(payload.payment_methods).toEqual([TEST_INTEGRATION_ID]);

    // Verify record in D1
    const attempt = await db
      .prepare("SELECT * FROM payment_attempts WHERE payment_attempt_id = ?1")
      .bind(result.paymentAttemptId)
      .first<{ status: string; amount_piasters: number; provider: string }>();

    expect(attempt?.status).toBe("pending");
    expect(attempt?.amount_piasters).toBe(15000);
    expect(attempt?.provider).toBe("paymob_test");
  });

  it("handles Paymob Intention API failure safely", async () => {
    await createTestBooking("book-fail", "user-1", { totalPiasters: 15000 });

    const failingFetch: typeof fetch = async () => {
      return new Response("Service Unavailable", { status: 503 });
    };

    const result = await initiatePaymobPayment(
      db,
      mockEnv,
      "user-1",
      { bookingId: "book-fail", billingData: SAMPLE_BILLING },
      Math.floor(Date.now() / 1000),
      failingFetch,
    );

    expect(result).toEqual({
      ok: false,
      status: 502,
      error: "paymob_api_error",
    });

    const attempt = await db
      .prepare(
        "SELECT * FROM payment_attempts WHERE booking_id = 'book-fail'",
      )
      .first<{ status: string }>();

    expect(attempt?.status).toBe("failed");
  });

  it("replays existing attempt idempotently when same idempotency key is reused", async () => {
    await createTestBooking("book-idem", "user-1", { totalPiasters: 15000 });

    const first = await initiatePaymobPayment(
      db,
      mockEnv,
      "user-1",
      {
        bookingId: "book-idem",
        billingData: SAMPLE_BILLING,
        idempotencyKey: "idem_test_key_1111",
      },
      Math.floor(Date.now() / 1000),
      mockPaymobFetch("int_1", "sec_1"),
    );

    expect(first.ok).toBe(true);
    if (!first.ok) throw new Error(first.error);
    expect(first.replayed).toBe(false);

    // Call again with same key
    const second = await initiatePaymobPayment(
      db,
      mockEnv,
      "user-1",
      {
        bookingId: "book-idem",
        billingData: SAMPLE_BILLING,
        idempotencyKey: "idem_test_key_1111",
      },
      Math.floor(Date.now() / 1000),
      mockPaymobFetch("int_SHOULD_NOT_BE_CALLED", "sec_SHOULD_NOT_BE_CALLED"),
    );

    expect(second.ok).toBe(true);
    if (!second.ok) throw new Error(second.error);
    expect(second.replayed).toBe(true);
    expect(second.paymentAttemptId).toBe(first.paymentAttemptId);
    expect(second.checkoutUrl).toBe(first.checkoutUrl);
  });
});

describe("processPaymobWebhook", () => {
  it("rejects webhook missing HMAC query parameter with 401", async () => {
    const url = new URL("https://worker.test/api/payments/paymob/webhook");
    const result = await processPaymobWebhook(db, mockEnv, url, { obj: {} });

    expect(result).toEqual({
      ok: false,
      status: 401,
      error: "missing_hmac",
    });
  });

  it("rejects webhook with invalid HMAC signature with 401", async () => {
    const url = new URL(
      "https://worker.test/api/payments/paymob/webhook?hmac=invalid_signature_hash",
    );
    const result = await processPaymobWebhook(db, mockEnv, url, {
      obj: { id: 123 },
    });

    expect(result).toEqual({
      ok: false,
      status: 401,
      error: "invalid_hmac",
    });
  });

  it("rejects webhook for nonexistent payment attempt with 404", async () => {
    const txn: Record<string, unknown> = {
      amount_cents: 15000,
      created_at: "2026-10-14T10:00:00",
      currency: "EGP",
      error_occured: false,
      has_parent_transaction: false,
      id: 888111,
      integration_id: TEST_INTEGRATION_ID,
      is_3d_secure: true,
      is_auth: false,
      is_capture: false,
      is_refunded: false,
      is_standalone_payment: true,
      is_voided: false,
      order: { id: 999, merchant_order_id: "nonexistent_ref" },
      owner: 1,
      pending: false,
      source_data: { pan: "2346", sub_type: "MasterCard", type: "card" },
      special_reference: "nonexistent_ref",
      success: true,
    };

    const hmac = computePaymobHmac(txn, TEST_HMAC_SECRET);
    const url = new URL(
      `https://worker.test/api/payments/paymob/webhook?hmac=${hmac}`,
    );

    const result = await processPaymobWebhook(db, mockEnv, url, { obj: txn });
    expect(result).toEqual({
      ok: false,
      status: 404,
      error: "payment_attempt_not_found",
    });
  });

  it("rejects webhook when amount or currency is tampered with", async () => {
    await createTestBooking("book-tamper", "user-1", { totalPiasters: 15000 });

    const init = await initiatePaymobPayment(
      db,
      mockEnv,
      "user-1",
      { bookingId: "book-tamper", billingData: SAMPLE_BILLING },
      Math.floor(Date.now() / 1000),
      mockPaymobFetch("int_t", "sec_t", 4411),
    );
    if (!init.ok) throw new Error(init.error);

    // Tampered amount: 100 piasters instead of 15000
    const tamperedTxn: Record<string, unknown> = {
      amount_cents: 100, // TAMPERED!
      created_at: "2026-10-14T10:00:00",
      currency: "EGP",
      error_occured: false,
      has_parent_transaction: false,
      id: 777222,
      integration_id: TEST_INTEGRATION_ID,
      is_3d_secure: true,
      is_auth: false,
      is_capture: false,
      is_refunded: false,
      is_standalone_payment: true,
      is_voided: false,
      order: { id: 4411, merchant_order_id: init.paymentAttemptId },
      owner: 1,
      pending: false,
      source_data: { pan: "2346", sub_type: "MasterCard", type: "card" },
      special_reference: init.paymentAttemptId,
      success: true,
    };

    const hmac = computePaymobHmac(tamperedTxn, TEST_HMAC_SECRET);
    const url = new URL(
      `https://worker.test/api/payments/paymob/webhook?hmac=${hmac}`,
    );

    const result = await processPaymobWebhook(db, mockEnv, url, {
      obj: tamperedTxn,
    });

    expect(result).toEqual({
      ok: false,
      status: 400,
      error: "amount_or_currency_mismatch",
    });
  });

  it("processes verified successful payment: updates attempt, confirms booking, issues ticket token", async () => {
    await createTestBooking("book-success", "user-1", { totalPiasters: 15000 });

    const init = await initiatePaymobPayment(
      db,
      mockEnv,
      "user-1",
      { bookingId: "book-success", billingData: SAMPLE_BILLING },
      Math.floor(Date.now() / 1000),
      mockPaymobFetch("int_s", "sec_s", 7711),
    );
    if (!init.ok) throw new Error(init.error);

    const txn: Record<string, unknown> = {
      amount_cents: 15000,
      created_at: "2026-10-14T10:00:00",
      currency: "EGP",
      error_occured: false,
      has_parent_transaction: false,
      id: 991122,
      integration_id: TEST_INTEGRATION_ID,
      is_3d_secure: true,
      is_auth: false,
      is_capture: false,
      is_refunded: false,
      is_standalone_payment: true,
      is_voided: false,
      order: { id: 7711, merchant_order_id: init.paymentAttemptId },
      owner: 1,
      pending: false,
      source_data: { pan: "2346", sub_type: "MasterCard", type: "card" },
      special_reference: init.paymentAttemptId,
      success: true,
    };

    const hmac = computePaymobHmac(txn, TEST_HMAC_SECRET);
    const url = new URL(
      `https://worker.test/api/payments/paymob/webhook?hmac=${hmac}`,
    );

    const result = await processPaymobWebhook(db, mockEnv, url, { obj: txn });

    expect(result.ok).toBe(true);
    if (!result.ok) throw new Error(result.error);

    expect(result.paymentStatus).toBe("succeeded");
    expect(result.bookingStatus).toBe("confirmed");
    expect(result.bookingConfirmed).toBe(true);
    expect(result.ticketToken).toBeDefined();
    expect(result.ticketToken?.length).toBeGreaterThanOrEqual(32);

    // Verify DB state
    const booking = await db
      .prepare(
        "SELECT status, payment_status, ticket_token FROM bookings WHERE booking_id = 'book-success'",
      )
      .first<{
        status: string;
        payment_status: string;
        ticket_token: string | null;
      }>();

    expect(booking?.status).toBe("confirmed");
    expect(booking?.payment_status).toBe("paymob_test_succeeded");
    expect(booking?.ticket_token).toBe(result.ticketToken);
  });

  it("handles duplicate webhook delivery idempotently", async () => {
    await createTestBooking("book-dup", "user-1", { totalPiasters: 15000 });

    const init = await initiatePaymobPayment(
      db,
      mockEnv,
      "user-1",
      { bookingId: "book-dup", billingData: SAMPLE_BILLING },
      Math.floor(Date.now() / 1000),
      mockPaymobFetch("int_d", "sec_d", 8822),
    );
    if (!init.ok) throw new Error(init.error);

    const txn: Record<string, unknown> = {
      amount_cents: 15000,
      created_at: "2026-10-14T10:00:00",
      currency: "EGP",
      error_occured: false,
      has_parent_transaction: false,
      id: 994433,
      integration_id: TEST_INTEGRATION_ID,
      is_3d_secure: true,
      is_auth: false,
      is_capture: false,
      is_refunded: false,
      is_standalone_payment: true,
      is_voided: false,
      order: { id: 8822, merchant_order_id: init.paymentAttemptId },
      owner: 1,
      pending: false,
      source_data: { pan: "2346", sub_type: "MasterCard", type: "card" },
      special_reference: init.paymentAttemptId,
      success: true,
    };

    const hmac = computePaymobHmac(txn, TEST_HMAC_SECRET);
    const url = new URL(
      `https://worker.test/api/payments/paymob/webhook?hmac=${hmac}`,
    );

    // First delivery
    const res1 = await processPaymobWebhook(db, mockEnv, url, { obj: txn });
    expect(res1.ok).toBe(true);

    // Second delivery (duplicate retry from Paymob)
    const res2 = await processPaymobWebhook(db, mockEnv, url, { obj: txn });
    expect(res2.ok).toBe(true);
    if (!res2.ok) throw new Error(res2.error);
    expect(res2.replayed).toBe(true);
    expect(res2.paymentStatus).toBe("succeeded");
  });

  it("handles payment success after hold expired: records payment success but does NOT issue tickets", async () => {
    await createTestBooking("book-late", "user-1", {
      totalPiasters: 15000,
      ttlSeconds: 600,
    });

    const init = await initiatePaymobPayment(
      db,
      mockEnv,
      "user-1",
      { bookingId: "book-late", billingData: SAMPLE_BILLING },
      Math.floor(Date.now() / 1000),
      mockPaymobFetch("int_l", "sec_l", 9933),
    );
    if (!init.ok) throw new Error(init.error);

    // Now advance time so hold is expired when webhook arrives!
    const farFutureSeconds = Math.floor(Date.now() / 1000) + 10000;

    const txn: Record<string, unknown> = {
      amount_cents: 15000,
      created_at: "2026-10-14T10:00:00",
      currency: "EGP",
      error_occured: false,
      has_parent_transaction: false,
      id: 885522,
      integration_id: TEST_INTEGRATION_ID,
      is_3d_secure: true,
      is_auth: false,
      is_capture: false,
      is_refunded: false,
      is_standalone_payment: true,
      is_voided: false,
      order: { id: 9933, merchant_order_id: init.paymentAttemptId },
      owner: 1,
      pending: false,
      source_data: { pan: "2346", sub_type: "MasterCard", type: "card" },
      special_reference: init.paymentAttemptId,
      success: true,
    };

    const hmac = computePaymobHmac(txn, TEST_HMAC_SECRET);
    const url = new URL(
      `https://worker.test/api/payments/paymob/webhook?hmac=${hmac}`,
    );

    const result = await processPaymobWebhook(
      db,
      mockEnv,
      url,
      { obj: txn },
      farFutureSeconds,
    );

    expect(result.ok).toBe(true);
    if (!result.ok) throw new Error(result.error);

    // Payment succeeded, but booking is NOT confirmed and NO ticket token is issued!
    expect(result.paymentStatus).toBe("succeeded");
    expect(result.bookingConfirmed).toBe(false);
    expect(result.ticketToken).toBeUndefined();
    expect(result.error).toBe("hold_expired");

    // Verify DB state
    const booking = await db
      .prepare(
        "SELECT status, payment_status, ticket_token FROM bookings WHERE booking_id = 'book-late'",
      )
      .first<{
        status: string;
        payment_status: string;
        ticket_token: string | null;
      }>();

    expect(booking?.status).toBe("expired");
    expect(booking?.payment_status).toBe("paymob_test_succeeded");
    expect(booking?.ticket_token).toBeNull(); // No ticket issued for invalid hold!
  });

  it("handles failed payment callback safely", async () => {
    await createTestBooking("book-fail-txn", "user-1", {
      totalPiasters: 15000,
    });

    const init = await initiatePaymobPayment(
      db,
      mockEnv,
      "user-1",
      { bookingId: "book-fail-txn", billingData: SAMPLE_BILLING },
      Math.floor(Date.now() / 1000),
      mockPaymobFetch("int_f", "sec_f", 4433),
    );
    if (!init.ok) throw new Error(init.error);

    const failedTxn: Record<string, unknown> = {
      amount_cents: 15000,
      created_at: "2026-10-14T10:00:00",
      currency: "EGP",
      error_occured: true,
      has_parent_transaction: false,
      id: 334411,
      integration_id: TEST_INTEGRATION_ID,
      is_3d_secure: true,
      is_auth: false,
      is_capture: false,
      is_refunded: false,
      is_standalone_payment: true,
      is_voided: false,
      order: { id: 4433, merchant_order_id: init.paymentAttemptId },
      owner: 1,
      pending: false,
      source_data: { pan: "2346", sub_type: "MasterCard", type: "card" },
      special_reference: init.paymentAttemptId,
      success: false,
      data_message: "insufficient_funds",
    };

    const hmac = computePaymobHmac(failedTxn, TEST_HMAC_SECRET);
    const url = new URL(
      `https://worker.test/api/payments/paymob/webhook?hmac=${hmac}`,
    );

    const result = await processPaymobWebhook(db, mockEnv, url, {
      obj: failedTxn,
    });

    expect(result.ok).toBe(true);
    if (!result.ok) throw new Error(result.error);

    expect(result.paymentStatus).toBe("failed");
    expect(result.bookingConfirmed).toBe(false);

    const attempt = await db
      .prepare(
        "SELECT status, notes FROM payment_attempts WHERE payment_attempt_id = ?1",
      )
      .bind(init.paymentAttemptId)
      .first<{ status: string; notes: string | null }>();

    expect(attempt?.status).toBe("failed");
    expect(attempt?.notes).toBe("insufficient_funds");
  });
});

describe("getPaymentAttemptStatus", () => {
  it("rejects when payment attempt is not found", async () => {
    const result = await getPaymentAttemptStatus(db, "user-1", "nonexistent");
    expect(result).toEqual({
      ok: false,
      status: 404,
      error: "payment_attempt_not_found",
    });
  });

  it("rejects with 404 not-found when accessed by a different user", async () => {
    await createTestBooking("book-auth-chk", "user-1");

    const init = await initiatePaymobPayment(
      db,
      mockEnv,
      "user-1",
      { bookingId: "book-auth-chk", billingData: SAMPLE_BILLING },
      Math.floor(Date.now() / 1000),
      mockPaymobFetch(),
    );
    if (!init.ok) throw new Error(init.error);

    // user-2 tries to inspect user-1's payment attempt:
    const result = await getPaymentAttemptStatus(
      db,
      "user-2",
      init.paymentAttemptId,
    );

    expect(result).toEqual({
      ok: false,
      status: 404,
      error: "payment_attempt_not_found",
    });
  });

  it("returns ticketToken ONLY after confirmed payment; null when pending", async () => {
    await createTestBooking("book-token-chk", "user-1");

    const init = await initiatePaymobPayment(
      db,
      mockEnv,
      "user-1",
      { bookingId: "book-token-chk", billingData: SAMPLE_BILLING },
      Math.floor(Date.now() / 1000),
      mockPaymobFetch("int_tok", "sec_tok", 5522),
    );
    if (!init.ok) throw new Error(init.error);

    // When pending: ticketToken must be null!
    const pendingStatus = await getPaymentAttemptStatus(
      db,
      "user-1",
      init.paymentAttemptId,
    );
    expect(pendingStatus.ok).toBe(true);
    if (!pendingStatus.ok) throw new Error(pendingStatus.error);
    expect(pendingStatus.paymentStatus).toBe("pending");
    expect(pendingStatus.bookingStatus).toBe("pending");
    expect(pendingStatus.ticketToken).toBeNull();

    // Now simulate successful webhook delivery
    const txn: Record<string, unknown> = {
      amount_cents: 15000,
      created_at: "2026-10-14T10:00:00",
      currency: "EGP",
      error_occured: false,
      has_parent_transaction: false,
      id: 991199,
      integration_id: TEST_INTEGRATION_ID,
      is_3d_secure: true,
      is_auth: false,
      is_capture: false,
      is_refunded: false,
      is_standalone_payment: true,
      is_voided: false,
      order: { id: 5522, merchant_order_id: init.paymentAttemptId },
      owner: 1,
      pending: false,
      source_data: { pan: "2346", sub_type: "MasterCard", type: "card" },
      special_reference: init.paymentAttemptId,
      success: true,
    };

    const hmac = computePaymobHmac(txn, TEST_HMAC_SECRET);
    const url = new URL(
      `https://worker.test/api/payments/paymob/webhook?hmac=${hmac}`,
    );
    await processPaymobWebhook(db, mockEnv, url, { obj: txn });

    // Now when confirmed: ticketToken is returned!
    const confirmedStatus = await getPaymentAttemptStatus(
      db,
      "user-1",
      init.paymentAttemptId,
    );
    expect(confirmedStatus.ok).toBe(true);
    if (!confirmedStatus.ok) throw new Error(confirmedStatus.error);
    expect(confirmedStatus.paymentStatus).toBe("succeeded");
    expect(confirmedStatus.bookingStatus).toBe("confirmed");
    expect(confirmedStatus.ticketToken).toBeDefined();
    expect(confirmedStatus.ticketToken?.length).toBeGreaterThanOrEqual(32);
  });
});

describe("Paymob HTTP Worker Routes", () => {
  const IncomingRequest = Request<unknown, IncomingRequestCfProperties>;

  async function callRoute(request: Request): Promise<Response> {
    const ctx = createExecutionContext();
    const response = await worker.fetch(
      request as unknown as InstanceType<typeof IncomingRequest>,
      env,
      ctx,
    );
    await waitOnExecutionContext(ctx);
    return response;
  }

  it("rejects payment initiation without Bearer token with 401", async () => {
    const res = await callRoute(
      new IncomingRequest("http://example.com/api/bookings/payment/initiate", {
        method: "POST",
        body: JSON.stringify({ bookingId: "b1", billingData: SAMPLE_BILLING }),
      }),
    );
    expect(res.status).toBe(401);
  });

  it("rejects payment initiation with GET with 405", async () => {
    const res = await callRoute(
      new IncomingRequest("http://example.com/api/bookings/payment/initiate"),
    );
    expect(res.status).toBe(405);
  });

  it("rejects payment status check without Bearer token with 401", async () => {
    const res = await callRoute(
      new IncomingRequest(
        "http://example.com/api/bookings/payment/status?paymentAttemptId=test_att_1",
      ),
    );
    expect(res.status).toBe(401);
  });

  it("rejects webhook with missing HMAC with 401", async () => {
    const res = await callRoute(
      new IncomingRequest("http://example.com/api/payments/paymob/webhook", {
        method: "POST",
        body: JSON.stringify({ obj: {} }),
      }),
    );
    expect(res.status).toBe(401);
  });

  it("serves the browser return landing page", async () => {
    const res = await callRoute(
      new IncomingRequest("http://example.com/api/payments/paymob/return"),
    );
    expect(res.status).toBe(200);
    const html = await res.text();
    expect(html).toContain("Payment Finished");
  });
});

