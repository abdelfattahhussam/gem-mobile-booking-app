-- Migration 0004: Support Paymob Hosted Checkout (test mode)
-- Adds paymob_test to allowed payment providers and statuses.

PRAGMA foreign_keys = OFF;

CREATE TABLE bookings_new (
    booking_id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    slot_id TEXT NOT NULL REFERENCES visit_slots(id) ON DELETE RESTRICT,
    visitor_count INTEGER NOT NULL CHECK (visitor_count > 0),
    total_piasters INTEGER NOT NULL CHECK (total_piasters >= 0),
    currency TEXT NOT NULL DEFAULT 'EGP' CHECK (currency = 'EGP'),
    status TEXT NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'confirmed', 'cancelled', 'expired')),
    payment_status TEXT NOT NULL DEFAULT 'not_started'
        CHECK (payment_status IN (
            'not_started',
            'pending',
            'mock_succeeded',
            'mock_failed',
            'paypal_sandbox_succeeded',
            'paypal_sandbox_failed',
            'fawry_staging_succeeded',
            'fawry_staging_failed',
            'paymob_test_succeeded',
            'paymob_test_failed',
            'cancelled',
            'expired'
        )),
    hold_expires_at INTEGER,
    ticket_token TEXT UNIQUE,
    checked_in_at INTEGER,
    created_at INTEGER NOT NULL DEFAULT (unixepoch()),
    updated_at INTEGER NOT NULL DEFAULT (unixepoch()),
    idempotency_key TEXT,
    CHECK (status <> 'pending' OR hold_expires_at IS NOT NULL),
    CHECK (
        status <> 'confirmed'
        OR (
            ticket_token IS NOT NULL
            AND payment_status IN (
                'mock_succeeded',
                'paypal_sandbox_succeeded',
                'fawry_staging_succeeded',
                'paymob_test_succeeded'
            )
        )
    )
);

INSERT INTO bookings_new (
    booking_id, user_id, slot_id, visitor_count, total_piasters,
    currency, status, payment_status, hold_expires_at, ticket_token,
    checked_in_at, created_at, updated_at, idempotency_key
)
SELECT
    booking_id, user_id, slot_id, visitor_count, total_piasters,
    currency, status, payment_status, hold_expires_at, ticket_token,
    checked_in_at, created_at, updated_at, idempotency_key
FROM bookings;

DROP TRIGGER IF EXISTS visit_slots_capacity_guard;
DROP TABLE bookings;

ALTER TABLE bookings_new RENAME TO bookings;

CREATE INDEX idx_bookings_user_created
    ON bookings (user_id, created_at DESC);

CREATE INDEX idx_bookings_slot_status_expiry
    ON bookings (slot_id, status, hold_expires_at);

CREATE UNIQUE INDEX idx_bookings_user_idempotency
    ON bookings (user_id, idempotency_key)
    WHERE idempotency_key IS NOT NULL;

CREATE TRIGGER bookings_capacity_before_insert
BEFORE INSERT ON bookings
WHEN NEW.status IN ('pending', 'confirmed')
BEGIN
    SELECT CASE
        WHEN NOT EXISTS (
            SELECT 1
            FROM visit_slots
            WHERE id = NEW.slot_id
              AND is_active = 1
        )
        THEN RAISE(ABORT, 'slot_not_available')
    END;

    SELECT CASE
        WHEN (
            SELECT COALESCE(SUM(visitor_count), 0)
            FROM bookings
            WHERE slot_id = NEW.slot_id
              AND (
                  status = 'confirmed'
                  OR (
                      status = 'pending'
                      AND hold_expires_at > unixepoch()
                  )
              )
        ) + NEW.visitor_count
        > (SELECT capacity FROM visit_slots WHERE id = NEW.slot_id)
        THEN RAISE(ABORT, 'slot_capacity_exceeded')
    END;
END;

CREATE TRIGGER bookings_capacity_before_update
BEFORE UPDATE OF slot_id, visitor_count, status, hold_expires_at ON bookings
WHEN NEW.status IN ('pending', 'confirmed')
BEGIN
    SELECT CASE
        WHEN NEW.status = 'pending'
         AND NOT EXISTS (
            SELECT 1
            FROM visit_slots
            WHERE id = NEW.slot_id
              AND is_active = 1
         )
        THEN RAISE(ABORT, 'slot_not_available')
    END;

    SELECT CASE
        WHEN NEW.slot_id <> OLD.slot_id
         AND NOT EXISTS (
            SELECT 1
            FROM visit_slots
            WHERE id = NEW.slot_id
              AND is_active = 1
         )
        THEN RAISE(ABORT, 'slot_not_available')
    END;

    SELECT CASE
        WHEN (
            SELECT COALESCE(SUM(visitor_count), 0)
            FROM bookings
            WHERE slot_id = NEW.slot_id
              AND booking_id <> OLD.booking_id
              AND (
                  status = 'confirmed'
                  OR (
                      status = 'pending'
                      AND hold_expires_at > unixepoch()
                  )
              )
        ) + NEW.visitor_count
        > (SELECT capacity FROM visit_slots WHERE id = NEW.slot_id)
        THEN RAISE(ABORT, 'slot_capacity_exceeded')
    END;
END;

CREATE TRIGGER bookings_confirm_requires_hold_on_insert
BEFORE INSERT ON bookings
WHEN NEW.status = 'confirmed'
BEGIN
    SELECT RAISE(ABORT, 'confirmation_requires_pending_hold');
END;

CREATE TRIGGER bookings_confirm_requires_live_hold_on_update
BEFORE UPDATE OF status ON bookings
WHEN NEW.status = 'confirmed'
 AND OLD.status <> 'confirmed'
BEGIN
    SELECT CASE
        WHEN OLD.status <> 'pending'
        THEN RAISE(ABORT, 'confirmation_requires_pending_booking')
    END;

    SELECT CASE
        WHEN OLD.hold_expires_at IS NULL
          OR OLD.hold_expires_at <= unixepoch()
        THEN RAISE(ABORT, 'booking_hold_expired')
    END;

    SELECT CASE
        WHEN NEW.payment_status NOT IN (
            'mock_succeeded',
            'paypal_sandbox_succeeded',
            'fawry_staging_succeeded',
            'paymob_test_succeeded'
        )
        THEN RAISE(ABORT, 'payment_not_verified')
    END;

    SELECT CASE
        WHEN NEW.ticket_token IS NULL
          OR length(trim(NEW.ticket_token)) < 32
        THEN RAISE(ABORT, 'invalid_ticket_token')
    END;
END;

CREATE TRIGGER visit_slots_capacity_guard
BEFORE UPDATE OF capacity ON visit_slots
WHEN NEW.capacity < (
    SELECT COALESCE(SUM(visitor_count), 0)
    FROM bookings
    WHERE slot_id = OLD.id
      AND (
          status = 'confirmed'
          OR (
              status = 'pending'
              AND hold_expires_at > unixepoch()
          )
      )
)
BEGIN
    SELECT RAISE(ABORT, 'capacity_below_reserved_visitors');
END;

CREATE TABLE payment_attempts_new (
    payment_attempt_id TEXT PRIMARY KEY,
    booking_id TEXT NOT NULL REFERENCES bookings(booking_id) ON DELETE RESTRICT,
    user_id TEXT NOT NULL,
    provider TEXT NOT NULL
        CHECK (provider IN ('mock', 'paypal_sandbox', 'fawry_staging', 'paymob_test')),
    status TEXT NOT NULL
        CHECK (status IN ('created', 'pending', 'succeeded', 'failed', 'cancelled', 'expired')),
    amount_piasters INTEGER NOT NULL CHECK (amount_piasters >= 0),
    currency TEXT NOT NULL DEFAULT 'EGP' CHECK (currency = 'EGP'),
    idempotency_key TEXT NOT NULL UNIQUE,
    provider_reference TEXT UNIQUE,
    paymob_intention_id TEXT UNIQUE,
    paymob_order_id TEXT,
    paymob_transaction_id TEXT UNIQUE,
    checkout_url TEXT,
    billing_data TEXT,
    notes TEXT,
    created_at INTEGER NOT NULL DEFAULT (unixepoch()),
    updated_at INTEGER NOT NULL DEFAULT (unixepoch())
);

INSERT INTO payment_attempts_new (
    payment_attempt_id, booking_id, user_id, provider, status,
    amount_piasters, currency, idempotency_key, provider_reference,
    created_at, updated_at
)
SELECT
    p.payment_attempt_id, p.booking_id, COALESCE(b.user_id, ''), p.provider, p.status,
    p.amount_piasters, p.currency, p.idempotency_key, p.provider_reference,
    p.created_at, p.updated_at
FROM payment_attempts p
LEFT JOIN bookings b ON p.booking_id = b.booking_id;

DROP TABLE payment_attempts;

ALTER TABLE payment_attempts_new RENAME TO payment_attempts;

CREATE INDEX idx_payment_attempts_booking
    ON payment_attempts (booking_id, created_at DESC);

CREATE INDEX idx_payment_attempts_user
    ON payment_attempts (user_id, created_at DESC);

CREATE INDEX idx_payment_attempts_paymob_txn
    ON payment_attempts (paymob_transaction_id);

CREATE INDEX idx_payment_attempts_paymob_order
    ON payment_attempts (paymob_order_id);

PRAGMA foreign_keys = ON;
