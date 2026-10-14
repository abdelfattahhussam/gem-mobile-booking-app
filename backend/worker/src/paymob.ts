import { createHmac, timingSafeEqual } from "node:crypto";

export const DEFAULT_PAYMOB_BASE_URL = "https://accept.paymob.com";
export const CANDIDATE_PAYMOB_INTEGRATION_ID = 5985812;

export interface PaymobConfig {
  baseUrl: string;
  secretKey: string;
  publicKey: string;
  integrationId: number;
  hmacSecret: string;
  appUrl: string;
}

export function getPaymobConfig(env: Record<string, unknown>): PaymobConfig {
  const baseUrl =
    (typeof env.PAYMOB_BASE_URL === "string" && env.PAYMOB_BASE_URL.trim()) ||
    DEFAULT_PAYMOB_BASE_URL;

  const secretKey =
    typeof env.PAYMOB_SECRET_KEY === "string"
      ? env.PAYMOB_SECRET_KEY.trim()
      : "";

  const publicKey =
    typeof env.PAYMOB_PUBLIC_KEY === "string"
      ? env.PAYMOB_PUBLIC_KEY.trim()
      : "";

  let integrationId = CANDIDATE_PAYMOB_INTEGRATION_ID;
  if (env.PAYMOB_INTEGRATION_ID) {
    const parsed = parseInt(String(env.PAYMOB_INTEGRATION_ID).trim(), 10);
    if (!Number.isNaN(parsed) && parsed > 0) {
      integrationId = parsed;
    }
  }

  const hmacSecret =
    typeof env.PAYMOB_HMAC_SECRET === "string"
      ? env.PAYMOB_HMAC_SECRET.trim()
      : "";

  const appUrl =
    (typeof env.APP_URL === "string" && env.APP_URL.trim()) ||
    "http://localhost:8787";

  return {
    baseUrl: baseUrl.replace(/\/+$/, ""),
    secretKey,
    publicKey,
    integrationId,
    hmacSecret,
    appUrl: appUrl.replace(/\/+$/, ""),
  };
}

export interface CustomerBillingData {
  firstName: string;
  lastName: string;
  email: string;
  phoneNumber: string;
  street?: string;
  building?: string;
  floor?: string;
  apartment?: string;
  city?: string;
  state?: string;
  country?: string;
}

export interface IntentionItem {
  name: string;
  amount: number; // in piasters/cents
  description?: string;
  quantity: number;
}

export interface CreateIntentionParams {
  amountPiasters: number;
  currency: string;
  specialReference: string;
  billingData: CustomerBillingData;
  items: IntentionItem[];
}

export interface CreateIntentionResult {
  intentionId: string;
  clientSecret: string;
  checkoutUrl: string;
  paymobOrderId?: string;
}

export function buildPaymobCheckoutUrl(
  baseUrl: string,
  publicKey: string,
  clientSecret: string,
): string {
  const cleanBase = baseUrl.replace(/\/+$/, "");
  return `${cleanBase}/unifiedcheckout/?publicKey=${encodeURIComponent(publicKey)}&clientSecret=${encodeURIComponent(clientSecret)}`;
}

export async function createPaymobIntention(
  config: PaymobConfig,
  params: CreateIntentionParams,
  fetchFn: typeof fetch = fetch,
): Promise<CreateIntentionResult> {
  if (!config.secretKey) {
    throw new Error("Missing PAYMOB_SECRET_KEY in server configuration.");
  }
  if (!config.publicKey) {
    throw new Error("Missing PAYMOB_PUBLIC_KEY in server configuration.");
  }

  const notificationUrl = `${config.appUrl}/api/payments/paymob/webhook`;
  const redirectionUrl = `${config.appUrl}/api/payments/paymob/return`;

  const payload = {
    amount: params.amountPiasters,
    currency: params.currency,
    payment_methods: [config.integrationId],
    items: params.items.map((item) => ({
      name: item.name,
      amount: item.amount,
      description: item.description ?? item.name,
      quantity: item.quantity,
    })),
    special_reference: params.specialReference,
    billing_data: {
      first_name: params.billingData.firstName,
      last_name: params.billingData.lastName,
      email: params.billingData.email,
      phone_number: params.billingData.phoneNumber,
      apartment: params.billingData.apartment ?? "NA",
      floor: params.billingData.floor ?? "NA",
      street: params.billingData.street ?? "NA",
      building: params.billingData.building ?? "NA",
      shipping_method: "NA",
      postal_code: "NA",
      city: params.billingData.city ?? "Cairo",
      state: params.billingData.state ?? "Cairo",
      country: params.billingData.country ?? "EGY",
    },
    customer: {
      first_name: params.billingData.firstName,
      last_name: params.billingData.lastName,
      email: params.billingData.email,
    },
    notification_url: notificationUrl,
    redirection_url: redirectionUrl,
  };

  const url = `${config.baseUrl}/v1/intention/`;
  const response = await fetchFn(url, {
    method: "POST",
    headers: {
      Authorization: `Token ${config.secretKey}`,
      "Content-Type": "application/json",
      Accept: "application/json",
    },
    body: JSON.stringify(payload),
  });

  if (!response.ok) {
    let errorDetail = "";
    try {
      errorDetail = await response.text();
    } catch {
      // ignore
    }
    throw new Error(
      `Paymob Intention API failed with status ${response.status}: ${errorDetail}`,
    );
  }

  const data = (await response.json()) as Record<string, unknown>;
  const intentionId = String(data.id ?? "");
  const clientSecret = String(data.client_secret ?? "");
  const paymobOrderId =
    data.intention_order_id !== undefined
      ? String(data.intention_order_id)
      : undefined;

  if (!clientSecret) {
    throw new Error("Paymob response missing client_secret.");
  }

  const checkoutUrl = buildPaymobCheckoutUrl(
    config.baseUrl,
    config.publicKey,
    clientSecret,
  );

  return {
    intentionId,
    clientSecret,
    checkoutUrl,
    paymobOrderId,
  };
}

export const PAYMOB_TRANSACTION_HMAC_FIELDS = [
  "amount_cents",
  "created_at",
  "currency",
  "error_occured",
  "has_parent_transaction",
  "id",
  "integration_id",
  "is_3d_secure",
  "is_auth",
  "is_capture",
  "is_refunded",
  "is_standalone_payment",
  "is_voided",
  "order.id",
  "owner",
  "pending",
  "source_data.pan",
  "source_data.sub_type",
  "source_data.type",
  "success",
] as const;

function formatHmacField(val: unknown): string {
  if (val === undefined || val === null) {
    return "";
  }
  if (typeof val === "boolean") {
    return val ? "true" : "false";
  }
  return String(val);
}

export function buildPaymobHmacString(obj: Record<string, unknown>): string {
  const parts: string[] = [];

  for (const field of PAYMOB_TRANSACTION_HMAC_FIELDS) {
    let val: unknown;

    if (field === "order.id") {
      const order = obj.order as Record<string, unknown> | undefined;
      val = order?.id;
    } else if (field === "source_data.pan") {
      const source = obj.source_data as Record<string, unknown> | undefined;
      val = source?.pan;
    } else if (field === "source_data.sub_type") {
      const source = obj.source_data as Record<string, unknown> | undefined;
      val = source?.sub_type;
    } else if (field === "source_data.type") {
      const source = obj.source_data as Record<string, unknown> | undefined;
      val = source?.type;
    } else {
      val = obj[field];
    }

    parts.push(formatHmacField(val));
  }

  return parts.join("");
}

export function computePaymobHmac(
  obj: Record<string, unknown>,
  hmacSecret: string,
): string {
  const concatenated = buildPaymobHmacString(obj);
  return createHmac("sha512", hmacSecret)
    .update(concatenated, "utf8")
    .digest("hex")
    .toLowerCase();
}

export function verifyPaymobTransactionHmac(
  obj: Record<string, unknown>,
  receivedHmac: string | null | undefined,
  hmacSecret: string,
): boolean {
  if (!receivedHmac || typeof receivedHmac !== "string" || !hmacSecret) {
    return false;
  }

  const computed = computePaymobHmac(obj, hmacSecret);

  try {
    const bufComputed = Buffer.from(computed, "utf8");
    const bufReceived = Buffer.from(receivedHmac.trim().toLowerCase(), "utf8");

    if (bufComputed.length !== bufReceived.length) {
      return false;
    }

    return timingSafeEqual(bufComputed, bufReceived);
  } catch {
    return false;
  }
}
