// Optional Cloudflare Worker. Bind the private registry as a JSON secret REGISTRY.
// Only key IDs and hashes cross the network. Expiration uses the server clock.
export default {
  async fetch(request, env) {
    const reply = (status, expires = 0, code = 200) =>
      Response.json({status, expires}, {status: code, headers: {"Cache-Control":"no-store"}});
    if (new URL(request.url).pathname !== "/verify" || request.method !== "POST")
      return reply("invalid", 0, 404);
    const raw = await request.text();
    if (raw.length > 200) return reply("invalid", 0, 413);
    let data;
    try { data = JSON.parse(raw); } catch { return reply("invalid", 0, 400); }
    if (!/^[0-9a-f]{12}$/.test(data?.id) || typeof data?.id !== "string" ||
        typeof data.digest !== "string" || !/^[0-9a-f]{64}$/.test(data.digest))
      return reply("invalid");
    const entry = JSON.parse(env.REGISTRY)[data.id];
    if (!entry || !Number.isSafeInteger(entry.expires) || entry.digest !== data.digest)
      return reply("invalid");
    if (entry.expires !== 0 && entry.expires <= Date.now()/1000) return reply("expired");
    return reply("ok",entry.expires);
  }
};
