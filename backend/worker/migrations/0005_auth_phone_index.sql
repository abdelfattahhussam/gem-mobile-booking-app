-- Migration 0005: E.164 phone index for authentication.
-- Maps a claimed phone number to the owning Firebase uid and email.

CREATE TABLE IF NOT EXISTS phone_index (
    phone TEXT PRIMARY KEY,
    uid TEXT NOT NULL,
    email TEXT NOT NULL,
    created_at TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_phone_index_uid ON phone_index(uid);
