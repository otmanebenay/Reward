import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

function serviceKey(): string {
  const raw = Deno.env.get("SUPABASE_SECRET_KEYS");
  if (raw) {
    try {
      const parsed = JSON.parse(raw);
      if (typeof parsed.default === "string" && parsed.default) return parsed.default;
    } catch { /* fall back to the legacy environment variable */ }
  }
  return Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
}

const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
const serviceRoleKey = serviceKey();

Deno.serve(async (req: Request) => {
  if (req.method !== "POST") {
    return new Response(JSON.stringify({ error: "method_not_allowed" }), {
      status: 405,
      headers: { "Content-Type": "application/json" },
    });
  }

  if (!supabaseUrl || !serviceRoleKey) {
    return new Response(JSON.stringify({ error: "server_configuration_missing" }), {
      status: 503,
      headers: { "Content-Type": "application/json" },
    });
  }

  const cleanupToken = req.headers.get("x-cleanup-token") ?? "";
  if (!cleanupToken) {
    return new Response(JSON.stringify({ error: "unauthorized" }), {
      status: 401,
      headers: { "Content-Type": "application/json" },
    });
  }

  const admin = createClient(supabaseUrl, serviceRoleKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  const { data: authorized, error: authError } = await admin.rpc(
    "verify_identity_cleanup_token",
    { p_token: cleanupToken },
  );
  if (authError || authorized !== true) {
    return new Response(JSON.stringify({ error: "unauthorized" }), {
      status: 401,
      headers: { "Content-Type": "application/json" },
    });
  }

  const now = new Date().toISOString();
  const { data: expired, error: selectError } = await admin
    .from("id_verification_requests")
    .select("id,front_image_path,back_image_path")
    .in("status", ["approved", "rejected"])
    .lte("delete_after", now)
    .is("images_deleted_at", null)
    .limit(500);

  if (selectError) {
    return new Response(JSON.stringify({ error: "expired_requests_lookup_failed" }), {
      status: 500,
      headers: { "Content-Type": "application/json" },
    });
  }

  let deleted = 0;
  let failed = 0;
  for (const request of expired ?? []) {
    const paths = [request.front_image_path, request.back_image_path]
      .filter((path): path is string => typeof path === "string" && path.length > 0);

    const { error: storageError } = paths.length === 0
      ? { error: null }
      : await admin.storage.from("identity-documents").remove(paths);

    if (storageError) {
      failed += 1;
      continue;
    }

    const { error: updateError } = await admin
      .from("id_verification_requests")
      .update({ images_deleted_at: now })
      .eq("id", request.id)
      .is("images_deleted_at", null);

    if (updateError) {
      failed += 1;
    } else {
      deleted += 1;
    }
  }

  return new Response(JSON.stringify({
    success: true,
    scanned: expired?.length ?? 0,
    deleted,
    failed,
  }), {
    status: failed > 0 ? 207 : 200,
    headers: { "Content-Type": "application/json" },
  });
});
