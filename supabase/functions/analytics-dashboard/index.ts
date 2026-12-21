import { corsHeaders, jsonResponse, requireAdminPermission } from '../_shared/admin_guard.ts';

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders });

  const guard = await requireAdminPermission(req, 'reports.view');
  if (guard instanceof Response) return guard;

  const { client } = guard;
  try {
    const [usersRes, roomsRes, withdrawalsRes] = await Promise.all([
      client.from('profiles').select('id', { count: 'exact', head: true }),
      client.from('voice_rooms').select('id', { count: 'exact', head: true }),
      client
        .from('host_withdrawal_requests')
        .select('id', { count: 'exact', head: true })
        .eq('status', 'pending'),
    ]);

    return jsonResponse({
      totalUsers: usersRes.count ?? 0,
      totalRooms: roomsRes.count ?? 0,
      pendingWithdrawals: withdrawalsRes.count ?? 0,
      generatedAt: new Date().toISOString(),
    });
  } catch (err) {
    return jsonResponse({ error: String(err) }, 500);
  }
});
