// =============================================================================
// Supabase Edge Function: generate-agora-token
// =============================================================================
// Generates short-lived Agora RTC tokens securely on the backend.
//
// SECURITY:
// - Requires a valid Supabase user JWT in the `Authorization` header.
// - Reads AGORA_APP_ID and AGORA_APP_CERTIFICATE from Supabase Edge Function
//   secrets ONLY. Never put AGORA_APP_CERTIFICATE in Flutter client code.
//
// Deploy commands:
//   supabase secrets set AGORA_APP_ID=your_app_id AGORA_APP_CERTIFICATE=your_cert
//   supabase functions deploy generate-agora-token
// =============================================================================

import { createClient } from "jsr:@supabase/supabase-js@2";
import { RtcRole, RtcTokenBuilder } from "npm:agora-token@2.0.5";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

interface TokenRequest {
  channelName?: string;
  uid?: number;
  role?: "publisher" | "subscriber";
}

Deno.serve(async (req: Request) => {
  // Handle CORS preflight for Flutter Web
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed" }, 405);
  }

  try {
    // 1. Verify caller is an authenticated Supabase user
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return jsonResponse({ error: "Missing Authorization header" }, 401);
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY");
    if (!supabaseUrl || !supabaseAnonKey) {
      return jsonResponse(
        { error: "Supabase environment is not configured" },
        500,
      );
    }

    const supabase = createClient(supabaseUrl, supabaseAnonKey, {
      global: { headers: { Authorization: authHeader } },
    });

    const {
      data: { user },
      error: authError,
    } = await supabase.auth.getUser();

    if (authError || !user) {
      return jsonResponse({ error: "Unauthorized user session" }, 401);
    }

    // 2. Read Agora credentials strictly from backend secrets
    const appId = Deno.env.get("AGORA_APP_ID");
    const appCertificate = Deno.env.get("AGORA_APP_CERTIFICATE");
    if (!appId || !appCertificate) {
      return jsonResponse(
        { error: "Agora backend secrets are not configured" },
        500,
      );
    }

    // 3. Parse and validate request body
    const body = (await req.json()) as TokenRequest;
    const channelName = body.channelName?.trim() ?? "";
    const uid = Number.isInteger(body.uid) && (body.uid ?? 0) >= 0
      ? (body.uid as number)
      : 0;
    const roleName = body.role === "publisher" ? "publisher" : "subscriber";

    if (!channelName || !/^[a-zA-Z0-9_-]{3,64}$/.test(channelName)) {
      return jsonResponse(
        {
          error:
            "Invalid channelName. Use 3–64 alphanumeric, underscore, or hyphen characters.",
        },
        400,
      );
    }

    // 4. Mint short-lived Agora RTC token (1 hour expiry)
    const tokenExpirationSeconds = 3600;
    const privilegeExpirationSeconds = 3600;
    const rtcRole =
      roleName === "publisher" ? RtcRole.PUBLISHER : RtcRole.SUBSCRIBER;

    const token = RtcTokenBuilder.buildTokenWithUid(
      appId,
      appCertificate,
      channelName,
      uid,
      rtcRole,
      tokenExpirationSeconds,
      privilegeExpirationSeconds,
    );

    const expiresAt = new Date(
      Date.now() + tokenExpirationSeconds * 1000,
    ).toISOString();

    return jsonResponse({
      token,
      appId,
      channelName,
      uid,
      role: roleName,
      expiresAt,
    });
  } catch (err) {
    console.error("generate-agora-token error:", err);
    return jsonResponse({ error: "Failed to generate Agora token" }, 500);
  }
});

function jsonResponse(payload: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json",
    },
  });
}
