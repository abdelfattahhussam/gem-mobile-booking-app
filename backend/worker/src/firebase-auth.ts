
import {
  createRemoteJWKSet,
  jwtVerify,
  type JWTVerifyGetKey,
} from "jose";

export const FIREBASE_PROJECT_ID = "gem-mobile-booking-app";

export const FIREBASE_ISSUER =
  `https://securetoken.google.com/${FIREBASE_PROJECT_ID}`;

const CLOCK_TOLERANCE_SECONDS = 5;

// Google's public signing keys for Firebase Authentication ID tokens.
// These are public verification keys, not application secrets.
const FIREBASE_JWKS = createRemoteJWKSet(
  new URL(
    "https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com",
  ),
);

let keyResolverOverride: JWTVerifyGetKey | null = null;

// Test-only hook so vitest can verify locally signed tokens without
// reaching Google's JWKS. Never set this in production code paths.
export function setFirebaseKeyResolverForTesting(
  resolver: JWTVerifyGetKey | null,
): void {
  keyResolverOverride = resolver;
}

export interface VerifiedFirebaseIdentity {
  uid: string;
  email?: string;
  emailVerified?: boolean;
}

export async function verifyFirebaseIdToken(
  token: string,
  keyResolver: JWTVerifyGetKey = keyResolverOverride ?? FIREBASE_JWKS,
): Promise<VerifiedFirebaseIdentity> {
  const { payload, protectedHeader } = await jwtVerify(
    token,
    keyResolver,
    {
      algorithms: ["RS256"],
      issuer: FIREBASE_ISSUER,
      audience: FIREBASE_PROJECT_ID,
      clockTolerance: CLOCK_TOLERANCE_SECONDS,
    },
  );

  if (protectedHeader.alg !== "RS256") {
    throw new Error("Invalid Firebase token algorithm.");
  }

  const now = Math.floor(Date.now() / 1000);

  if (
    typeof payload.exp !== "number" ||
    !Number.isFinite(payload.exp) ||
    payload.exp <= now - CLOCK_TOLERANCE_SECONDS
  ) {
    throw new Error("Invalid Firebase token expiration.");
  }

  if (
    typeof payload.iat !== "number" ||
    !Number.isFinite(payload.iat) ||
    payload.iat < 0 ||
    payload.iat > now + CLOCK_TOLERANCE_SECONDS
  ) {
    throw new Error("Invalid Firebase token issued-at time.");
  }

  if (
    typeof payload.auth_time !== "number" ||
    !Number.isFinite(payload.auth_time) ||
    payload.auth_time < 0 ||
    payload.auth_time > now + CLOCK_TOLERANCE_SECONDS
  ) {
    throw new Error("Invalid Firebase authentication time.");
  }

  if (
    typeof payload.sub !== "string" ||
    payload.sub.trim().length === 0
  ) {
    throw new Error("Invalid Firebase user ID.");
  }

  const identity: VerifiedFirebaseIdentity = {
    uid: payload.sub,
  };

  if (typeof payload.email === "string") {
    identity.email = payload.email;
  }

  if (typeof payload.email_verified === "boolean") {
    identity.emailVerified = payload.email_verified;
  }

  return identity;
}
