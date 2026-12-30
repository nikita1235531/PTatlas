import { DurableObject } from "cloudflare:workers";

const valid = s => typeof s === "string" && /^[a-f0-9]{32}$/.test(s);
const send = (ws, data) => {
  if (ws.readyState === 1) try { ws.send(JSON.stringify(data)); } catch {}
};
const close = ws => { try { ws.close(1008, "Session closed"); } catch {} };
const short = s => typeof s === "string" ? s.slice(0, 40) : "";

export class LiveRoom extends DurableObject {
  // Only service-internal calls can reach the registry and disconnect routes.
  async admin(req) {
    const data=await req.json().catch(()=>null);
    if (data?.action==="list") {
      const rows=await this.ctx.storage.list({prefix:"room:",limit:250});
      return Response.json(Array.from(rows.values()).filter(r=>Date.now()-r.seen<60000),
        {headers:{"Cache-Control":"no-store"}});
    }
    if (data?.action==="close" && /^[a-f0-9]{64}$/.test(data.id)) {
      const key="room:"+data.id;
      if (!await this.ctx.storage.get(key)) return new Response("Unknown",{status:404});
      const room=this.env.LIVE.get(this.env.LIVE.idFromString(data.id));
      await room.fetch("https://internal/disconnect",{method:"POST"});
      await this.ctx.storage.delete(key);
      return Response.json({ok:true});
    }
    return new Response("Invalid request",{status:400});
  }
  report(a) {
    if (!this.env.ADMIN_TOKEN || (a.reported && Date.now()-a.reported<20000)) return;
    a.reported=Date.now();
    const registry=this.env.LIVE.get(this.env.LIVE.idFromName("admin"));
    this.ctx.waitUntil(registry.fetch("https://internal/report",{method:"POST",
      body:JSON.stringify({id:this.ctx.id.toString(),kind:a.party?"party":"live",
        count:this.peers(a.party?"member":"phone").length})}));
  }
  async fetch(req) {
    const path=new URL(req.url).pathname;
    if(path==="/api/admin") return this.admin(req);
    if(path==="/disconnect") {
      for(const ws of this.ctx.getWebSockets()) close(ws);
      return new Response("OK");
    }
    if(path==="/report") {
      const row=await req.json();
      await this.ctx.storage.put("room:"+row.id,{...row,seen:Date.now()});
      if(!await this.ctx.storage.getAlarm()) await this.ctx.storage.setAlarm(Date.now()+60000);
      return new Response("OK");
    }
    const party = new URL(req.url).pathname.startsWith("/party/");
    if (this.ctx.getWebSockets().length >= 12) return new Response("Full", {status:429});
    const [client, ws] = Object.values(new WebSocketPair());
    this.ctx.acceptWebSocket(ws);
    ws.serializeAttachment({party, role:"new", last:Date.now(), count:0, since:0});
    this.schedule();
    return new Response(null,{status:101, webSocket:client});
  }
  async schedule() {
    if (!await this.ctx.storage.getAlarm()) await this.ctx.storage.setAlarm(Date.now()+15000);
  }
  async alarm() {
    if(this.ctx.id.toString()===this.env.LIVE.idFromName("admin").toString()){
      const rows=await this.ctx.storage.list({prefix:"room:"});
      for(const [key,row] of rows) if(Date.now()-row.seen>60000) await this.ctx.storage.delete(key);
      if(rows.size) await this.ctx.storage.setAlarm(Date.now()+60000);
      return;
    }
    for (const ws of this.ctx.getWebSockets()) {
      if (Date.now()-ws.deserializeAttachment().last > 30000) this.drop(ws);
    }
    if (this.ctx.getWebSockets().length) await this.ctx.storage.setAlarm(Date.now()+15000);
  }
  peers(role, except) {
    return this.ctx.getWebSockets().filter(w=>w!==except && w.readyState===1 && w.deserializeAttachment().role===role);
  }
  webSocketMessage(ws, raw) {
    const a=ws.deserializeAttachment(), now=Date.now();
    if (now-a.since>=1000) { a.since=now; a.count=0; }
    if (++a.count>8 || typeof raw!=="string" || raw.length>12000) return this.drop(ws);
    let m;
    try { m=JSON.parse(raw); } catch { return this.drop(ws); }
    if (!m || typeof m!=="object") return this.drop(ws);
    a.last=now;
    ws.serializeAttachment(a);
    if (a.role==="new") {
      if (a.party) {
        const members=this.peers("member");
        if (m.type!=="join" || !valid(m.key) || members.length>=6 ||
            members.some(w=>w.deserializeAttachment().key!==m.key)) return close(ws);
        a.role="member"; a.key=m.key; a.id=crypto.randomUUID().slice(0,8);
        ws.serializeAttachment(a);
        return send(ws,{type:"joined",id:a.id});
      }
      const host=this.peers("host")[0];
      if (m.type==="host" && !host) {
        a.role="host"; a.key=crypto.randomUUID().replaceAll("-","");
        ws.serializeAttachment(a);
        return send(ws,{type:"paired",key:a.key});
      }
      if (m.type==="phone" && host && valid(m.key) && m.key===host.deserializeAttachment().key) {
        for (const other of this.peers("phone")) close(other);
        a.role="phone"; a.key=m.key;
        ws.serializeAttachment(a);
        return send(ws,{type:"connected"});
      }
      return close(ws);
    }
    if (a.role==="member") {
      if (m.type!=="status") return close(ws);
      this.report(a);
      a.info={id:a.id,name:short(m.name),field:short(m.field),running:m.running===true,bag:Math.min(100,Math.max(0,Number(m.bag)||0))};
      ws.serializeAttachment(a);
      const members=this.peers("member").map(w=>w.deserializeAttachment().info).filter(Boolean);
      return send(ws,{type:"roster",members});
    }
    if (a.role==="host") {
      if (m.type!=="state") return this.drop(ws);
      this.report(a);
      ws.serializeAttachment(a);
      for (const other of this.peers("phone")) if (other.deserializeAttachment().key===a.key) send(other,m);
      return;
    }
    const host=this.peers("host")[0];
    if (!host || a.key!==host.deserializeAttachment().key) return close(ws);
    if (m.type==="ping") return send(ws,{type:"pong"});
    if (m.type==="farm" && typeof m.running==="boolean") return send(host,{type:"farm",running:m.running});
    if (m.type==="field" && short(m.field)) return send(host,{type:"field",field:short(m.field)});
    close(ws);
  }
  drop(ws) {
    const a=ws.deserializeAttachment();
    if (a.role==="host") for (const other of this.peers("phone")) {
      if (other.deserializeAttachment().key===a.key) close(other);
    }
    close(ws);
  }
  webSocketClose(ws) { this.drop(ws); }
  webSocketError(ws) { this.drop(ws); }
}
