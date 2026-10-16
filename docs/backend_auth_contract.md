# GEM Backend Authentication Contract

This document describes the authentication endpoints consumed by the Flutter
app and implemented in `backend/worker/src/auth-routes.ts`.

All paths are served by the Cloudflare Worker under the `/api` prefix to match
the existing booking endpoints (the implementation brief used unprefixed paths
such as `/auth/check-phone`; the deployed routes are `/api/auth/check-phone`,
etc.).

Base URL is supplied to Flutter with `--dart-define=API_BASE_URL=...`
(default: `http://127.0.0.1:8787`).

## Error shape

```json
{
  "error": {
    "code": "phone_taken",
    "message": "This phone is already registered."
  }
}
```

The Flutter client maps `error.code` through `AuthErrorMapper`; unknown codes
fall back to a generic localized message.

## Endpoints

### POST /api/auth/check-phone

- Authentication: none (rate-limited, best-effort per-isolate, 30 req/min/IP).
- Body: `{ "phone": "+201001234567" }` (E.164, required).
- Responses:
  - `200 { "available": true | false }`
  - `400 { error.code: "invalid_phone" }`
  - `429 { error.code: "rate_limited" }`

### POST /api/auth/resolve-phone

- Authentication: none (rate-limited).
- Body: `{ "phone": "+201001234567" }` (E.164, required).
- Responses:
  - `200 { "email": "user@example.com" }`
  - `404 { error.code: "phone_not_found" }` (generic; does not leak more info)
  - `400 { error.code: "invalid_phone" }`

Used by phone-mode sign-in: the client resolves the phone to an email and then
performs Firebase email/password authentication. No SMS OTP is used.

### POST /api/users/profile

- Authentication: Firebase ID token (`Authorization: Bearer <idToken>`).
- Body: `{ "name": "...", "phone": "+20...", "preferredLanguage": "ar" }`
  - `name`: required, non-empty.
  - `phone`: optional E.164. When present it is claimed atomically in the
    D1 `phone_index` table (primary key `phone`, unique per uid).
  - `preferredLanguage`: optional, defaults to `"en"`.
- Identity: uid and email are taken from the verified token only. The client
  cannot choose another user's uid, email, or role.
- Behavior:
  1. Claim the phone in D1 (`409 phone_taken` if another uid owns it).
  2. Upsert `users/{uid}` in Firestore through the caller's own token
     (existing security rules apply):
     - document missing → create with `role: "visitor"`, `phone`, `name`,
       `email`, `preferredLanguage`, timestamps;
     - document exists → update only `name`, `preferredLanguage`, `updatedAt`
       (`phone` is create-only in the security rules).
  3. On Firestore failure the newly claimed phone is released and the worker
     returns `502`. The client additionally rolls back the Firebase account
     when this happens during sign-up.
- Responses:
  - `200 { "success": true, "created": true | false }`
  - `400 invalid_name | invalid_phone | invalid_body`
  - `401 missing_or_invalid_bearer_token | invalid_or_expired_firebase_id_token`
  - `409 phone_taken`
  - `502 firestore_unavailable | firestore_update_failed | firestore_profile_creation_failed`

### GET /api/users/me

- Authentication: Firebase ID token.
- Responses:
  - `200 { "success": true, "profile": {...} | null, "role": "visitor" | null }`
    Profile fields: `uid, name, email, phone, preferredLanguage, role,
    createdAt, updatedAt`.
  - `401 ...`
  - `502 firestore_unavailable`

Used after sign-in to verify the profile exists (self-heal via
`POST /api/users/profile` when missing).

## Data store

- `phone_index` (D1, migration `0005_auth_phone_index.sql`):
  `phone TEXT PRIMARY KEY, uid TEXT NOT NULL, email TEXT NOT NULL,
  created_at TEXT NOT NULL`.
- `users/{uid}` (Firestore) remains the profile source of truth, matching the
  existing `/api/firestore/my-profile*` endpoints. `firestore.rules` was
  extended so `phone` and `role` are allowed on **create** only
  (`role` must be `"visitor"`); updates cannot change them.

## Pre-existing endpoints (unchanged)

- `GET /api/auth/verify`
- `GET /api/firestore/my-profile`
- `POST /api/firestore/my-profile/ensure`
- Booking/payment routes

## Known limitations

- Rate limiting is per-isolate in-memory (soft guard only).
- Firestore access is a token pass-through; the Worker cannot write profiles
  with admin credentials, so rules still gate writes.
- `phone` cannot be added to an existing profile document later (create-only);
  a future phone/profile completion flow must extend the rules and worker.
- D1 claim + Firestore write are not a single transaction; the release-on-
  failure path compensates.
