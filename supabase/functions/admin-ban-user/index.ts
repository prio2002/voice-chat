import { corsHeaders, jsonResponse, requireAdminPermission } from '../_shared/admin_guard.ts';

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders });

  const guard = await requireAdminPermission(req, 'moderation.suspend');
  if (guard instanceof Response) return guard;

  const { client, userId: adminId } = guard;
  try {
    const { targetUserId, reason, banType = 'temporary', expiresAt = null } = await req.json();
    if (!targetUserId || !reason) {
      return jsonResponse({ error: 'targetUserId and reason are required' }, 400);
    }

    const { data, error } = await client
      .from('user_bans')
      .insert({
        user_id: targetUserId,
        reason,
        ban_type: banType,
        expires_at: expiresAt,
        banned_by: adminId,
      })
      .select()
      .single();

    if (error) return jsonResponse({ error: error.message }, 400);

    return jsonResponse({ status: 'ok', ban: data });
  } catch (err) {
    return jsonResponse({ error: String(err) }, 500);
  }
});
