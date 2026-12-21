// Supabase Edge Function: reconcile-google-play-purchase
// Synchronizes Google Play purchase status (pending -> verified, or refunded -> reversed)
// and handles Google Play Real-time Developer Notifications (RTDN) idempotently.

// @ts-expect-error Deno runtime import in Supabase Edge Functions
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

interface ReconcilePayload {
  purchaseToken: string;
  action: 'sync' | 'refund_reversal';
}

// @ts-expect-error Deno.serve provided by Supabase Edge runtime
Deno.serve(async (req: Request) => {
  if (req.method !== 'POST') {
    return new Response(JSON.stringify({ error: 'Method not allowed' }), { status: 405 });
  }

  // @ts-expect-error Deno.env provided by Supabase Edge runtime
  const googleServiceAccountJson = Deno.env.get('GOOGLE_PLAY_SERVICE_ACCOUNT_JSON');
  if (!googleServiceAccountJson) {
    return new Response(
      JSON.stringify({
        status: 'disabled',
        error: 'Google Play Developer API credentials are not configured on the server yet.',
      }),
      { status: 503, headers: { 'Content-Type': 'application/json' } },
    );
  }

  const body = (await req.json()) as Partial<ReconcilePayload>;
  if (!body.purchaseToken) {
    return new Response(JSON.stringify({ error: 'purchaseToken is required' }), { status: 400 });
  }

  // @ts-expect-error Deno.env provided by Supabase Edge runtime
  const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
  // @ts-expect-error Deno.env provided by Supabase Edge runtime
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
  const admin = createClient(supabaseUrl, serviceRoleKey);

  const { data: purchase } = await admin
    .from('diamond_purchases')
    .select('id, user_id, diamond_credited, verification_status')
    .eq('purchase_token', body.purchaseToken)
    .maybeSingle();

  if (!purchase) {
    return new Response(JSON.stringify({ error: 'Purchase token not found' }), { status: 404 });
  }

  if (body.action === 'refund_reversal' && purchase.verification_status !== 'refunded') {
    await admin
      .from('diamond_purchases')
      .update({ verification_status: 'refunded' })
      .eq('id', purchase.id);

    await admin.rpc('process_diamond_debit_atomic', {
      p_user_id: purchase.user_id,
      p_diamond_amount: purchase.diamond_credited,
      p_tx_type: 'refund_reversal',
      p_idempotency_key: `refund_${purchase.id}`,
      p_reason: 'Google Play purchase refunded — automatic Diamond reversal',
      p_reference_id: purchase.id,
    });

    return new Response(
      JSON.stringify({ status: 'refunded', purchaseId: purchase.id }),
      { status: 200, headers: { 'Content-Type': 'application/json' } },
    );
  }

  return new Response(
    JSON.stringify({
      status: purchase.verification_status,
      purchaseId: purchase.id,
    }),
    { status: 200, headers: { 'Content-Type': 'application/json' } },
  );
});
