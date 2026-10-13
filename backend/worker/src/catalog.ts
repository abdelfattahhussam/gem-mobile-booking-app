export interface CairoNow {
  date: string; // YYYY-MM-DD
  time: string; // HH:MM
}

// Visit slots are stored as Cairo local date/time, so "future" is judged in Cairo time.
export function cairoNow(now: Date = new Date()): CairoNow {
  const parts = new Intl.DateTimeFormat("en-GB", {
    timeZone: "Africa/Cairo",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
    hour: "2-digit",
    minute: "2-digit",
    hourCycle: "h23",
  }).formatToParts(now);

  const get = (type: string): string =>
    parts.find((part) => part.type === type)?.value ?? "";

  return {
    date: `${get("year")}-${get("month")}-${get("day")}`,
    time: `${get("hour")}:${get("minute")}`,
  };
}

export interface TicketTypeRow {
  id: string;
  nationality_category: string;
  visitor_type: string;
  name_ar: string;
  name_en: string;
  description_ar: string;
  description_en: string;
  price_piasters: number;
  currency: string;
  requires_eligibility_proof: number;
  eligibility_notes_ar: string;
  eligibility_notes_en: string;
}

export interface SlotRow {
  id: string;
  visit_date: string;
  start_time: string;
  end_time: string | null;
  capacity: number;
  remaining: number;
}

export const TICKET_TYPE_COLUMNS = `
  id, nationality_category, visitor_type, name_ar, name_en,
  description_ar, description_en, price_piasters, currency,
  requires_eligibility_proof, eligibility_notes_ar, eligibility_notes_en
`;

// Remaining = capacity - confirmed - pending holds that have not expired.
// Same rule as the capacity triggers in migration 0001.
const SLOT_SELECT = `
  SELECT
    s.id, s.visit_date, s.start_time, s.end_time, s.capacity,
    MAX(
      0,
      s.capacity - COALESCE((
        SELECT SUM(b.visitor_count)
        FROM bookings b
        WHERE b.slot_id = s.id
          AND (
            b.status = 'confirmed'
            OR (b.status = 'pending' AND b.hold_expires_at > unixepoch())
          )
      ), 0)
    ) AS remaining
  FROM visit_slots s
`;

export async function listTicketTypes(
  db: D1Database,
): Promise<TicketTypeRow[]> {
  const result = await db
    .prepare(
      `SELECT ${TICKET_TYPE_COLUMNS}
       FROM ticket_types
       WHERE is_active = 1
       ORDER BY nationality_category, visitor_type`,
    )
    .all<TicketTypeRow>();

  return result.results;
}

export async function listUpcomingSlots(
  db: D1Database,
  now: CairoNow,
): Promise<SlotRow[]> {
  const result = await db
    .prepare(
      `${SLOT_SELECT}
       WHERE s.is_active = 1
         AND (s.visit_date > ?1 OR (s.visit_date = ?1 AND s.start_time > ?2))
       ORDER BY s.visit_date, s.start_time
       LIMIT 300`,
    )
    .bind(now.date, now.time)
    .all<SlotRow>();

  return result.results;
}

export async function getActiveSlot(
  db: D1Database,
  slotId: string,
): Promise<SlotRow | null> {
  return db
    .prepare(`${SLOT_SELECT} WHERE s.id = ?1 AND s.is_active = 1`)
    .bind(slotId)
    .first<SlotRow>();
}

export function isSlotInFuture(slot: SlotRow, now: CairoNow): boolean {
  return (
    slot.visit_date > now.date ||
    (slot.visit_date === now.date && slot.start_time > now.time)
  );
}