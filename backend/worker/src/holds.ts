import { getActiveSlot, type CairoNow } from "./catalog";
import {
  buildQuote,
  parseQuoteRequest,
  type QuoteRequest,
} from "./pricing";

export const HOLD_SECONDS = 600; // 10 minutes (FR-11)
export const MAX_LIVE_HOLDS_PER_USER = 2; // demo assumption, not from the SRS

export interface HoldRequest extends QuoteRequest {
  idempotencyKey: string;
}

export type HoldParse =
  | { ok: true; value: HoldRequest }
  | { ok: false; error: string };

export function parseHoldRequest(body: unknown): HoldParse {
  const base = parseQuoteRequest(body);

  if (!base.ok) {
    return base;
  }

  const key = (body as Record<string, unknown>).idempotencyKey;

  if (typeof key !== "string" || !/^[A-Za-z0-9_-]{16,64}$/.test(key)) {
    return { ok: false, error: "invalid_idempotency_key" };
  }

  return { ok: true, value: { ...base.value, idempotencyKey: key } };
}

export interface HoldItem {
  ticketTypeId: string;
  nameAr: string;
  nameEn: string;
  quantity: number;
  unitPricePiasters: number;
  lineTotalPiasters: number;
}

export interface Hold {
  bookingId: string;
  status: string;
  slotId: string;
  visitorCount: number;
  totalPiasters: number;
  currency: "EGP";
  holdExpiresAt: number; // Unix seconds
  items: HoldItem[];
}

export type HoldResult =
  | { ok: true; replayed: boolean; hold: Hold }
  | { ok: false; status: number; error: string; remaining?: number };

interface BookingRow {
  booking_id: string;
  slot_id: string;
  visitor_count: number;
  total_piasters: number;
  status: string;
  hold_expires_at: number | null;
  live: number;
}

interface ItemRow {
  ticket_type_id: string;
  ticket_name_ar: string;
  ticket_name_en: string;
  quantity: number;
  unit_price_piasters: number;
  line_total_piasters: number;
}

const BOOKING_SELECT = `
  SELECT booking_id, slot_id, visitor_count, total_piasters, status,
         hold_expires_at,
         COALESCE(hold_expires_at > unixepoch(), 0) AS live
  FROM bookings
`;

async function findByKey(
  db: D1Database,
  userId: string,
  key: string,
): Promise<BookingRow | null> {
  return db
    .prepare(`${BOOKING_SELECT} WHERE user_id = ?1 AND idempotency_key = ?2`)
    .bind(userId, key)
    .first<BookingRow>();
}

async function loadItems(
  db: D1Database,
  bookingId: string,
): Promise<ItemRow[]> {
  const result = await db
    .prepare(
      `SELECT ticket_type_id, ticket_name_ar, ticket_name_en, quantity,
              unit_price_piasters, line_total_piasters
       FROM booking_items
       WHERE booking_id = ?1
       ORDER BY ticket_type_id`,
    )
    .bind(bookingId)
    .all<ItemRow>();

  return result.results;
}

function toHold(row: BookingRow, items: ItemRow[]): Hold {
  return {
    bookingId: row.booking_id,
    status: row.status,
    slotId: row.slot_id,
    visitorCount: row.visitor_count,
    totalPiasters: row.total_piasters,
    currency: "EGP",
    holdExpiresAt: row.hold_expires_at ?? 0,
    items: items.map((item) => ({
      ticketTypeId: item.ticket_type_id,
      nameAr: item.ticket_name_ar,
      nameEn: item.ticket_name_en,
      quantity: item.quantity,
      unitPricePiasters: item.unit_price_piasters,
      lineTotalPiasters: item.line_total_piasters,
    })),
  };
}

function sameRequest(
  row: BookingRow,
  items: ItemRow[],
  request: HoldRequest,
): boolean {
  if (row.slot_id !== request.slotId) return false;
  if (items.length !== request.items.length) return false;

  const stored = new Map(items.map((i) => [i.ticket_type_id, i.quantity]));

  return request.items.every(
    (item) => stored.get(item.ticketTypeId) === item.quantity,
  );
}

async function replay(
  db: D1Database,
  row: BookingRow,
  request: HoldRequest,
): Promise<HoldResult> {
  const items = await loadItems(db, row.booking_id);

  if (!sameRequest(row, items, request)) {
    return { ok: false, status: 409, error: "idempotency_key_reused" };
  }

  if (row.status === "pending" && row.live !== 1) {
    return { ok: false, status: 409, error: "hold_expired" };
  }

  return { ok: true, replayed: true, hold: toHold(row, items) };
}

function errorText(error: unknown): string {
  if (!(error instanceof Error)) return String(error);

  const cause = (error as { cause?: unknown }).cause;

  return `${error.message} ${cause instanceof Error ? cause.message : ""}`;
}

export async function createHold(
  db: D1Database,
  userId: string,
  request: HoldRequest,
  now: CairoNow,
): Promise<HoldResult> {
  const existing = await findByKey(db, userId, request.idempotencyKey);

  if (existing) {
    return replay(db, existing, request);
  }

  // Price, slot and capacity are all recomputed from the database.
  const quote = await buildQuote(db, request, now);

  if (!quote.ok) {
    return quote;
  }

  const live = await db
    .prepare(
      `SELECT COUNT(*) AS n FROM bookings
       WHERE user_id = ?1 AND status = 'pending'
         AND hold_expires_at > unixepoch()`,
    )
    .bind(userId)
    .first<{ n: number }>();

  if ((live?.n ?? 0) >= MAX_LIVE_HOLDS_PER_USER) {
    return { ok: false, status: 429, error: "too_many_active_holds" };
  }

  const bookingId = crypto.randomUUID();

  const statements = [
    db
      .prepare(
        `INSERT INTO bookings
           (booking_id, user_id, slot_id, visitor_count, total_piasters,
            status, payment_status, hold_expires_at, idempotency_key)
         VALUES (?1, ?2, ?3, ?4, ?5, 'pending', 'not_started',
                 unixepoch() + ?6, ?7)`,
      )
      .bind(
        bookingId,
        userId,
        quote.quote.slot.id,
        quote.quote.visitorCount,
        quote.quote.totalPiasters,
        HOLD_SECONDS,
        request.idempotencyKey,
      ),
    ...quote.quote.items.map((line) =>
      db
        .prepare(
          `INSERT INTO booking_items
             (booking_id, ticket_type_id, ticket_name_ar, ticket_name_en,
              nationality_category, visitor_type, quantity,
              unit_price_piasters, line_total_piasters)
           VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9)`,
        )
        .bind(
          bookingId,
          line.ticketTypeId,
          line.nameAr,
          line.nameEn,
          line.nationalityCategory,
          line.visitorType,
          line.quantity,
          line.unitPricePiasters,
          line.lineTotalPiasters,
        ),
    ),
  ];

  try {
    // db.batch is atomic. The capacity trigger aborts the whole batch.
    await db.batch(statements);
  } catch (error) {
    const text = errorText(error);

    if (text.includes("slot_capacity_exceeded")) {
      const slot = await getActiveSlot(db, request.slotId);

      return {
        ok: false,
        status: 409,
        error: "insufficient_capacity",
        remaining: slot?.remaining ?? 0,
      };
    }

    if (text.includes("slot_not_available")) {
      return { ok: false, status: 409, error: "slot_not_available" };
    }

    if (text.includes("UNIQUE")) {
      // Same idempotency key arrived twice at the same moment.
      const again = await findByKey(db, userId, request.idempotencyKey);

      if (again) {
        return replay(db, again, request);
      }
    }

    throw error;
  }

  const created = await db
    .prepare(`${BOOKING_SELECT} WHERE booking_id = ?1`)
    .bind(bookingId)
    .first<BookingRow>();

  if (!created) {
    throw new Error("Hold was created but could not be read back.");
  }

  const items = await loadItems(db, bookingId);

  return { ok: true, replayed: false, hold: toHold(created, items) };
}
