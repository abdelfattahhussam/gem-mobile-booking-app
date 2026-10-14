import { env } from "cloudflare:test";
import { beforeEach, describe, expect, it } from "vitest";

import { computePaymobHmac } from "../src/paymob";
import {
    initiatePaymobPayment,
    processPaymobWebhook,
} from "../src/payments";

const db = (env as unknown as { DB: D1Database }).DB;

const HMAC_SECRET = "mock_hmac_secret_123456";

const mockEnv: Record<string, unknown> = {
    PAYMOB_BASE_URL: "https://accept.paymob.com",
    PAYMOB_SECRET_KEY: "sk_test_mock_secret_key",
    PAYMOB_PUBLIC_KEY: "pk_test_mock_public_key",
    PAYMOB_HMAC_SECRET: HMAC_SECRET,
    PAYMOB_INTEGRATION_ID: "5985812",
    APP_URL: "https://worker.test",
};

const BILLING = {
    firstName: "Ahmed",
    lastName: "Hassan",
    email: "ahmed@example.com",
    phoneNumber: "+201012345678",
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
       VALUES ('t_adult', 'egyptian', 'adult', 'Adult', 'Adult', 10000, 1)`,
        )
        .run();

    await db
        .prepare(
            `INSERT INTO visit_slots (id, visit_date, start_time, capacity, is_active)
       VALUES ('slot_1', '2099-01-01', '10:00', 50, 1)`,
        )
        .run();
});

async function seedBooking(
  bookingId: string,
  attemptId: string,
  options: { status?: string; paymentStatus?: string } = {},
): Promise<void> {
  await db
    .prepare(
      `INSERT INTO bookings
         (booking_id, user_id, slot_id, visitor_count, total_piasters,
          currency, status, payment_status, hold_expires_at)
       VALUES (?1, 'user-1', 'slot_1', 1, 10000, 'EGP', 'pending',
               'not_started', unixepoch() + 600)`,
    )
    .bind(bookingId)
    .run();

  await db
    .prepare(
      `INSERT INTO booking_items
         (booking_id, ticket_type_id, ticket_name_ar, ticket_name_en,
          nationality_category, visitor_type, quantity,
          unit_price_piasters, line_total_piasters)
       VALUES (?1, 't_adult', 'Adult', 'Adult', 'egyptian', 'adult',
               1, 10000, 10000)`,
    )
    .bind(bookingId)
    .run();

  await db
    .prepare(
      `INSERT INTO payment_attempts
         (payment_attempt_id, booking_id, user_id, provider, status,
          amount_piasters, currency, idempotency_key)
       VALUES (?1, ?2, 'user-1', 'paymob_test', 'pending',
               10000, 'EGP', ?3)`,
    )
    .bind(attemptId, bookingId, `idem-${attemptId}-0000000000`)
    .run();

  if (options.status === "confirmed") {
    // The only allowed path: confirm an existing live hold.
    await db
      .prepare(
        `UPDATE bookings
         SET status = 'confirmed',
             payment_status = ?2,
             ticket_token = ?3
         WHERE booking_id = ?1`,
      )
      .bind(
        bookingId,
        options.paymentStatus ?? "paymob_test_succeeded",
        "c".repeat(64),
      )
      .run();
  }
}

function txn(
    attemptId: string,
    overrides: Record<string, unknown> = {},
): Record<string, unknown> {
    return {
        id: 555001,
        amount_cents: 10000,
        created_at: "2026-10-14T10:00:00.000000",
        currency: "EGP",
        error_occured: false,
        has_parent_transaction: false,
        integration_id: 5985812,
        is_3d_secure: true,
        is_auth: false,
        is_capture: false,
        is_refunded: false,
        is_standalone_payment: true,
        is_voided: false,
        order: { id: 777001 },
        owner: 1,
        pending: false,
        source_data: { pan: "2346", sub_type: "MasterCard", type: "card" },
        success: true,
        special_reference: attemptId,
        ...overrides,
    };
}

async function deliver(
    obj: Record<string, unknown>,
    padding = 0,
): ReturnType<typeof processPaymobWebhook> {
    const hmac = computePaymobHmac(obj, HMAC_SECRET);
    const body: Record<string, unknown> = { type: "TRANSACTION", obj };

    if (padding > 0) body.padding = "x".repeat(padding);

    return processPaymobWebhook(
        db,
        mockEnv,
        new URL(`https://worker.test/api/payments/paymob/webhook?hmac=${hmac}`),
        body,
    );
}

async function bookingRow(bookingId: string) {
    return db
        .prepare(
            "SELECT status, payment_status, ticket_token FROM bookings WHERE booking_id = ?1",
        )
        .bind(bookingId)
        .first<{
            status: string;
            payment_status: string;
            ticket_token: string | null;
        }>();
}

describe("Paymob webhook hardening", () => {
    it("issues a 64-character lowercase hex ticket token", async () => {
        await seedBooking("b1", "a1");

        const result = await deliver(txn("a1"));

        expect(result.ok).toBe(true);

        const row = await bookingRow("b1");

        expect(row?.status).toBe("confirmed");
        expect(row?.ticket_token).toMatch(/^[0-9a-f]{64}$/);
    });

    it("accepts a webhook payload larger than 4 KB via the processor", async () => {
        await seedBooking("b1", "a1");

        const result = await deliver(txn("a1"), 6000);

        expect(result.ok).toBe(true);
        expect((await bookingRow("b1"))?.status).toBe("confirmed");
    });

    it("does not confirm a voided transaction", async () => {
        await seedBooking("b1", "a1");

        await deliver(txn("a1", { is_voided: true }));

        const row = await bookingRow("b1");

        expect(row?.status).toBe("pending");
        expect(row?.ticket_token).toBeNull();
    });

    it("does not confirm a refunded transaction", async () => {
        await seedBooking("b1", "a1");

        await deliver(txn("a1", { is_refunded: true }));

        const row = await bookingRow("b1");

        expect(row?.status).toBe("pending");
        expect(row?.ticket_token).toBeNull();
    });

    it("keeps a confirmed booking unchanged when a failure callback arrives", async () => {
        await seedBooking("b1", "a1", {
            status: "confirmed",
            paymentStatus: "paymob_test_succeeded",
        });

        const result = await deliver(
            txn("a1", { id: 555002, success: false, pending: false }),
        );

        expect(result.ok).toBe(true);

        const row = await bookingRow("b1");

        expect(row?.status).toBe("confirmed");
        expect(row?.payment_status).toBe("paymob_test_succeeded");
        expect(row?.ticket_token).toBe("c".repeat(64));
    });

    it("returns 409 when a payment key is reused after a failed attempt", async () => {
        await seedBooking("b1", "a1");

        const failingFetch: typeof fetch = async () =>
            new Response("boom", { status: 500 });

        const key = "retry-key-1234567890";

        const first = await initiatePaymobPayment(
            db,
            mockEnv,
            "user-1",
            { bookingId: "b1", billingData: BILLING, idempotencyKey: key },
            Math.floor(Date.now() / 1000),
            failingFetch,
        );

        expect(first).toMatchObject({ ok: false, status: 502 });

        const second = await initiatePaymobPayment(
            db,
            mockEnv,
            "user-1",
            { bookingId: "b1", billingData: BILLING, idempotencyKey: key },
            Math.floor(Date.now() / 1000),
            failingFetch,
        );

        expect(second).toMatchObject({
            ok: false,
            status: 409,
            error: "idempotency_key_already_used",
        });
    });
});