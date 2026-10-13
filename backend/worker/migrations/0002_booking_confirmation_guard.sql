-- Require confirmation through an existing pending hold.
-- The Worker must still independently verify payment before confirmation.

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
            'fawry_staging_succeeded'
        )
        THEN RAISE(ABORT, 'payment_not_verified')
    END;

    SELECT CASE
        WHEN NEW.ticket_token IS NULL
          OR length(trim(NEW.ticket_token)) < 32
        THEN RAISE(ABORT, 'invalid_ticket_token')
    END;
END;