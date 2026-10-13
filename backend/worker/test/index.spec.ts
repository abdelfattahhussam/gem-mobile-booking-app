
import {
  env,
  createExecutionContext,
  waitOnExecutionContext,
  SELF,
} from "cloudflare:test";

import {
  beforeAll,
  describe,
  expect,
  it,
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
  verifyFirebaseIdToken,
} from "../src/firebase-auth";

const IncomingRequest = Request<
  unknown,
  IncomingRequestCfProperties
>;

const TEST_KID = "gem-worker-test-key";

let privateKey!: CryptoKey;
let localKeyResolver!: JWTVerifyGetKey;

interface TokenOptions {
  audience?: string;
  issuedAt?: number;
  expiresAt?: number;
  authTime?: number;
  includeAuthTime?: boolean;
}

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
});

async function createTestToken(
  options: TokenOptions = {},
): Promise<string> {
  const now = Math.floor(Date.now() / 1000);

  const payload: JWTPayload = {};

  if (options.includeAuthTime !== false) {
    payload.auth_time = options.authTime ?? now;
  }

  return new SignJWT(payload)
    .setProtectedHeader({
      alg: "RS256",
      kid: TEST_KID,
    })
    .setIssuer(FIREBASE_ISSUER)
    .setAudience(options.audience ?? FIREBASE_PROJECT_ID)
    .setSubject("test-firebase-user")
    .setIssuedAt(options.issuedAt ?? now)
    .setExpirationTime(options.expiresAt ?? now + 3600)
    .sign(privateKey);
}

describe("Hello World worker", () => {
  it("responds with Hello World! (unit style)", async () => {
    const request = new IncomingRequest("http://example.com");
    const ctx = createExecutionContext();

    const response = await worker.fetch(request, env, ctx);

    await waitOnExecutionContext(ctx);

    expect(await response.text()).toMatchInlineSnapshot(
      `"Hello World!"`,
    );
  });

  it("responds with Hello World! (integration style)", async () => {
    const response = await SELF.fetch("https://example.com");

    expect(await response.text()).toMatchInlineSnapshot(
      `"Hello World!"`,
    );
  });
});

describe("Firebase ID token verification", () => {
  it("accepts a valid token for our Firebase project", async () => {
    const token = await createTestToken();

    const identity = await verifyFirebaseIdToken(
      token,
      localKeyResolver,
    );

    expect(identity).toEqual({
      uid: "test-firebase-user",
    });
  });

  it("rejects a token with an invalid signature", async () => {
    const token = await createTestToken();
    const parts = token.split(".");

    expect(parts).toHaveLength(3);

    const signature = parts[2]!;
    const replacement = signature.startsWith("A") ? "B" : "A";

    const tamperedToken = [
      parts[0]!,
      parts[1]!,
      `${replacement}${signature.slice(1)}`,
    ].join(".");

    await expect(
      verifyFirebaseIdToken(tamperedToken, localKeyResolver),
    ).rejects.toThrow();
  });

  it("rejects an expired token", async () => {
    const now = Math.floor(Date.now() / 1000);

    const token = await createTestToken({
      issuedAt: now - 3600,
      expiresAt: now - 10,
    });

    await expect(
      verifyFirebaseIdToken(token, localKeyResolver),
    ).rejects.toThrow();
  });

  it("rejects a token issued for another project", async () => {
    const token = await createTestToken({
      audience: "another-firebase-project",
    });

    await expect(
      verifyFirebaseIdToken(token, localKeyResolver),
    ).rejects.toThrow();
  });

  it("rejects a token without auth_time", async () => {
    const token = await createTestToken({
      includeAuthTime: false,
    });

    await expect(
      verifyFirebaseIdToken(token, localKeyResolver),
    ).rejects.toThrow("Invalid Firebase authentication time.");
  });

  it("rejects a token with an issued-at time in the future", async () => {
    const now = Math.floor(Date.now() / 1000);

    const token = await createTestToken({
      issuedAt: now + 60,
    });

    await expect(
      verifyFirebaseIdToken(token, localKeyResolver),
    ).rejects.toThrow();
  });
});

describe("Worker authentication endpoint", () => {
  it("rejects a request without a bearer token", async () => {
    const request = new IncomingRequest(
      "http://example.com/api/auth/verify",
    );

    const ctx = createExecutionContext();
    const response = await worker.fetch(request, env, ctx);

    await waitOnExecutionContext(ctx);

    expect(response.status).toBe(401);

    expect(await response.json()).toEqual({
      error: "missing_or_invalid_bearer_token",
    });
  });

  it("rejects a malformed bearer token", async () => {
    const request = new IncomingRequest(
      "http://example.com/api/auth/verify",
      {
        headers: {
          Authorization: "Bearer not-a-valid-jwt",
        },
      },
    );

    const ctx = createExecutionContext();
    const response = await worker.fetch(request, env, ctx);

    await waitOnExecutionContext(ctx);

    expect(response.status).toBe(401);

    expect(await response.json()).toEqual({
      error: "invalid_or_expired_firebase_id_token",
    });
  });
});
