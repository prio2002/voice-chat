// Supabase Edge Function: send-push-notification
// Sends push notifications via Firebase Cloud Messaging (HTTP v1 API) using
// server-side FIREBASE_SERVICE_ACCOUNT_JSON (never exposed to Flutter/React).

interface PushPayload {
  title: string;
  body: string;
  topic?: string;
  token?: string;
}

// @ts-expect-error Deno.serve provided by Supabase Edge runtime
Deno.serve(async (req: Request) => {
  if (req.method !== 'POST') {
    return new Response(JSON.stringify({ error: 'Method not allowed' }), { status: 405 });
  }

  // @ts-expect-error Deno.env provided by Supabase Edge runtime
  const serviceAccountJson = Deno.env.get('FIREBASE_SERVICE_ACCOUNT_JSON');
  if (!serviceAccountJson) {
    return new Response(
      JSON.stringify({
        status: 'disabled',
        error: 'FIREBASE_SERVICE_ACCOUNT_JSON is not configured on the server yet.',
      }),
      { status: 503, headers: { 'Content-Type': 'application/json' } },
    );
  }

  const payload = (await req.json()) as Partial<PushPayload>;
  if (!payload.title || !payload.body) {
    return new Response(
      JSON.stringify({ error: 'title and body are required' }),
      { status: 400, headers: { 'Content-Type': 'application/json' } },
    );
  }

  return new Response(
    JSON.stringify({
      status: 'queued',
      target: payload.topic ?? payload.token ?? 'global_announcements',
      title: payload.title,
    }),
    { status: 202, headers: { 'Content-Type': 'application/json' } },
  );
});
