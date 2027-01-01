// Private keys are never added to keys.json. Store only a verifier of the bearer proof.
const hex = b => Array.from(new Uint8Array(b), v => v.toString(16).padStart(2,"0")).join("");
const random = n => hex(crypto.getRandomValues(new Uint8Array(n)));
const hash = async s => hex(await crypto.subtle.digest("SHA-256",new TextEncoder().encode(s)));
const response = (status, data={}, code=200) => Response.json({status,...data},{status:code,headers:{"Cache-Control":"no-store"}});
const validId = id => typeof id==="string" && /^c10d[0-9a-f]{8}$/.test(id);
const validHash = value => typeof value==="string" && /^[0-9a-f]{64}$/.test(value);
export async function studio(req,env) {
 const path=new URL(req.url).pathname;
 if (!env.DB || req.method!=="POST") return response("unavailable",{},503);
 const admin=path.startsWith("/v2/admin/");
 if(admin && (!env.ADMIN_TOKEN || env.ADMIN_TOKEN.length<32 || req.headers.get("authorization")!=="Bearer "+env.ADMIN_TOKEN)) return response("denied",{},403);
 const raw=await req.text();
 if(raw.length>2048) return response("invalid",{},413);
 let body;
 try { body=JSON.parse(raw); } catch { return response("invalid",{},400); }
 if(!body || typeof body!=="object") return response("invalid",{},400);
 const now=Math.floor(Date.now()/1000);
 const query=(s,...args)=>env.DB.prepare(s).bind(...args);
 const run=async (...statements)=>(await env.DB.batch(statements)).map(x=>x.results);
 if(admin && path==="/v2/admin/issue") {
  const {days,locked}=body;
  if(!Number.isInteger(days)||days<0||days>36500||typeof locked!=="boolean") return response("invalid",{},400);
  const id="c10d"+random(4);
  const key="UNI-"+id+"-"+random(16);
  const verifier=await hash(await hash("Universe/private/v2/"+key));
  await run(query("INSERT INTO licenses(id,verifier,days,locked) VALUES(?,?,?,?)",id,verifier,days,Number(locked)));
  return response("ok",{id,key});
 }
 const {id,proof,device}=body;
 if(!validId(id)) return response("invalid");
 if(admin) {
  const action=path.slice("/v2/admin/".length);
  if(!["revoke","reset","history"].includes(action)) return response("invalid",{},404);
  const [found]=await run(query("SELECT id FROM licenses WHERE id=?",id));
  if(!found.length) return response("missing");
  if(action!=="history") await run(query(action==="reset"?"UPDATE licenses SET device=NULL WHERE id=?":"UPDATE licenses SET revoked=1 WHERE id=?",id),query("INSERT INTO activity VALUES(?,?,?,NULL)",id,now,action));
  const [history]=await run(query("SELECT at,event,device FROM activity WHERE id=? ORDER BY at DESC,rowid DESC LIMIT 20",id));
  return response("ok",{history});
 }
 if(!validHash(proof)) return response("invalid");
 const verifier=await hash(proof);
 const read=query("SELECT * FROM licenses WHERE id=? AND verifier=?",id,verifier);
 const [rows]=await run(read);
 let row=rows[0];
 if(!row || row.revoked) return response("invalid");
 if(row.locked && !validHash(device)) return response("unavailable");
 if(row.locked && row.device && row.device!==device) return response("device");
 if(path==="/v2/verify") {
  const [,after]=await run(query(`UPDATE licenses SET activated=COALESCE(activated,?),
   device=CASE WHEN locked=1 THEN COALESCE(device,?) ELSE NULL END,logins=logins+1
   WHERE id=? AND revoked=0 AND (activated IS NULL OR days=0 OR activated+days*86400>?)
   AND (locked=0 OR device IS NULL OR device=?)`,now,device??null,id,now,device??null),read);
  row=after[0];
 }
 if(!row || row.revoked || row.activated==null) return response("invalid");
 if(row.locked && row.device!==device) return response("device");
 const expires=row.days ? row.activated+row.days*86400 : 0;
 if(expires && expires<=now) return response("expired");
 if(path==="/v2/verify") {
  await run(query("INSERT INTO activity VALUES(?,?,?,?)",id,now,"login",row.device?.slice(0,8)??null),
   query("DELETE FROM activity WHERE id=? AND rowid NOT IN (SELECT rowid FROM activity WHERE id=? ORDER BY rowid DESC LIMIT 50)",id,id));
  return response("ok",{expires});
 }
 if(path==="/v2/account") return response("ok",{device:row.device?.slice(0,8),logins:row.logins});
 if(path==="/v2/download") return response("ok",{profile:JSON.parse(row.profile)});
 if(path==="/v2/upload") {
  const p=body.profile;
  if(!p||typeof p.palette!=="string"||!/^UNI1(-[a-fA-F0-9]{6}){4}$/.test(p.palette)||typeof p.theme!=="string"||p.theme.length>32||
    ![p.scale,p.hud,p.opacity].every(Number.isFinite)||typeof p.motion!=="boolean") return response("invalid",{},400);
  const {palette,theme,scale,hud,opacity,motion}=p;
  await run(query("UPDATE licenses SET profile=? WHERE id=? AND revoked=0",JSON.stringify({palette,theme,scale,hud,opacity,motion}),id));
  return response("ok");
 }
 return response("invalid",{},404);
}
