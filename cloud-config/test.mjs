import assert from "node:assert/strict";
import {action,route} from "./profiles.mjs";
const stores = new Map();
let now=Date.now();
const env={LIMIT:{limit:()=>({success:true})},PROFILES:{
  idFromName:x=>x,
  get(id){
    if (!stores.has(id)) stores.set(id,new Map());
    const store=stores.get(id);
    store.put=store.set; store.setAlarm=t=>store.alarm=t; store.deleteAlarm=()=>delete store.alarm;
    return {fetch:(_,options)=>action(store,JSON.parse(options.body),now)};
  }
}};
const url=process.argv[2] || "https://local";
const send=(op,code,data,revision)=>{
  const req=new Request(url+"/profile",{method:"POST",headers:{"Content-Type":"application/json",
    ...(code?{Authorization:"Bearer "+code}:{})},body:JSON.stringify({op,data,revision})});
  return process.argv[2]?fetch(req):route(req,env);
};
const data={theme:"Iris",speed:24,test:false,items:{Blue:true}};
const response=await send("create",null,data);
assert.equal(response.status,200);
const {code,revision}=await response.json();
assert.equal(revision,1);
assert.match(code,/^[a-f0-9]{32}$/);
assert.deepEqual((await (await send("read",code)).json()).data,data);
assert.equal((await send("write",code,{theme:"Lagoon"},1)).status,200);
assert.equal((await send("write",code,{},1)).status,409);
assert.equal((await send("read",code).then(r=>r.json())).data.theme,"Lagoon");
assert.equal((await send("delete",code,null,2)).status,200);
assert.equal((await send("read",code)).status,404);
if (!process.argv[2]) {
  assert.equal((await send("read")).status,401);
  assert.equal((await send("create",null,{storm_url:"example"})).status,400);
  assert.equal((await send("create",null,{x:"A".repeat(65536)})).status,413);
  const profile=await (await send("create",null,data)).json();
  now+=31*86400000;
  assert.equal((await send("read",profile.code)).status,404);
}
console.log("Profiles: create, read, update, conflict protection and delete passed");
