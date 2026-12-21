import { corsHeaders, jsonResponse, requireAdminPermission } from '../_shared/admin_guard.ts';

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders });

  const guard = await requireAdminPermission(req, 'wallet.adjust');
  if (guard instanceof Response) return guard;

  const { client } = guard;
  try {
    const { requestId, approve, note = '' } = await req.json();
    if (!requestId || typeof approve !== 'boolean') {
      return jsonResponse({ error: 'requestId and boolean approve are required' }, 400);
    }

    const { data, error } = await client.rpc('approve_wallet_adjustment', {
      p_request_id: requestId,
      p_approve: approve,
      p_note: note,
    });

    if (error) return jsonResponse({ error: error.message }, 400);
    return jsonResponse(data);
  } catch (err) {
    return jsonResponse({ error: String(err) }, 500);
  }
});
