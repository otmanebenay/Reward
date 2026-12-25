import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const json = (body: Record<string, unknown>, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...corsHeaders, "Content-Type": "application/json" } });
const allowedEvents = new Set(["login", "logout", "app_open", "app_foreground", "token_refresh"]);
function clientIp(req: Request): string | null {
  const forwarded = req.headers.get("x-forwarded-for")?.split(",").map((value) => value.trim()).filter(Boolean) ?? [];
  const candidates = [req.headers.get("cf-connecting-ip"), req.headers.get("x-real-ip"), forwarded.at(-1) ?? null];
  return candidates.find((value) => !!value && value.length <= 64 && /^[0-9a-fA-F:.]+$/.test(value) && (value.includes(".") || value.includes(":"))) ?? null;
}
async function hmac(value: string, secret: string): Promise<string> {
  const key = await crypto.subtle.importKey("raw", new TextEncoder().encode(secret), { name: "HMAC", hash: "SHA-256" }, false, ["sign"]);
  const signature = await crypto.subtle.sign("HMAC", key, new TextEncoder().encode(value));
  return Array.from(new Uint8Array(signature)).map((byte) => byte.toString(16).padStart(2, "0")).join("");
}
Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);
  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    if (!supabaseUrl || !anonKey || !serviceRoleKey) return json({ error: "server_configuration_missing" }, 500);
    const authorization = req.headers.get("Authorization") ?? "";
    const token = authorization.replace(/^Bearer\s+/i, "");
    if (!token || token === authorization) return json({ error: "unauthorized" }, 401);
    const userClient = createClient(supabaseUrl, anonKey, {
      auth: { persistSession: false, autoRefreshToken: false },
      global: { headers: { Authorization: "Bearer " + token } },
    });
    const { data: userResult, error: userError } = await userClient.auth.getUser(token);
    if (userError || !userResult.user) return json({ error: "unauthorized" }, 401);
    const body = await req.json();
    const eventType = String(body?.event_type ?? "");
    const installId = String(body?.device_install_id ?? "");
    if (!allowedEvents.has(eventType)) return json({ error: "invalid_event_type" }, 400);
    if (!/^[a-fA-F0-9]{32,64}$/.test(installId)) return json({ error: "invalid_device_install_id" }, 400);
    const ip = clientIp(req);
    const deviceHash = await hmac(installId.toLowerCase(), serviceRoleKey);
    const ipHash = ip ? await hmac(ip, serviceRoleKey) : null;
    const serviceClient = createClient(supabaseUrl, serviceRoleKey, {
      auth: { persistSession: false, autoRefreshToken: false },
    });
    const { error: writeError } = await serviceClient.rpc("record_security_event", {
      p_user_id: userResult.user.id,
      p_event_type: eventType,
      p_ip_address: ip,
      p_ip_hash: ipHash,
      p_device_hash: deviceHash,
      p_platform: String(body?.platform ?? "").slice(0, 30) || null,
      p_os_version: String(body?.os_version ?? "").slice(0, 120) || null,
      p_app_version: String(body?.app_version ?? "").slice(0, 40) || null,
      p_locale: String(body?.locale ?? "").slice(0, 20) || null,
      p_user_agent: req.headers.get("user-agent")?.slice(0, 300) ?? null,
    });
    if (writeError) {
      console.error("security_event_write_failed", writeError.code);
      return json({ error: "event_record_failed" }, 500);
    }
    return json({ ok: true });
  } catch (_error) {
    return json({ error: "invalid_request" }, 400);
  }
});
