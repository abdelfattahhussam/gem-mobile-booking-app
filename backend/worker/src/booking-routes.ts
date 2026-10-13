import { verifyFirebaseIdToken } from "./firebase-auth";
import { cairoNow, listTicketTypes, listUpcomingSlots } from "./catalog";
import { createHold, parseHoldRequest } from "./holds";
import { buildQuote, parseQuoteRequest } from "./pricing";

const MAX_BODY_BYTES = 4096;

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

function bearerToken(request: Request): string | null {
  const match = request.headers
    .get("Authorization")
    ?.match(/^Bearer\s+(\S+)$/i);

  return match?.[1] ?? null;
}

// Returns the verified Firebase uid, or an error Response.
async function authenticate(request: Request): Promise<string | Response> {
  const token = bearerToken(request);

  if (!token) {
    return json({ error: "missing_or_invalid_bearer_token" }, 401);
  }

  try {
    const identity = await verifyFirebaseIdToken(token);

    return identity.uid;
  } catch {
    return json({ error: "invalid_or_expired_firebase_id_token" }, 401);
  }
}

// Returns the parsed JSON body, or an error Response.
async function readJson(request: Request): Promise<unknown | Response> {
  const text = await request.text();

  if (text.length > MAX_BODY_BYTES) {
    return json({ error: "request_too_large" }, 413);
  }

  try {
    return JSON.parse(text);
  } catch {
    return json({ error: "invalid_json" }, 400);
  }
}

// Returns null when the path is not a booking route.
export async function handleBookingRoutes(
  request: Request,
  env: Env,
  url: URL,
): Promise<Response | null> {
  if (url.pathname === "/api/catalog") {
    if (request.method !== "GET") {
      return json({ error: "method_not_allowed" }, 405, { Allow: "GET" });
    }

    try {
      const now = cairoNow();
      const [ticketTypes, slots] = await Promise.all([
        listTicketTypes(env.DB),
        listUpcomingSlots(env.DB, now),
      ]);

      return json({
        ticketTypes: ticketTypes.map((row) => ({
          id: row.id,
          nationalityCategory: row.nationality_category,
          visitorType: row.visitor_type,
          nameAr: row.name_ar,
          nameEn: row.name_en,
          descriptionAr: row.description_ar,
          descriptionEn: row.description_en,
          pricePiasters: row.price_piasters,
          currency: row.currency,
          requiresEligibilityProof: row.requires_eligibility_proof === 1,
          eligibilityNotesAr: row.eligibility_notes_ar,
          eligibilityNotesEn: row.eligibility_notes_en,
        })),
        slots: slots.map((row) => ({
          id: row.id,
          date: row.visit_date,
          startTime: row.start_time,
          endTime: row.end_time,
          capacity: row.capacity,
          remaining: row.remaining,
        })),
      });
    } catch {
      return json({ error: "database_error" }, 500);
    }
  }

  if (url.pathname === "/api/bookings/quote") {
    if (request.method !== "POST") {
      return json({ error: "method_not_allowed" }, 405, { Allow: "POST" });
    }

    const auth = await authenticate(request);

    if (auth instanceof Response) return auth;

    const body = await readJson(request);

    if (body instanceof Response) return body;

    const parsed = parseQuoteRequest(body);

    if (!parsed.ok) {
      return json({ error: parsed.error }, 400);
    }

    try {
      const result = await buildQuote(env.DB, parsed.value, cairoNow());

      if (!result.ok) {
        return json(
          {
            error: result.error,
            ...(result.remaining !== undefined
              ? { remaining: result.remaining }
              : {}),
          },
          result.status,
        );
      }

      return json({ quote: result.quote });
    } catch {
      return json({ error: "database_error" }, 500);
    }
  }

  if (url.pathname === "/api/bookings/hold") {
    if (request.method !== "POST") {
      return json({ error: "method_not_allowed" }, 405, { Allow: "POST" });
    }

    const auth = await authenticate(request);

    if (auth instanceof Response) return auth;

    const body = await readJson(request);

    if (body instanceof Response) return body;

    const parsed = parseHoldRequest(body);

    if (!parsed.ok) {
      return json({ error: parsed.error }, 400);
    }

    try {
      const result = await createHold(env.DB, auth, parsed.value, cairoNow());

      if (!result.ok) {
        return json(
          {
            error: result.error,
            ...(result.remaining !== undefined
              ? { remaining: result.remaining }
              : {}),
          },
          result.status,
        );
      }

      return json(
        { replayed: result.replayed, hold: result.hold },
        result.replayed ? 200 : 201,
      );
    } catch {
      return json({ error: "database_error" }, 500);
    }
  }

  return null;
}