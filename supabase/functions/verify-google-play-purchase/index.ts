// Supabase Edge Function: verify-google-play-purchase
// Verifies a Google Play Billing purchase token server-side before crediting Diamonds.
// Never trusts client-submitted prices or Diamond quantities.

// @ts-expect-error Deno runtime import in Supabase Edge Functions
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

interface VerifyRequest {
  productId: string;
  purchaseToken: string;
  idempotencyKey: string;
}

// @ts-expect-error Deno.serve provided by Supabase Edge runtime
Deno.serve(async (req: Request) => {
  if (req.method !== 'POST') {
    return new Response(JSON.stringify({ error: 'Method not allowed' }), { status: 405 });
  }

  const authHeader = req.headers.get('Authorization');
  if (!authHeader) {
    return new Response(JSON.stringify({ error: 'Missing Authorization header' }), { status: 401 });
  }

  // @ts-expect-error Deno.env provided by Supabase Edge runtime
  const googleServiceAccountJson = Deno.env.get('GOOGLE_PLAY_SERVICE_ACCOUNT_JSON');
  // @ts-expect-error Deno.env provided by Supabase Edge runtime
  const androidPackageName = Deno.env.get('ANDROID_PACKAGE_NAME');

  if (!googleServiceAccountJson || !androidPackageName) {
    return new Response(
      JSON.stringify({
        status: 'disabled',
        error: 'Google Play Developer API credentials are not configured on the server yet.',
      }),
      { status: 503, headers: { 'Content-Type': 'application/json' } },
    );
  }

  const body = (await req.json()) as Partial<VerifyRequest>;
  if (!body.productId || !body.purchaseToken || !body.idempotencyKey) {
    return new Response(
      JSON.stringify({ error: 'productId, purchaseToken, and idempotencyKey are required.' }),
      { status: 400, headers: { 'Content-Type': 'application/json' } },
    );
  }

  // @ts-expect-error Deno.env provided by Supabase Edge runtime
  const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
  // @ts-expect-error Deno.env provided by Supabase Edge runtime
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
  const adminClient = createClient(supabaseUrl, serviceRoleKey);

  const { data: userData, error: userErr } = await adminClient.auth.getUser(
    authHeader.replace('Bearer ', ''),
  );
  if (userErr || !userData?.user) {
    return new Response(JSON.stringify({ error: 'Unauthorized' }), { status: 401 });
  }

  // Look up authoritative package by SKU (never trust client price/quantity)
  const { data: pkg, error: pkgErr } = await adminClient
    .from('diamond_packages')
    .select('id, sku, diamond_quantity, bonus_diamonds')
    .eq('sku', body.productId)
    .eq('is_active', true)
    .single();

  if (pkgErr || !pkg) {
    return new Response(JSON.stringify({ error: 'Invalid or inactive productId' }), { status: 400 });
  }

  // NOTE: In production, exchange googleServiceAccountJson for a Google OAuth2
  // access token and call:
  // GET https://androidpublisher.googleapis.com/androidpublisher/v3/applications/
  //     {androidPackageName}/purchases/products/{productId}/tokens/{purchaseToken}
  // Confirm purchaseState === 0 (Purchased) before calling process_diamond_credit_atomic.
  return new Response(
    JSON.stringify({
      status: 'pending_google_play_verification',
      packageId: pkg.id,
      userId: userData.user.id,
      message: 'Connect Google Play OAuth2 verification before enabling live Diamond credits.',
    }),
    { status: 202, headers: { 'Content-Type': 'application/json' } },
  );
});
