import { env, createExecutionContext, waitOnExecutionContext } from "cloudflare:test";
import { describe, expect, it } from "vitest";

import worker from "../src/index";
import { cairoNow } from "../src/catalog";
import { parseQuoteRequest } from "../src/pricing";

const IncomingRequest = Request<unknown, IncomingRequestCfProperties>;

async function call(request: Request): Promise<Response> {
  const ctx = createExecutionContext();
  const response = await worker.fetch(
    request as unknown as InstanceType<typeof IncomingRequest>,
    env,
    ctx,
  );
  await waitOnExecutionContext(ctx);
  return response;
}

describe("cairoNow", () => {
  it("uses UTC+3 during Egypt summer time", () => {
    expect(cairoNow(new Date("2026-10-13T22:30:00Z"))).toEqual({
      date: "2026-10-14",
      time: "01:30",
    });
  });

  it("uses UTC+2 in winter", () => {
    expect(cairoNow(new Date("2026-12-01T10:00:00Z"))).toEqual({
      date: "2026-12-01",
      time: "12:00",
    });
  });
});

describe("parseQuoteRequest", () => {
  const valid = {
    slotId: "2026-10-15_1100",
    items: [{ ticketTypeId: "egyptian_adult", quantity: 2 }],
  };

  it("accepts a valid request", () => {
    expect(parseQuoteRequest(valid)).toEqual({ ok: true, value: valid });
  });

  it("ignores any client-sent price", () => {
    const result = parseQuoteRequest({
      ...valid,
      totalPiasters: 1,
      items: [{ ticketTypeId: "egyptian_adult", quantity: 2, pricePiasters: 1 }],
    });

    expect(result).toEqual({ ok: true, value: valid });
  });

  it("rejects bad shapes and quantities", () => {
    expect(parseQuoteRequest(null)).toEqual({ ok: false, error: "invalid_request" });
    expect(parseQuoteRequest({ slotId: "x", items: [] })).toEqual({ ok: false, error: "invalid_request" });

    for (const quantity of [0, -1, 1.5, "2", 11, Number.NaN]) {
      expect(
        parseQuoteRequest({ slotId: "x", items: [{ ticketTypeId: "a", quantity }] }),
      ).toEqual({ ok: false, error: "invalid_quantity" });
    }
  });

  it("rejects duplicate ticket types", () => {
    expect(
      parseQuoteRequest({
        slotId: "x",
        items: [
          { ticketTypeId: "a", quantity: 1 },
          { ticketTypeId: "a", quantity: 1 },
        ],
      }),
    ).toEqual({ ok: false, error: "duplicate_ticket_type" });
  });

  it("rejects more than 20 visitors", () => {
    expect(
      parseQuoteRequest({
        slotId: "x",
        items: [
          { ticketTypeId: "a", quantity: 10 },
          { ticketTypeId: "b", quantity: 10 },
          { ticketTypeId: "c", quantity: 1 },
        ],
      }),
    ).toEqual({ ok: false, error: "too_many_visitors" });
  });
});

describe("booking routes (no database needed)", () => {
  it("rejects quote without a token", async () => {
    const response = await call(
      new IncomingRequest("http://example.com/api/bookings/quote", {
        method: "POST",
        body: "{}",
      }),
    );

    expect(response.status).toBe(401);
  });

  it("rejects wrong methods", async () => {
    const quote = await call(new IncomingRequest("http://example.com/api/bookings/quote"));
    expect(quote.status).toBe(405);

    const catalog = await call(
      new IncomingRequest("http://example.com/api/catalog", { method: "POST" }),
    );
    expect(catalog.status).toBe(405);
  });
});