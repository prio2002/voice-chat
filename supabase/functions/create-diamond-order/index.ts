// Supabase Edge Function: create-diamond-order
// Creates an authoritative BDT payment order for approved Bangladesh gateways
// (SSLCOMMERZ / shurjoPay supporting bKash, Nagad, and Cards).
// Stays DISABLED until merchant approval & server-side credentials are set.

// @ts-expect-error Deno runtime import in Supabase Edge Functions
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { PAYMENT_PROVIDERS } from '../_shared/payment_provider.ts';

interface CreateOrderBody {
  packageId: string;
  providerCode: 'sslcommerz' | 'shurjopay' | 'international_cards';
  idempotencyKey: string;
}

// @ts-expect-error Deno.serve provided by Supabase Edge runtime
Deno.serve(async (req: Request) => {
  if (req.method !== 'POST') {
    return new Response(JSON.stringify({ error: 'Method not allowed' }), { status: 405 });
  }

  const authHeader = req.headers.get('Authorization');
  if (!authHeader) {
    return new Response(JSON.stringify({ error: 'Unauthorized' }), { status: 401 });
  }

  const body = (await req.json()) as Partial<CreateOrderBody>;
  if (!body.packageId || !body.providerCode || !body.idempotencyKey) {
    return new Response(
      JSON.stringify({ error: 'packageId, providerCode, and idempotencyKey are required.' }),
      { status: 400, headers: { 'Content-Type': 'application/json' } },
    );
  }

  const adapter = PAYMENT_PROVIDERS[body.providerCode];
  if (!adapter || !adapter.isEnabled) {
    return new Response(
      JSON.stringify({
        status: 'disabled',
        providerCode: body.providerCode,
        error: `Bangladesh gateway "${body.providerCode}" is disabled pending merchant approval.`,
      }),
      { status: 503, headers: { 'Content-Type': 'application/json' } },
    );
  }

  // @ts-expect-error Deno.env provided by Supabase Edge runtime
  const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
  // @ts-expect-error Deno.env provided by Supabase Edge runtime
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
  const admin = createClient(supabaseUrl, serviceRoleKey);

  const { data: userData, error: userErr } = await admin.auth.getUser(
    authHeader.replace('Bearer ', ''),
  );
  if (userErr || !userData?.user) {
    return new Response(JSON.stringify({ error: 'Unauthorized' }), { status: 401 });
  }

  // Authoritative package lookup (never trust client-submitted price)
  const { data: pkg, error: pkgErr } = await admin
    .from('diamond_packages')
    .select('id, price_minor, currency_code')
    .eq('id', body.packageId)
    .eq('is_active', true)
    .single();

  if (pkgErr || !pkg) {
    return new Response(JSON.stringify({ error: 'Invalid or inactive packageId' }), { status: 400 });
  }

  const { data: order, error: orderErr } = await admin
    .from('payment_orders')
    .insert({
      user_id: userData.user.id,
      package_id: pkg.id,
      provider_code: body.providerCode,
      idempotency_key: body.idempotencyKey,
      currency_code: pkg.currency_code,
      amount_minor: pkg.price_minor,
      status: 'pending',
    })
    .select('id')
    .single();

  if (orderErr || !order) {
    return new Response(
      JSON.stringify({ error: 'Could not create order (possible duplicate idempotencyKey).' }),
      { status: 409, headers: { 'Content-Type': 'application/json' } },
    );
  }

  const gatewayRes = await adapter.createPayment({
    orderId: order.id,
    amountMinor: pkg.price_minor,
    currencyCode: pkg.currency_code,
    customerEmail: userData.user.email,
    idempotencyKey: body.idempotencyKey,
  });

  return new Response(JSON.stringify({ orderId: order.id, gateway: gatewayRes }), {
    status: 200,
    headers: { 'Content-Type': 'application/json' },
  });
});
