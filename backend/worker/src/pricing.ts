import {
  TICKET_TYPE_COLUMNS,
  getActiveSlot,
  isSlotInFuture,
  type CairoNow,
  type TicketTypeRow,
} from "./catalog";

// Demo limits (assumptions, not from the SRS). Adjust in one place.
export const MAX_QUANTITY_PER_TYPE = 10;
export const MAX_VISITORS_PER_BOOKING = 20;
const MAX_ITEMS = 10;
const MAX_ID_LENGTH = 64;

export interface QuoteItemRequest {
  ticketTypeId: string;
  quantity: number;
}

export interface QuoteRequest {
  slotId: string;
  items: QuoteItemRequest[];
}

export type ParseResult =
  | { ok: true; value: QuoteRequest }
  | { ok: false; error: string };

// Only slotId, ticketTypeId and quantity are read.
// Any price, total, or other field sent by the client is ignored.
export function parseQuoteRequest(body: unknown): ParseResult {
  if (typeof body !== "object" || body === null || Array.isArray(body)) {
    return { ok: false, error: "invalid_request" };
  }

  const { slotId, items } = body as Record<string, unknown>;

  if (
    typeof slotId !== "string" ||
    slotId.trim().length === 0 ||
    slotId.length > MAX_ID_LENGTH
  ) {
    return { ok: false, error: "invalid_request" };
  }

  if (!Array.isArray(items) || items.length === 0 || items.length > MAX_ITEMS) {
    return { ok: false, error: "invalid_request" };
  }

  const seen = new Set<string>();
  const parsed: QuoteItemRequest[] = [];
  let visitors = 0;

  for (const raw of items) {
    if (typeof raw !== "object" || raw === null || Array.isArray(raw)) {
      return { ok: false, error: "invalid_request" };
    }

    const { ticketTypeId, quantity } = raw as Record<string, unknown>;

    if (
      typeof ticketTypeId !== "string" ||
      ticketTypeId.trim().length === 0 ||
      ticketTypeId.length > MAX_ID_LENGTH
    ) {
      return { ok: false, error: "invalid_request" };
    }

    if (
      typeof quantity !== "number" ||
      !Number.isInteger(quantity) ||
      quantity < 1 ||
      quantity > MAX_QUANTITY_PER_TYPE
    ) {
      return { ok: false, error: "invalid_quantity" };
    }

    if (seen.has(ticketTypeId)) {
      return { ok: false, error: "duplicate_ticket_type" };
    }

    seen.add(ticketTypeId);
    visitors += quantity;
    parsed.push({ ticketTypeId, quantity });
  }

  if (visitors > MAX_VISITORS_PER_BOOKING) {
    return { ok: false, error: "too_many_visitors" };
  }

  return { ok: true, value: { slotId: slotId.trim(), items: parsed } };
}

export interface QuoteLine {
  ticketTypeId: string;
  nameAr: string;
  nameEn: string;
  nationalityCategory: string;
  visitorType: string;
  quantity: number;
  unitPricePiasters: number;
  lineTotalPiasters: number;
  requiresEligibilityProof: boolean;
}

export interface Quote {
  slotId: string;
  slot: { id: string; date: string; startTime: string };
  items: QuoteLine[];
  visitorCount: number;
  subtotalPiasters: number;
  discountPiasters: number;
  totalPiasters: number;
  currency: "EGP";
  remainingCapacity: number;
  // A quote is information only. It does NOT reserve seats.
  reservesSeats: false;
}

export type QuoteResult =
  | { ok: true; quote: Quote }
  | { ok: false; status: number; error: string; remaining?: number };

export async function buildQuote(
  db: D1Database,
  request: QuoteRequest,
  now: CairoNow,
): Promise<QuoteResult> {
  const slot = await getActiveSlot(db, request.slotId);

  if (!slot) {
    return { ok: false, status: 404, error: "slot_not_found" };
  }

  if (!isSlotInFuture(slot, now)) {
    return { ok: false, status: 409, error: "slot_in_past" };
  }

  const ids = request.items.map((item) => item.ticketTypeId);
  const placeholders = ids.map((_, index) => `?${index + 1}`).join(", ");

  const typeResult = await db
    .prepare(
      `SELECT ${TICKET_TYPE_COLUMNS}
       FROM ticket_types
       WHERE is_active = 1 AND id IN (${placeholders})`,
    )
    .bind(...ids)
    .all<TicketTypeRow>();

  const typesById = new Map(typeResult.results.map((row) => [row.id, row]));

  const lines: QuoteLine[] = [];
  let visitorCount = 0;
  let totalPiasters = 0;

  for (const item of request.items) {
    const type = typesById.get(item.ticketTypeId);

    if (!type) {
      return { ok: false, status: 422, error: "ticket_type_not_available" };
    }

    const lineTotal = type.price_piasters * item.quantity;

    lines.push({
      ticketTypeId: type.id,
      nameAr: type.name_ar,
      nameEn: type.name_en,
      nationalityCategory: type.nationality_category,
      visitorType: type.visitor_type,
      quantity: item.quantity,
      unitPricePiasters: type.price_piasters,
      lineTotalPiasters: lineTotal,
      requiresEligibilityProof: type.requires_eligibility_proof === 1,
    });

    visitorCount += item.quantity;
    totalPiasters += lineTotal;
  }

  if (visitorCount > slot.remaining) {
    return {
      ok: false,
      status: 409,
      error: "insufficient_capacity",
      remaining: slot.remaining,
    };
  }

  return {
    ok: true,
    quote: {
      slotId: slot.id,
      slot: { id: slot.id, date: slot.visit_date, startTime: slot.start_time },
      items: lines,
      visitorCount,
      subtotalPiasters: totalPiasters,
      discountPiasters: 0,
      totalPiasters,
      currency: "EGP",
      remainingCapacity: slot.remaining,
      reservesSeats: false,
    },
  };
}