-- GEM Mobile Booking App
-- Initial booking schema. No seed data or official prices are inserted.
-- All timestamps are Unix seconds. All EGP amounts are stored in piasters.

CREATE TABLE ticket_types (
    id TEXT PRIMARY KEY,
    nationality_category TEXT NOT NULL
        CHECK (nationality_category IN ('egyptian', 'arab', 'foreign_resident', 'other')),
    visitor_type TEXT NOT NULL
        CHECK (visitor_type IN ('adult', 'child', 'student', 'senior', 'disability')),
    name_ar TEXT NOT NULL CHECK (length(trim(name_ar)) > 0),
    name_en TEXT NOT NULL CHECK (length(trim(name_en)) > 0),
    description_ar TEXT NOT NULL DEFAULT '',
    description_en TEXT NOT NULL DEFAULT '',
    price_piasters INTEGER NOT NULL CHECK (price_piasters >= 0),
    currency TEXT NOT NULL DEFAULT 'EGP' CHECK (currency = 'EGP'),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    requires_eligibility_proof INTEGER NOT NULL DEFAULT 0
        CHECK (requires_eligibility_proof IN (0, 1)),
    eligibility_notes_ar TEXT NOT NULL DEFAULT '',
    eligibility_notes_en TEXT NOT NULL DEFAULT '',
    created_at INTEGER NOT NULL DEFAULT (unixepoch()),
    updated_at INTEGER NOT NULL DEFAULT (unixepoch()),
    UNIQUE (nationality_category, visitor_type)
);

CREATE TABLE visit_slots (
    id TEXT PRIMARY KEY,
    visit_date TEXT NOT NULL CHECK (length(visit_date) = 10),
    start_time TEXT NOT NULL CHECK (length(start_time) = 5),
    end_time TEXT,
    capacity INTEGER NOT NULL CHECK (capacity > 0),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    created_at INTEGER NOT NULL DEFAULT (unixepoch()),
    updated_at INTEGER NOT NULL DEFAULT (unixepoch()),
    UNIQUE (visit_date, start_time)
);

CREATE TABLE bookings (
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
            'cancelled',
            'expired'
        )),
    hold_expires_at INTEGER,
    ticket_token TEXT UNIQUE,
    checked_in_at INTEGER,
    created_at INTEGER NOT NULL DEFAULT (unixepoch()),
    updated_at INTEGER NOT NULL DEFAULT (unixepoch()),
    CHECK (status <> 'pending' OR hold_expires_at IS NOT NULL),
    CHECK (
        status <> 'confirmed'
        OR (
            ticket_token IS NOT NULL
            AND payment_status IN (
                'mock_succeeded',
                'paypal_sandbox_succeeded',
                'fawry_staging_succeeded'
            )
        )
    )
);

CREATE TABLE booking_items (
    booking_id TEXT NOT NULL REFERENCES bookings(booking_id) ON DELETE RESTRICT,
    ticket_type_id TEXT NOT NULL REFERENCES ticket_types(id) ON DELETE RESTRICT,
    ticket_name_ar TEXT NOT NULL,
    ticket_name_en TEXT NOT NULL,
    nationality_category TEXT NOT NULL,
    visitor_type TEXT NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price_piasters INTEGER NOT NULL CHECK (unit_price_piasters >= 0),
    line_total_piasters INTEGER NOT NULL CHECK (
        line_total_piasters = quantity * unit_price_piasters
    ),
    PRIMARY KEY (booking_id, ticket_type_id)
);

CREATE TABLE payment_attempts (
    payment_attempt_id TEXT PRIMARY KEY,
    booking_id TEXT NOT NULL REFERENCES bookings(booking_id) ON DELETE RESTRICT,
    provider TEXT NOT NULL
        CHECK (provider IN ('mock', 'paypal_sandbox', 'fawry_staging')),
    status TEXT NOT NULL
        CHECK (status IN ('created', 'succeeded', 'failed', 'cancelled', 'expired')),
    amount_piasters INTEGER NOT NULL CHECK (amount_piasters >= 0),
    currency TEXT NOT NULL DEFAULT 'EGP' CHECK (currency = 'EGP'),
    idempotency_key TEXT NOT NULL UNIQUE,
    provider_reference TEXT UNIQUE,
    created_at INTEGER NOT NULL DEFAULT (unixepoch()),
    updated_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE INDEX idx_ticket_types_active
    ON ticket_types (is_active, nationality_category, visitor_type);

CREATE INDEX idx_visit_slots_date_active
    ON visit_slots (visit_date, is_active);

CREATE INDEX idx_bookings_user_created
    ON bookings (user_id, created_at DESC);

CREATE INDEX idx_bookings_slot_status_expiry
    ON bookings (slot_id, status, hold_expires_at);

CREATE INDEX idx_booking_items_booking
    ON booking_items (booking_id);

CREATE INDEX idx_payment_attempts_booking
    ON payment_attempts (booking_id, created_at DESC);

-- Atomic capacity check during a new booking insert.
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

-- Re-check capacity when changing a booking's slot, quantity, or state.
-- An existing pending hold may still be confirmed after a slot is deactivated,
-- but the capacity and hold state must be re-validated.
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

-- Do not lower capacity below the number of visitors already occupying it.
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