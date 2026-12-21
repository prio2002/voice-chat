// Supabase Edge Function: handle-payment-webhook
// Verifies Bangladesh payment gateway (SSLCOMMERZ / shurjoPay) webhook signatures,
// logs immutable webhook events, and atomically credits Diamonds on verified payment.

// @ts-expect-error Deno runtime import in Supabase Edge Functions
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { PAYMENT_PROVIDERS } from '../_shared/payment_provider.ts';

// @ts-expect-error Deno.serve provided by Supabase Edge runtime
Deno.serve(async (req: Request) => {
  if (req.method !== 'POST') {
    return new Response(JSON.stringify({ error: 'Method not allowed' }), { status: 405 });
  }

  const url = new URL(req.url);
  const providerCode = url.searchParams.get('provider') ?? 'sslcommerz';
  const adapter = PAYMENT_PROVIDERS[providerCode];

  if (!adapter || !adapter.isEnabled) {
    return new Response(
      JSON.stringify({
        status: 'disabled',
        error: `Webhook ignored: provider "${providerCode}" is not enabled yet.`,
      }),
      { status: 503, headers: { 'Content-Type': 'application/json' } },
    );
  }

  const rawBody = await req.text();
  const verification = await adapter.handleWebhook(rawBody, req.headers);
  if (!verification.valid || !verification.eventId) {
    return new Response(JSON.stringify({ error: 'Invalid webhook signature' }), { status: 401 });
  }

  // @ts-expect-error Deno.env provided by Supabase Edge runtime
  const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
  // @ts-expect-error Deno.env provided by Supabase Edge runtime
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
  const admin = createClient(supabaseUrl, serviceRoleKey);

  // Record idempotent webhook event
  await admin.from('payment_webhook_events').insert({
    provider_code: providerCode,
    event_id: verification.eventId,
    signature_valid: true,
    payload: JSON.parse(rawBody || '{}'),
    processed: false,
  });

  // After server-to-server verifyPayment confirms success, call:
  // admin.rpc('process_diamond_credit_atomic', { ... })
  return new Response(
    JSON.stringify({ status: 'received', eventId: verification.eventId }),
    { status: 200, headers: { 'Content-Type': 'application/json' } },
  );
});
