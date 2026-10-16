import {
  env,
  createExecutionContext,
  waitOnExecutionContext,
} from "cloudflare:test";

import {
  afterAll,
  afterEach,
  beforeAll,
  beforeEach,
  describe,
  expect,
  it,
  vi,
} from "vitest";

import {
  createLocalJWKSet,
  exportJWK,
  generateKeyPair,
  SignJWT,
  type JWTVerifyGetKey,
  type JWTPayload,
} from "jose";

import worker from "../src/index";

import {
  FIREBASE_ISSUER,
  FIREBASE_PROJECT_ID,
  setFirebaseKeyResolverForTesting,
} from "../src/firebase-auth";

import { setFirestoreFetchForTesting } from "../src/auth-routes";

const IncomingRequest = Request<
  unknown,
  IncomingRequestCfProperties
>;

const TEST_KID = "gem-worker-auth-test-key";

let privateKey!: CryptoKey;
let localKeyResolver!: JWTVerifyGetKey;

beforeAll(async () => {
  const keyPair = await generateKeyPair("RS256", {
    modulusLength: 2048,
  });

  privateKey = keyPair.privateKey;

  const publicJwk = await exportJWK(keyPair.publicKey);

  localKeyResolver = createLocalJWKSet({
    keys: [
      {
        ...publicJwk,
        kid: TEST_KID,
        alg: "RS256",
        use: "sig",
      },
    ],
  });

  setFirebaseKeyResolverForTesting(localKeyResolver);
});

afterAll(() => {
  setFirebaseKeyResolverForTesting(null);
  setFirestoreFetchForTesting(null);
});

afterEach(() => {
  setFirestoreFetchForTesting(null);
  vi.restoreAllMocks();
});

beforeEach(async () => {
  await env.DB.prepare("DELETE FROM phone_index").run();
});

async function createTestToken(
  uid = "auth-test-user",
  email = "auth-test@example.com",
): Promise<string> {
  const now = Math.floor(Date.now() / 1000);

  const payload: JWTPayload = {
    auth_time: now,
    email,
  };

  return new SignJWT(payload)
    .setProtectedHeader({
      alg: "RS256",
      kid: TEST_KID,
    })
    .setIssuer(FIREBASE_ISSUER)
    .setAudience(FIREBASE_PROJECT_ID)
    .setSubject(uid)
    .setIssuedAt(now)
    .setExpirationTime(now + 3600)
    .sign(privateKey);
}

async function postJson(
  path: string,
  body: unknown,
  token?: string,
): Promise<Response> {
  const headers: Record<string, string> = {
    "Content-Type": "application/json",
  };
  if (token) {
    headers.Authorization = `Bearer ${token}`;
  }

  const request = new IncomingRequest(`http://example.com${path}`, {
    method: "POST",
    headers,
    body: JSON.stringify(body),
  });

  const ctx = createExecutionContext();
  const response = await worker.fetch(request, env, ctx);
  await waitOnExecutionContext(ctx);
  return response;
}

async function getJson(
  path: string,
  token?: string,
): Promise<Response> {
  const headers: Record<string, string> = {};
  if (token) {
    headers.Authorization = `Bearer ${token}`;
  }

  const request = new IncomingRequest(`http://example.com${path}`, {
    method: "GET",
    headers,
  });

  const ctx = createExecutionContext();
  const response = await worker.fetch(request, env, ctx);
  await waitOnExecutionContext(ctx);
  return response;
}

describe("POST /api/auth/check-phone", () => {
  it("rejects an invalid phone", async () => {
    const response = await postJson("/api/auth/check-phone", {
      phone: "01001234567",
    });

    expect(response.status).toBe(400);
    const body = (await response.json()) as {
      error: { code: string };
    };
    expect(body.error.code).toBe("invalid_phone");
  });

  it("reports an unused phone as available", async () => {
    const response = await postJson("/api/auth/check-phone", {
      phone: "+201001234567",
    });

    expect(response.status).toBe(200);
    expect(await response.json()).toEqual({ available: true });
  });

  it("reports a claimed phone as unavailable", async () => {
    await env.DB.prepare(
      "INSERT INTO phone_index (phone, uid, email, created_at) " +
        "VALUES (?, ?, ?, ?)",
    )
      .bind("+201001234567", "user-a", "a@example.com", new Date().toISOString())
      .run();

    const response = await postJson("/api/auth/check-phone", {
      phone: "+201001234567",
    });

    expect(response.status).toBe(200);
    expect(await response.json()).toEqual({ available: false });
  });
});

describe("POST /api/auth/resolve-phone", () => {
  it("returns the email for a claimed phone", async () => {
    await env.DB.prepare(
      "INSERT INTO phone_index (phone, uid, email, created_at) " +
        "VALUES (?, ?, ?, ?)",
    )
      .bind(
        "+201001234567",
        "user-a",
        "a@example.com",
        new Date().toISOString(),
      )
      .run();

    const response = await postJson("/api/auth/resolve-phone", {
      phone: "+201001234567",
    });

    expect(response.status).toBe(200);
    expect(await response.json()).toEqual({ email: "a@example.com" });
  });

  it("returns a generic 404 for an unknown phone", async () => {
    const response = await postJson("/api/auth/resolve-phone", {
      phone: "+201009999999",
    });

    expect(response.status).toBe(404);
    const body = (await response.json()) as {
      error: { code: string };
    };
    expect(body.error.code).toBe("phone_not_found");
  });
});

describe("POST /api/users/profile", () => {
  it("rejects a request without a token", async () => {
    const response = await postJson("/api/users/profile", {
      name: "Test User",
    });

    expect(response.status).toBe(401);
  });

  it("rejects a missing name", async () => {
    const token = await createTestToken();
    const response = await postJson(
      "/api/users/profile",
      { name: "   " },
      token,
    );

    expect(response.status).toBe(400);
    const body = (await response.json()) as {
      error: { code: string };
    };
    expect(body.error.code).toBe("invalid_name");
  });

  it("returns 409 phone_taken when another uid owns the phone", async () => {
    await env.DB.prepare(
      "INSERT INTO phone_index (phone, uid, email, created_at) " +
        "VALUES (?, ?, ?, ?)",
    )
      .bind(
        "+201001234567",
        "other-user",
        "other@example.com",
        new Date().toISOString(),
      )
      .run();

    const token = await createTestToken();
    const response = await postJson(
      "/api/users/profile",
      {
        name: "Test User",
        phone: "+201001234567",
        preferredLanguage: "ar",
      },
      token,
    );

    expect(response.status).toBe(409);
    const body = (await response.json()) as {
      error: { code: string };
    };
    expect(body.error.code).toBe("phone_taken");
  });

  it("releases the phone claim when the profile write fails", async () => {
    const token = await createTestToken("rollback-user", "rollback@example.com");

    const response = await postJson(
      "/api/users/profile",
      {
        name: "Rollback User",
        phone: "+201005550000",
        preferredLanguage: "en",
      },
      token,
    );

    // Firestore is unreachable from the test environment, so the worker
    // must roll the claim back instead of leaking it.
    expect(response.status).toBe(502);

    const row = await env.DB.prepare(
      "SELECT uid FROM phone_index WHERE phone = ?",
    )
      .bind("+201005550000")
      .first();
    expect(row).toBeNull();
  });

  it("logs Firestore POST failure with structured Google error on permission denied (403)", async () => {
    const errorSpy = vi.spyOn(console, "error").mockImplementation(() => {});
    const infoSpy = vi.spyOn(console, "info").mockImplementation(() => {});

    setFirestoreFetchForTesting(async (input, init) => {
      const urlStr = typeof input === "string" ? input : input instanceof URL ? input.toString() : input.url;
      const method = init?.method ?? "GET";

      if (method === "GET") {
        // Document does not exist yet for new user.
        return new Response(JSON.stringify({ error: { code: 404, message: "Document not found" } }), {
          status: 404,
          headers: { "Content-Type": "application/json" },
        });
      }

      if (method === "POST") {
        // Firestore rules deny create because role/phone are not allowed.
        return new Response(
          JSON.stringify({
            error: {
              code: 403,
              message: "Missing or insufficient permissions.",
              status: "PERMISSION_DENIED",
            },
          }),
          {
            status: 403,
            headers: { "Content-Type": "application/json" },
          },
        );
      }

      return new Response("Not found", { status: 404 });
    });

    const token = await createTestToken("diag-user-1", "diag1@example.com");
    const response = await postJson(
      "/api/users/profile",
      {
        name: "Diagnostic User",
        phone: "+201009876543",
        preferredLanguage: "ar",
      },
      token,
    );

    // Client receives standard generic error response without secrets or upstream internals
    expect(response.status).toBe(502);
    const body = (await response.json()) as { error: { code: string; message: string } };
    expect(body.error.code).toBe("firestore_profile_creation_failed");

    // Server-side console.error must log operation type, upstream status, and Google error code/message
    const errorCalls = errorSpy.mock.calls.map((c) => c.join(" ")).join("\n");
    expect(errorCalls).toContain("[firestore:POST]");
    expect(errorCalls).toContain("status=403");
    expect(errorCalls).toContain("code=PERMISSION_DENIED");
    expect(errorCalls).toContain("Missing or insufficient permissions.");

    // Breadcrumbs must trace the execution steps
    const infoCalls = infoSpy.mock.calls.map((c) => c.join(" ")).join("\n");
    expect(infoCalls).toContain("[auth:upsert] uid=diag-user-1 checking existing user document");
    expect(infoCalls).toContain("[auth:upsert] uid=diag-user-1 existing document status=404");
    expect(infoCalls).toContain("[auth:upsert] uid=diag-user-1 creating profile (POST)");
    expect(infoCalls).toContain("[auth:upsert] uid=diag-user-1 createUserDocument status=403");

    // Strictly ensure no token or Authorization header was logged in either stream
    expect(errorCalls).not.toContain(token);
    expect(errorCalls).not.toContain("Bearer");
    expect(infoCalls).not.toContain(token);
    expect(infoCalls).not.toContain("Bearer");
  });

  it("logs sanitized exception when Firestore GET network fails without leaking secrets", async () => {
    const errorSpy = vi.spyOn(console, "error").mockImplementation(() => {});

    setFirestoreFetchForTesting(async () => {
      throw new TypeError("fetch failed: connection reset by peer");
    });

    const token = await createTestToken("net-user-1", "net1@example.com");
    const response = await postJson(
      "/api/users/profile",
      {
        name: "Network User",
        phone: "+201001112222",
        preferredLanguage: "en",
      },
      token,
    );

    expect(response.status).toBe(502);
    const body = (await response.json()) as { error: { code: string } };
    expect(body.error.code).toBe("firestore_unavailable");

    const errorCalls = errorSpy.mock.calls.map((c) => c.join(" ")).join("\n");
    expect(errorCalls).toContain("[firestore:GET]");
    expect(errorCalls).toContain("network_exception=");
    expect(errorCalls).toContain("connection reset by peer");
    expect(errorCalls).not.toContain(token);
    expect(errorCalls).not.toContain("Bearer");
  });

  it("logs Firestore PATCH failure when updating an existing profile fails", async () => {
    const errorSpy = vi.spyOn(console, "error").mockImplementation(() => {});

    setFirestoreFetchForTesting(async (input, init) => {
      const method = init?.method ?? "GET";

      if (method === "GET") {
        return new Response(
          JSON.stringify({
            fields: {
              uid: { stringValue: "existing-user-1" },
              name: { stringValue: "Old Name" },
              preferredLanguage: { stringValue: "en" },
            },
          }),
          { status: 200, headers: { "Content-Type": "application/json" } },
        );
      }

      if (method === "PATCH") {
        return new Response(
          JSON.stringify({
            error: {
              code: 403,
              message: "Missing or insufficient permissions.",
              status: "PERMISSION_DENIED",
            },
          }),
          { status: 403, headers: { "Content-Type": "application/json" } },
        );
      }

      return new Response("Not found", { status: 404 });
    });

    const token = await createTestToken("existing-user-1", "existing@example.com");
    const response = await postJson(
      "/api/users/profile",
      {
        name: "New Name",
        preferredLanguage: "ar",
      },
      token,
    );

    expect(response.status).toBe(502);
    const body = (await response.json()) as { error: { code: string } };
    expect(body.error.code).toBe("firestore_update_failed");

    const errorCalls = errorSpy.mock.calls.map((c) => c.join(" ")).join("\n");
    expect(errorCalls).toContain("[firestore:PATCH]");
    expect(errorCalls).toContain("status=403");
    expect(errorCalls).toContain("PERMISSION_DENIED");
    expect(errorCalls).not.toContain(token);
  });
});

describe("GET /api/users/me", () => {
  it("rejects a request without a token", async () => {
    const response = await getJson("/api/users/me");
    expect(response.status).toBe(401);
  });
});
