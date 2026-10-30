import {
  FIREBASE_PROJECT_ID,
  verifyFirebaseIdToken,
  type VerifiedFirebaseIdentity,
} from "./firebase-auth";

const MAX_BODY_BYTES = 2048;
const E164_REGEX = /^\+[1-9]\d{6,14}$/;

// Best-effort in-memory rate limiting for unauthenticated endpoints.
// Worker isolates do not share this state; treat it as a soft guard only.
const RATE_LIMIT_MAX_REQUESTS = 30;
const RATE_LIMIT_WINDOW_MS = 60_000;
const rateBuckets = new Map<string, { count: number; resetAt: number }>();

export interface AuthEnv {
  DB: D1Database;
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

function errorJson(
  status: number,
  code: string,
  message: string,
): Response {
  return json({ error: { code, message } }, status);
}

function getBearerToken(request: Request): string | null {
  const authorization = request.headers.get("Authorization");
  const match = authorization?.match(/^Bearer\s+(\S+)$/i);
  return match?.[1] ?? null;
}

function parseE164(value: unknown): string | null {
  if (typeof value !== "string") {
    return null;
  }
  const trimmed = value.trim();
  return E164_REGEX.test(trimmed) ? trimmed : null;
}

function isRateLimited(request: Request): boolean {
  const ip =
    request.headers.get("CF-Connecting-IP") ??
    request.headers.get("X-Forwarded-For") ??
    "unknown";
  const now = Date.now();
  const bucket = rateBuckets.get(ip);

  if (!bucket || bucket.resetAt <= now) {
    rateBuckets.set(ip, {
      count: 1,
      resetAt: now + RATE_LIMIT_WINDOW_MS,
    });
    return false;
  }

  bucket.count += 1;
  return bucket.count > RATE_LIMIT_MAX_REQUESTS;
}

async function readJsonObject(request: Request): Promise<Record<
  string,
  unknown
> | null> {
  const text = await request.text();
  if (text.length > MAX_BODY_BYTES) {
    return null;
  }
  try {
    const parsed: unknown = JSON.parse(text);
    if (parsed !== null && typeof parsed === "object" && !Array.isArray(parsed)) {
      return parsed as Record<string, unknown>;
    }
  } catch {
    return null;
  }
  return null;
}

async function authenticate(
  request: Request,
): Promise<VerifiedFirebaseIdentity | Response> {
  const token = getBearerToken(request);
  if (!token) {
    return errorJson(
      401,
      "missing_or_invalid_bearer_token",
      "A Firebase ID token is required.",
    );
  }
  try {
    return await verifyFirebaseIdToken(token);
  } catch {
    return errorJson(
      401,
      "invalid_or_expired_firebase_id_token",
      "The Firebase ID token is invalid or expired.",
    );
  }
}

function userDocumentUrl(uid: string): string {
  return (
    `https://firestore.googleapis.com/v1/projects/` +
    `${FIREBASE_PROJECT_ID}/databases/(default)/documents/users/` +
    encodeURIComponent(uid)
  );
}

function unwrapFirestoreValue(value: unknown): unknown {
  if (value === null || typeof value !== "object") {
    return value;
  }
  const map = value as Record<string, unknown>;
  if ("stringValue" in map) return map.stringValue;
  if ("integerValue" in map) return map.integerValue;
  if ("doubleValue" in map) return map.doubleValue;
  if ("booleanValue" in map) return map.booleanValue;
  if ("timestampValue" in map) return map.timestampValue;
  if ("nullValue" in map) return null;
  return value;
}

function parseUserDocument(document: Record<string, unknown>): Record<
  string,
  unknown
> | null {
  const fields = document.fields;
  if (!fields || typeof fields !== "object") {
    return null;
  }
  const raw = fields as Record<string, unknown>;
  const profile: Record<string, unknown> = {
    uid: unwrapFirestoreValue(raw.uid) ?? null,
    name: unwrapFirestoreValue(raw.name) ?? null,
    email: unwrapFirestoreValue(raw.email) ?? null,
    phone: unwrapFirestoreValue(raw.phone) ?? null,
    nationality: unwrapFirestoreValue(raw.nationality) ?? null,
    dateOfBirth: unwrapFirestoreValue(raw.dateOfBirth) ?? null,
    preferredLanguage: unwrapFirestoreValue(raw.preferredLanguage) ?? null,
    role: unwrapFirestoreValue(raw.role) ?? null,
    createdAt: unwrapFirestoreValue(raw.createdAt) ?? null,
    updatedAt: unwrapFirestoreValue(raw.updatedAt) ?? null,
  };
  return profile;
}

let firestoreFetchOverride: typeof fetch | null = null;

// Test-only hook so vitest can intercept Firestore calls.
export function setFirestoreFetchForTesting(
  fetchFn: typeof fetch | null,
): void {
  firestoreFetchOverride = fetchFn;
}

interface GoogleErrorBody {
  error?: {
    code?: number;
    message?: string;
    status?: string;
  };
}

async function logFirestoreError(
  operation: "GET" | "POST" | "PATCH",
  response: Response,
): Promise<void> {
  const status = response.status;
  let googleCode: string | number | undefined;
  let googleMessage: string | undefined;

  try {
    const errorJson = (await response.clone().json()) as GoogleErrorBody;
    if (errorJson && typeof errorJson === "object" && errorJson.error) {
      googleCode = errorJson.error.status ?? errorJson.error.code;
      googleMessage = errorJson.error.message;
    }
  } catch {
    // Non-JSON response or empty body
  }

  const parts = [
    `[firestore:${operation}]`,
    `status=${status}`,
  ];
  if (googleCode !== undefined) {
    parts.push(`code=${googleCode}`);
  }
  if (googleMessage) {
    parts.push(`message=${JSON.stringify(googleMessage)}`);
  }

  console.error(parts.join(" "));
}

function logFirestoreException(
  operation: "GET" | "POST" | "PATCH",
  error: unknown,
): void {
  const message = error instanceof Error ? error.message : String(error);
  // Strictly log only operation and sanitized exception message.
  // Never log headers, tokens, or request payloads.
  console.error(
    `[firestore:${operation}] network_exception=${JSON.stringify(message)}`,
  );
}

async function getUserDocument(
  uid: string,
  token: string,
): Promise<{ status: number; profile: Record<string, unknown> | null }> {
  const fetchImpl = firestoreFetchOverride ?? fetch;
  let response: Response;
  try {
    response = await fetchImpl(userDocumentUrl(uid), {
      method: "GET",
      headers: {
        Authorization: `Bearer ${token}`,
        Accept: "application/json",
      },
    });
  } catch (err) {
    logFirestoreException("GET", err);
    return { status: 502, profile: null };
  }

  if (response.status === 404) {
    return { status: 404, profile: null };
  }
  if (!response.ok) {
    await logFirestoreError("GET", response);
    return { status: response.status, profile: null };
  }

  const document = (await response.json()) as Record<string, unknown>;
  return { status: 200, profile: parseUserDocument(document) };
}

async function createUserDocument(
  identity: VerifiedFirebaseIdentity,
  token: string,
  fields: Record<string, Record<string, string>>,
): Promise<number> {
  const now = new Date().toISOString();
  const createUrl = new URL(
    `https://firestore.googleapis.com/v1/projects/` +
      `${FIREBASE_PROJECT_ID}/databases/(default)/documents/users`,
  );
  createUrl.searchParams.set("documentId", identity.uid);

  const fetchImpl = firestoreFetchOverride ?? fetch;
  let response: Response;
  try {
    response = await fetchImpl(createUrl, {
      method: "POST",
      headers: {
        Authorization: `Bearer ${token}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        fields: {
          uid: { stringValue: identity.uid },
          role: { stringValue: "visitor" },
          createdAt: { timestampValue: now },
          updatedAt: { timestampValue: now },
          ...fields,
        },
      }),
    });
  } catch (err) {
    logFirestoreException("POST", err);
    return 502;
  }

  if (!response.ok && response.status !== 409) {
    await logFirestoreError("POST", response);
  }
  return response.status;
}

// Patches the user's Firestore document. The update mask is derived from
// the field names being written so Firestore removes nothing whose value
// was not sent.
async function updateUserDocument(
  uid: string,
  token: string,
  fields: Record<string, Record<string, string>>,
): Promise<number> {
  const now = new Date().toISOString();
  const updateUrl = new URL(userDocumentUrl(uid));
  for (const fieldName of Object.keys(fields)) {
    updateUrl.searchParams.append("updateMask.fieldPaths", fieldName);
  }
  updateUrl.searchParams.append("updateMask.fieldPaths", "updatedAt");

  const fetchImpl = firestoreFetchOverride ?? fetch;
  let response: Response;
  try {
    response = await fetchImpl(updateUrl, {
      method: "PATCH",
      headers: {
        Authorization: `Bearer ${token}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        fields: {
          ...fields,
          updatedAt: { timestampValue: now },
        },
      }),
    });
  } catch (err) {
    logFirestoreException("PATCH", err);
    return 502;
  }

  if (!response.ok) {
    await logFirestoreError("PATCH", response);
  }
  return response.status;
}

type PhoneClaimResult = "claimed" | "already_owner" | "owned_by_other";

async function claimPhone(
  db: D1Database,
  phone: string,
  uid: string,
  email: string,
): Promise<PhoneClaimResult | "database_error"> {
  const existing = await db
    .prepare("SELECT uid FROM phone_index WHERE phone = ?")
    .bind(phone)
    .first<{ uid: string }>();

  if (existing) {
    return existing.uid === uid ? "already_owner" : "owned_by_other";
  }

  try {
    await db
      .prepare(
        "INSERT INTO phone_index (phone, uid, email, created_at) " +
          "VALUES (?, ?, ?, ?)",
      )
      .bind(phone, uid, email, new Date().toISOString())
      .run();
    return "claimed";
  } catch {
    // Concurrent insert: re-check ownership.
    const again = await db
      .prepare("SELECT uid FROM phone_index WHERE phone = ?")
      .bind(phone)
      .first<{ uid: string }>();
    if (again) {
      return again.uid === uid ? "already_owner" : "owned_by_other";
    }
    return "database_error";
  }
}

async function releasePhone(
  db: D1Database,
  phone: string,
  uid: string,
): Promise<void> {
  await db
    .prepare("DELETE FROM phone_index WHERE phone = ? AND uid = ?")
    .bind(phone, uid)
    .run();
}

async function handleCheckPhone(
  request: Request,
  env: AuthEnv,
): Promise<Response> {
  if (isRateLimited(request)) {
    return errorJson(429, "rate_limited", "Too many requests. Try again later.");
  }

  const body = await readJsonObject(request);
  const phone = parseE164(body?.phone);
  if (!phone) {
    return errorJson(400, "invalid_phone", "A valid E.164 phone is required.");
  }

  const row = await env.DB.prepare(
    "SELECT uid FROM phone_index WHERE phone = ?",
  )
    .bind(phone)
    .first<{ uid: string }>();

  return json({ available: row === null });
}

async function handleResolvePhone(
  request: Request,
  env: AuthEnv,
): Promise<Response> {
  if (isRateLimited(request)) {
    return errorJson(429, "rate_limited", "Too many requests. Try again later.");
  }

  const body = await readJsonObject(request);
  const phone = parseE164(body?.phone);
  if (!phone) {
    return errorJson(400, "invalid_phone", "A valid E.164 phone is required.");
  }

  const row = await env.DB.prepare(
    "SELECT email FROM phone_index WHERE phone = ?",
  )
    .bind(phone)
    .first<{ email: string }>();

  if (!row) {
    return errorJson(404, "phone_not_found", "No account uses this phone.");
  }

  return json({ email: row.email });
}

async function handleUpsertProfile(
  request: Request,
  env: AuthEnv,
): Promise<Response> {
  const identity = await authenticate(request);
  if (identity instanceof Response) {
    return identity;
  }

  const body = await readJsonObject(request);
  if (!body) {
    return errorJson(400, "invalid_body", "A JSON body is required.");
  }

  const name = typeof body.name === "string" ? body.name.trim() : "";
  if (name.length === 0) {
    return errorJson(400, "invalid_name", "A non-empty name is required.");
  }

  const preferredLanguage =
    typeof body.preferredLanguage === "string" &&
    body.preferredLanguage.trim().length > 0
      ? body.preferredLanguage.trim()
      : "en";

  const phone = body.phone === undefined ? null : parseE164(body.phone);
  if (body.phone !== undefined && phone === null) {
    return errorJson(400, "invalid_phone", "A valid E.164 phone is required.");
  }

  // Optional self-service profile fields (Personal Info screen). Values are
  // plain display strings chosen from the app's fixed lists.
  const nationality =
    typeof body.nationality === "string" && body.nationality.trim().length > 0
      ? body.nationality.trim().slice(0, 64)
      : null;
  if (body.nationality !== undefined && nationality === null) {
    return errorJson(400, "invalid_nationality", "A valid nationality is required.");
  }

  const dateOfBirthRaw =
    typeof body.dateOfBirth === "string" ? body.dateOfBirth.trim() : "";
  const dateOfBirth = /^\d{4}-\d{2}-\d{2}$/.test(dateOfBirthRaw) &&
    !Number.isNaN(Date.parse(dateOfBirthRaw))
    ? dateOfBirthRaw
    : null;
  if (body.dateOfBirth !== undefined && dateOfBirth === null) {
    return errorJson(
      400,
      "invalid_date_of_birth",
      "A valid date of birth (YYYY-MM-DD) is required.",
    );
  }

  const token = getBearerToken(request)!;
  const email = identity.email ?? "";

  let newlyClaimedPhone: string | null = null;

  if (phone) {
    const claim = await claimPhone(env.DB, phone, identity.uid, email);
    if (claim === "owned_by_other") {
      return errorJson(409, "phone_taken", "This phone is already registered.");
    }
    if (claim === "database_error") {
      return errorJson(502, "phone_index_unavailable", "Could not claim phone.");
    }
    if (claim === "claimed") {
      newlyClaimedPhone = phone;
    }
  }

  console.info(`[auth:upsert] uid=${identity.uid} checking existing user document`);
  const existing = await getUserDocument(identity.uid, token);
  console.info(`[auth:upsert] uid=${identity.uid} existing document status=${existing.status}`);
  if (existing.status >= 500) {
    if (newlyClaimedPhone) {
      await releasePhone(env.DB, newlyClaimedPhone, identity.uid);
    }
    return errorJson(502, "firestore_unavailable", "Profile store unavailable.");
  }

  const stringFields: Record<string, Record<string, string>> = {
    name: { stringValue: name },
    preferredLanguage: { stringValue: preferredLanguage },
  };
  if (email) {
    stringFields.email = { stringValue: email };
  }
  if (nationality) {
    stringFields.nationality = { stringValue: nationality };
  }
  if (dateOfBirth) {
    stringFields.dateOfBirth = { stringValue: dateOfBirth };
  }
  if (phone) {
    stringFields.phone = { stringValue: phone };
  }

  if (existing.status === 200) {
    // Profile exists: update only fields provided by this request.
    console.info(`[auth:upsert] uid=${identity.uid} updating existing profile (PATCH)`);
    const status = await updateUserDocument(
      identity.uid,
      token,
      stringFields,
    );
    console.info(`[auth:upsert] uid=${identity.uid} updateUserDocument status=${status}`);
    if (status >= 400) {
      if (newlyClaimedPhone) {
        await releasePhone(env.DB, newlyClaimedPhone, identity.uid);
      }
      return errorJson(
        502,
        "firestore_update_failed",
        "Could not update profile.",
      );
    }
    // Phone was re-claimed successfully and updated: release the previous
    // phone if it differs (its index entry is no longer owned).
    const oldPhone = existing.profile?.phone;
    if (newlyClaimedPhone && typeof oldPhone === "string" && oldPhone !== newlyClaimedPhone) {
      await releasePhone(env.DB, oldPhone, identity.uid);
    }
    return json({ success: true, created: false });
  }

  const createFields: Record<string, Record<string, string>> = {
    ...stringFields,
  };
  if (phone) {
    createFields.phone = { stringValue: phone };
  }

  console.info(`[auth:upsert] uid=${identity.uid} creating profile (POST)`);
  const createdStatus = await createUserDocument(identity, token, createFields);
  console.info(`[auth:upsert] uid=${identity.uid} createUserDocument status=${createdStatus}`);
  if (createdStatus === 409) {
    return json({ success: true, created: false });
  }
  if (createdStatus >= 400) {
    if (newlyClaimedPhone) {
      await releasePhone(env.DB, newlyClaimedPhone, identity.uid);
    }
    return errorJson(
      502,
      "firestore_profile_creation_failed",
      "Could not create profile.",
    );
  }

  return json({ success: true, created: true });
}

async function handleGetMe(
  request: Request,
  env: AuthEnv,
): Promise<Response> {
  const identity = await authenticate(request);
  if (identity instanceof Response) {
    return identity;
  }

  const token = getBearerToken(request)!;
  const existing = await getUserDocument(identity.uid, token);

  if (existing.status === 404) {
    return json({ success: true, profile: null, role: null });
  }
  if (existing.status >= 400) {
    return errorJson(502, "firestore_unavailable", "Profile store unavailable.");
  }

  const profile = existing.profile ?? {};
  return json({
    success: true,
    profile,
    role: profile.role ?? null,
  });
}

export async function handleAuthRoutes(
  request: Request,
  env: AuthEnv,
  url: URL,
): Promise<Response | null> {
  if (url.pathname === "/api/auth/check-phone") {
    if (request.method !== "POST") {
      return json({ error: { code: "method_not_allowed", message: "POST required." } }, 405, {
        Allow: "POST",
      });
    }
    return handleCheckPhone(request, env);
  }

  if (url.pathname === "/api/auth/resolve-phone") {
    if (request.method !== "POST") {
      return json({ error: { code: "method_not_allowed", message: "POST required." } }, 405, {
        Allow: "POST",
      });
    }
    return handleResolvePhone(request, env);
  }

  if (url.pathname === "/api/users/profile") {
    if (request.method !== "POST") {
      return json({ error: { code: "method_not_allowed", message: "POST required." } }, 405, {
        Allow: "POST",
      });
    }
    return handleUpsertProfile(request, env);
  }

  if (url.pathname === "/api/users/me") {
    if (request.method !== "GET") {
      return json({ error: { code: "method_not_allowed", message: "GET required." } }, 405, {
        Allow: "GET",
      });
    }
    return handleGetMe(request, env);
  }

  return null;
}
