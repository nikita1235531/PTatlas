import {adminPage} from "./admin.mjs";
import {studio} from "./studio.mjs";
// Optional Cloudflare Worker. Bind the private registry as a JSON secret REGISTRY.
// Only key IDs and hashes cross the network. Expiration uses the server clock.
export default {
  async fetch(request, env) {
    if (new URL(request.url).pathname === "/admin" && request.method==="GET") return new Response(adminPage,{headers:{"Content-Type":"text/html; charset=utf-8","Cache-Control":"no-store","X-Frame-Options":"DENY","Referrer-Policy":"no-referrer","Content-Security-Policy":"default-src \x27none\x27; script-src \x27unsafe-inline\x27; style-src \x27unsafe-inline\x27; connect-src \x27self\x27; frame-ancestors \x27none\x27"}});
    if (new URL(request.url).pathname.startsWith("/v2/")) return studio(request,env);
    const reply = (status, expires = 0, code = 200) =>
      Response.json({status, expires}, {status: code, headers: {"Cache-Control":"no-store"}});
    if (new URL(request.url).pathname !== "/verify" || request.method !== "POST")
      return reply("invalid", 0, 404);
    const raw = await request.text();
    if (raw.length > 320) return reply("invalid", 0, 413);
    let data;
    try { data = JSON.parse(raw); } catch { return reply("invalid", 0, 400); }
    if (!/^[0-9a-f]{12}$/.test(data?.id) || typeof data?.id !== "string" ||
        typeof data.digest !== "string" || !/^[0-9a-f]{64}$/.test(data.digest))
      return reply("invalid");
    const entry = JSON.parse(env.REGISTRY || "{}")[data.id];
    if (!entry || !Number.isSafeInteger(entry.expires) || (entry.account !== undefined ? entry.accountDigest : entry.digest) !== data.digest)
      return reply("invalid");
    if (entry.expires !== 0 && entry.expires <= Date.now()/1000) return reply("expired");
    if (entry.account !== undefined) {
      if (entry.digest !== undefined || typeof entry.account !== "string" || !/^[0-9a-f]{64}$/.test(entry.account))
        return reply("invalid");
      if (entry.account !== data.account) return reply("account");
    } else if (entry.accountDigest !== undefined) return reply("invalid");
    if (entry.device !== undefined || env.DB || env.AUTO_BIND === "1") {
      if (typeof data.device !== "string" || !/^[0-9a-f]{64}$/.test(data.device))
        return reply("unavailable");
      if (entry.device !== undefined) {
        if (entry.device !== data.device) return reply("device");
      } else {
        if (!env.DB) return reply("network", 0, 503);
        const slot = data.id + ":" + (entry.generation ?? "0");
        // The unique primary key makes concurrent first activations mutually exclusive.
        const [, read] = await env.DB.batch([
          env.DB.prepare("INSERT OR IGNORE INTO bindings(key_id,device) VALUES (?,?)").bind(slot,data.device),
          env.DB.prepare("SELECT device FROM bindings WHERE key_id=?").bind(slot)
        ]);
        if (read.results[0]?.device !== data.device) return reply("device");
      }
    }
    return reply("ok",entry.expires);
  }
};
