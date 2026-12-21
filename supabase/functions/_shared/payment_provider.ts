/**
 * Provider-Independent Payment Adapter Architecture for MyVoice.
 *
 * IMPORTANT:
 * All local & international payment gateways remain DISABLED until the
 * business receives written merchant approval. Never store provider secrets
 * in Flutter, React, or public Supabase config — use server-side env vars only.
 */

export interface CreatePaymentInput {
  orderId: string;
  amountMinor: number;
  currencyCode: string;
  customerEmail?: string;
  idempotencyKey: string;
}

export interface PaymentProviderResult {
  providerCode: string;
  externalRef: string;
  status: 'pending' | 'verified' | 'failed' | 'refunded' | 'disabled';
  checkoutUrl?: string;
  message?: string;
}

export interface PaymentProvider {
  readonly code: string;
  readonly isEnabled: boolean;
  createPayment(input: CreatePaymentInput): Promise<PaymentProviderResult>;
  verifyPayment(externalRef: string): Promise<PaymentProviderResult>;
  handleWebhook(rawBody: string, headers: Headers): Promise<{ valid: boolean; eventId?: string }>;
  refundPayment(externalRef: string, amountMinor: number): Promise<PaymentProviderResult>;
  getTransactionStatus(externalRef: string): Promise<PaymentProviderResult>;
}

/**
 * Safe disabled adapter used for SSLCOMMERZ / shurjoPay / Payout providers
 * until merchant approval and server-side credentials are configured.
 */
export class DisabledPaymentProvider implements PaymentProvider {
  readonly isEnabled = false;
  constructor(public readonly code: string) {}

  private disabledResponse(ref = ''): PaymentProviderResult {
    return {
      providerCode: this.code,
      externalRef: ref,
      status: 'disabled',
      message: `Provider "${this.code}" is disabled pending merchant approval and server configuration.`,
    };
  }

  async createPayment(): Promise<PaymentProviderResult> {
    return this.disabledResponse();
  }
  async verifyPayment(ref: string): Promise<PaymentProviderResult> {
    return this.disabledResponse(ref);
  }
  async handleWebhook(): Promise<{ valid: boolean }> {
    return { valid: false };
  }
  async refundPayment(ref: string): Promise<PaymentProviderResult> {
    return this.disabledResponse(ref);
  }
  async getTransactionStatus(ref: string): Promise<PaymentProviderResult> {
    return this.disabledResponse(ref);
  }
}

export const SUPPORTED_INTL_CURRENCIES = [
  'USD', 'BDT', 'INR', 'PKR', 'IDR', 'SAR', 'MYR', 'NGN', 'KES', 'GHS',
] as const;

export const PAYMENT_PROVIDERS: Record<string, PaymentProvider> = {
  sslcommerz: new DisabledPaymentProvider('sslcommerz'),
  shurjopay: new DisabledPaymentProvider('shurjopay'),
  international_cards: new DisabledPaymentProvider('international_cards'),
  bkash_payout: new DisabledPaymentProvider('bkash_payout'),
  nagad_payout: new DisabledPaymentProvider('nagad_payout'),
};
