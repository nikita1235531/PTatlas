import assert from "node:assert/strict";
import { once } from "node:events";
import { randomBytes } from "node:crypto";
const id=()=>randomBytes(16).toString("hex");
const endpoint=process.argv[2]||"ws://127.0.0.1:8788";
const room="/live/"+id(), party="/party/"+id()+id();
const clients=[];
const next=(s,event="message")=>once(s,event,{signal:AbortSignal.timeout(12000)}).then(([e])=>event==="message"?JSON.parse(e.data):e.code);
const send=(s,m)=>s.send(JSON.stringify(m));
async function join(path,m,event="message"){
  const s=new WebSocket(endpoint+path);
  clients.push(s);
  await next(s,"open");
  const answer=next(s,event);send(s,m);
  return [s,await answer];
}
try {
  const [game,pair]=await join(room,{type:"host"});
  assert.equal(pair.type,"paired");
  assert.equal((await join(room,{type:"phone",key:id()},"close"))[1],1008);
  const [phone,ok]=await join(room,{type:"phone",key:pair.key});
  assert.equal(ok.type,"connected");
  const state={type:"state",running:true,bag:34};
  let got=next(phone);send(game,state);assert.deepEqual(await got,state);
  for(const cmd of [{type:"farm",running:false},{type:"field",field:"Rose Field"}]){
    got=next(game);send(phone,cmd);assert.deepEqual(await got,cmd);
  }
  const key=id(),[a]=await join(party,{type:"join",key}),[b]=await join(party,{type:"join",key});
  got=next(a);send(a,{type:"status",name:"A"});await got;
  got=next(b);send(b,{type:"status",name:"B"});assert.equal((await got).members.length,2);
  assert.equal((await join(party,{type:"join",key:id()},"close"))[1],1008);
  got=next(a,"close");send(a,{type:"farm",running:true});assert.equal(await got,1008);
  got=next(phone,"close");game.close();await got;
  console.log("Live state, controls, revocation, party and isolation passed");
} finally {for(const s of clients)s.close()}
