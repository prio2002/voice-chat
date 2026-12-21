import { createClient, type SupabaseClient } from 'https://esm.sh/@supabase/supabase-js@2';

export const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

export function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
}

export async function requireAdminPermission(
  req: Request,
  permission: string
): Promise<{ client: SupabaseClient; userId: string } | Response> {
  const authHeader = req.headers.get('Authorization');
  if (!authHeader) {
    return jsonResponse({ error: 'Unauthorized: missing Authorization header' }, 401);
  }

  const supabaseUrl = Deno.env.get('SUPABASE_URL') ?? '';
  const supabaseAnonKey = Deno.env.get('SUPABASE_ANON_KEY') ?? '';
  const client = createClient(supabaseUrl, supabaseAnonKey, {
    global: { headers: { Authorization: authHeader } },
  });

  const { data: userData, error: userErr } = await client.auth.getUser();
  if (userErr || !userData?.user) {
    return jsonResponse({ error: 'Unauthorized: invalid or expired token' }, 401);
  }

  const { data: allowed, error: permErr } = await client.rpc('has_admin_permission', {
    p_permission: permission,
  });

  if (permErr || !allowed) {
    return jsonResponse({ error: `Forbidden: missing permission "${permission}"` }, 403);
  }

  return { client, userId: userData.user.id };
}
