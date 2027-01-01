// The random profile code is a bearer capability. Only its digest addresses storage.
const reply = (data,status=200) => Response.json(data,{status,headers:{"Cache-Control":"no-store"}});
const bad = status => reply({ok:false},status);
const record = v => v && typeof v === "object" && !Array.isArray(v);
const valid = data => record(data) && Object.entries(data).every(([k,v]) =>
  /^[a-zA-Z0-9_]{1,90}$/.test(k) && !/discord|webhook|password|secret|license|address|url/i.test(k) &&
  (typeof v === "boolean" || Number.isFinite(v) ||
   typeof v === "string" && v.length <= 8192 && !v.includes("://") ||
   record(v) && Object.entries(v).every(([name,on]) => name.length<=128 && !name.includes("://") && typeof on==="boolean")));

export async function route(req,env) {
  if (new URL(req.url).pathname!=="/profile" || req.method!=="POST") return bad(404);
  if (!(await env.LIMIT.limit({key:req.headers.get("cf-connecting-ip") || "unknown"})).success) return bad(429);
  if (!req.headers.get("content-type")?.startsWith("application/json")) return bad(415);
  if (+req.headers.get("content-length")>65536 || !req.body) return bad(413);
  const bytes=new Uint8Array(65536);
  let size=0;
  for await (const chunk of req.body) {
    if (size+chunk.length>bytes.length) return bad(413);
    bytes.set(chunk,size);
    size+=chunk.length;
  }
  let m;
  try {m=JSON.parse(new TextDecoder().decode(bytes.subarray(0,size)));} catch {return bad(400);}
  if (!record(m) || !["create","read","write","delete"].includes(m.op)) return bad(400);
  const create=m.op==="create";
  if ((create || m.op==="write") && !valid(m.data)) return bad(400);
  let code;
  if (create) code=crypto.randomUUID().replaceAll("-","");
  else {
    const match=/^Bearer ([a-f0-9]{32})$/.exec(req.headers.get("authorization") || "");
    if (!match) return bad(401);
    code=match[1];
  }
  const digest=await crypto.subtle.digest("SHA-256",new TextEncoder().encode(code));
  const id=env.PROFILES.idFromName(Array.from(new Uint8Array(digest),n=>n.toString(16).padStart(2,"0")).join(""));
  const result=await env.PROFILES.get(id).fetch("https://internal/profile",{method:"POST",
    body:JSON.stringify({op:m.op,data:m.data,revision:m.revision})});
  if (create && result.ok) return reply({...await result.json(),code});
  return result;
}

export async function action(store,m,now) {
  const row=await store.get("profile");
  if (m.op==="create") {
    if (row) return bad(409);
  } else {
    if (!row || row.expires<=now) return bad(404);
    if (m.op==="read") return reply(row);
    if (m.revision!==row.revision) return bad(409);
    if (m.op==="delete") {
      await store.delete("profile");
      await store.deleteAlarm();
      return reply({deleted:true});
    }
  }
  const revision=(row?.revision || 0)+1;
  const expires=now+30*86400000;
  await store.setAlarm(expires);
  await store.put("profile",{data:m.data,revision,expires});
  return reply({revision,expires});
}
