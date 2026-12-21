// Supabase Edge Function: generate-financial-report
// Generates daily, weekly, or monthly financial reports from immutable ledgers.

// @ts-expect-error Deno runtime import in Supabase Edge Functions
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

// @ts-expect-error Deno.serve provided by Supabase Edge runtime
Deno.serve(async (req: Request) => {
  if (req.method !== 'GET' && req.method !== 'POST') {
    return new Response(JSON.stringify({ error: 'Method not allowed' }), { status: 405 });
  }

  const authHeader = req.headers.get('Authorization');
  if (!authHeader) {
    return new Response(JSON.stringify({ error: 'Unauthorized' }), { status: 401 });
  }

  const url = new URL(req.url);
  const period = url.searchParams.get('period') ?? 'daily'; // daily | weekly | monthly
  const days = period === 'monthly' ? 30 : period === 'weekly' ? 7 : 1;

  // @ts-expect-error Deno.env provided by Supabase Edge runtime
  const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
  // @ts-expect-error Deno.env provided by Supabase Edge runtime
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
  const admin = createClient(supabaseUrl, serviceRoleKey);

  const since = new Date(Date.now() - days * 24 * 60 * 60 * 1000).toISOString().slice(0, 10);
  const { data, error } = await admin
    .from('v_daily_financial_report')
    .select('*')
    .gte('report_date', since);

  if (error) {
    return new Response(JSON.stringify({ error: error.message }), { status: 500 });
  }

  return new Response(
    JSON.stringify({
      period,
      since,
      rows: data ?? [],
      generatedAt: new Date().toISOString(),
    }),
    { status: 200, headers: { 'Content-Type': 'application/json' } },
  );
});
