
import {
  FIREBASE_PROJECT_ID,
  verifyFirebaseIdToken,
} from "./firebase-auth";

import { handleBookingRoutes } from "./booking-routes";
import { handleAuthRoutes } from "./auth-routes";

function jsonResponse(
  body: Record<string, unknown>,
  status = 200,
  additionalHeaders: Record<string, string> = {},
): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      "Content-Type": "application/json; charset=utf-8",
      "Cache-Control": "no-store",
      ...additionalHeaders,
    },
  });
}

function getBearerToken(request: Request): string | null {
  const authorization = request.headers.get("Authorization");
  const match = authorization?.match(/^Bearer\s+(\S+)$/i);

  return match?.[1] ?? null;
}

function firestoreErrorResponse(
  status: number,
  stage: string,
): Response {
  if (status === 403) {
    return jsonResponse(
      {
        error: "firestore_permission_denied",
        stage,
      },
      403,
    );
  }

  return jsonResponse(
    {
      error: "firestore_request_failed",
      stage,
      upstreamStatus: status,
    },
    502,
  );
}

function userDocumentUrl(uid: string): string {
  return (
    `https://firestore.googleapis.com/v1/projects/` +
    `${FIREBASE_PROJECT_ID}/databases/(default)/documents/users/` +
    encodeURIComponent(uid)
  );
}

export default {
  async fetch(request, env, _ctx): Promise<Response> {
    const url = new URL(request.url);

    if (url.pathname === "/" && request.method === "GET") {
      return new Response("Hello World!");
    }

    if (url.pathname === "/health" && request.method === "GET") {
      return jsonResponse({ status: "ok" });
    }

    if (url.pathname === "/api/auth/verify") {
      if (request.method !== "GET") {
        return jsonResponse(
          { error: "method_not_allowed" },
          405,
          { Allow: "GET" },
        );
      }

      const token = getBearerToken(request);

      if (!token) {
        return jsonResponse(
          { error: "missing_or_invalid_bearer_token" },
          401,
        );
      }

      try {
        const identity = await verifyFirebaseIdToken(token);

        return jsonResponse({
          authenticated: true,
          uid: identity.uid,
        });
      } catch {
        return jsonResponse(
          { error: "invalid_or_expired_firebase_id_token" },
          401,
        );
      }
    }

    const isProfileRead =
      url.pathname === "/api/firestore/my-profile" &&
      request.method === "GET";

    const isProfileEnsure =
      url.pathname === "/api/firestore/my-profile/ensure" &&
      request.method === "POST";

    if (
      url.pathname === "/api/firestore/my-profile" &&
      request.method !== "GET"
    ) {
      return jsonResponse(
        { error: "method_not_allowed" },
        405,
        { Allow: "GET" },
      );
    }

    if (
      url.pathname === "/api/firestore/my-profile/ensure" &&
      request.method !== "POST"
    ) {
      return jsonResponse(
        { error: "method_not_allowed" },
        405,
        { Allow: "POST" },
      );
    }

    if (isProfileRead || isProfileEnsure) {
      const token = getBearerToken(request);

      if (!token) {
        return jsonResponse(
          { error: "missing_or_invalid_bearer_token" },
          401,
        );
      }

      let identity: Awaited<
        ReturnType<typeof verifyFirebaseIdToken>
      >;

      try {
        identity = await verifyFirebaseIdToken(token);
      } catch {
        return jsonResponse(
          { error: "invalid_or_expired_firebase_id_token" },
          401,
        );
      }

      // The document ID comes from the verified Firebase identity.
      // The client cannot select another user's profile.
      const documentUrl = userDocumentUrl(identity.uid);

      let existingResponse: Response;

      try {
        existingResponse = await fetch(documentUrl, {
          method: "GET",
          headers: {
            Authorization: `Bearer ${token}`,
            Accept: "application/json",
          },
        });
      } catch {
        return jsonResponse(
          { error: "firestore_unavailable" },
          502,
        );
      }

      if (isProfileRead) {
        if (existingResponse.status === 404) {
          return jsonResponse({
            success: true,
            documentExists: false,
          });
        }

        if (!existingResponse.ok) {
          return firestoreErrorResponse(
            existingResponse.status,
            "profile-read",
          );
        }

        return jsonResponse({
          success: true,
          documentExists: true,
        });
      }

      if (existingResponse.ok) {
        return jsonResponse({
          success: true,
          created: false,
          documentExists: true,
        });
      }

      if (existingResponse.status !== 404) {
        return firestoreErrorResponse(
          existingResponse.status,
          "profile-check",
        );
      }

      const now = new Date().toISOString();

      const fields: Record<
        string,
        { stringValue?: string; timestampValue?: string }
      > = {
        uid: { stringValue: identity.uid },
        preferredLanguage: { stringValue: "ar" },
        theme: { stringValue: "system" },
        createdAt: { timestampValue: now },
        updatedAt: { timestampValue: now },
      };

      if (identity.email !== undefined) {
        fields.email = { stringValue: identity.email };
      }

      const createUrl = new URL(
        `https://firestore.googleapis.com/v1/projects/` +
          `${FIREBASE_PROJECT_ID}/databases/(default)/documents/users`,
      );

      createUrl.searchParams.set("documentId", identity.uid);

      let createResponse: Response;

      try {
        createResponse = await fetch(createUrl, {
          method: "POST",
          headers: {
            Authorization: `Bearer ${token}`,
            "Content-Type": "application/json",
          },
          body: JSON.stringify({ fields }),
        });
      } catch {
        return jsonResponse(
          { error: "firestore_unavailable" },
          502,
        );
      }

      if (createResponse.ok) {
        return jsonResponse({
          success: true,
          created: true,
          documentExists: true,
        });
      }

      if (createResponse.status === 409) {
        return jsonResponse({
          success: true,
          created: false,
          documentExists: true,
        });
      }

      if (createResponse.status === 403) {
        return jsonResponse(
          { error: "firestore_write_denied_by_rules" },
          403,
        );
      }

      return jsonResponse(
        { error: "firestore_profile_creation_failed" },
        502,
      );
    }
        const authResponse = await handleAuthRoutes(request, env, url);

    if (authResponse) {
      return authResponse;
    }

    const bookingResponse = await handleBookingRoutes(request, env, url);

    if (bookingResponse) {
      return bookingResponse;
    }

    return new Response("Not Found", { status: 404 });
  },
} satisfies ExportedHandler<Env>;
