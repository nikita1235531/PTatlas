import assert from "node:assert/strict";
import worker from "./worker.mjs";
const id = "a".repeat(12), digest = "f".repeat(64);
async function check(expires, input = digest) {
  const request = new Request("https://example.org/verify",{method:"POST",body:JSON.stringify({id,digest:input})});
  const response = await worker.fetch(request,{REGISTRY:JSON.stringify({[id]:{digest,expires}})});
  return (await response.json()).status;
}
assert.equal(await check(0),"ok");
assert.equal(await check(1),"expired");
assert.equal(await check(0,"c".repeat(64)),"invalid");
assert.equal(await check(Math.ceil(Date.now()/1000)+3600),"ok");

import { DatabaseSync } from "node:sqlite";
import { readFileSync } from "node:fs";
const sql = new DatabaseSync(":memory:");
sql.exec(readFileSync(new URL("./schema.sql",import.meta.url),"utf8"));
const DB = {
  prepare: query => ({bind: (...params) => () => ({results: sql.prepare(query).all(...params)})}),
  batch: statements => statements.map(run => run())
};
async function verify(device, extra = {}) {
  const request = new Request("https://example.org/verify",{method:"POST",
    body:JSON.stringify({id,digest,device})});
  const response = await worker.fetch(request,{DB,REGISTRY:JSON.stringify({[id]:{digest,expires:0,...extra}})});
  return (await response.json()).status;
}
const a = "a".repeat(64), b = "b".repeat(64);
assert.equal(await verify(undefined),"unavailable");
assert.equal(await verify(b,{expires:1}),"expired");
assert.equal(await verify(a),"ok");
assert.equal(await verify(a),"ok");
assert.equal(await verify(b),"device");
assert.equal(await verify(b,{generation:"1"}),"ok");
assert.equal(await verify(a,{generation:"1"}),"device");
assert.equal(await verify(a,{device:b}),"device");
const account = "c".repeat(64);
async function bound(owner) {
  const request = new Request("https://example.org/verify",{method:"POST",
    body:JSON.stringify({id,digest,device:a,account:owner})});
  const response=await worker.fetch(request,{REGISTRY:JSON.stringify({
    [id]:{accountDigest:digest,expires:0,account,device:a}
  })});
  return (await response.json()).status;
}
assert.equal(await bound(account),"ok");
assert.equal(await bound(b),"account");
assert.equal(await bound(undefined),"account");

const env={DB,ADMIN_TOKEN:"a".repeat(48)};
const post=async (path,body,token="")=>(await worker.fetch(new Request("https://example.org/v2/"+path,{method:"POST",headers:{authorization:"Bearer "+token},body:JSON.stringify(body)}),env)).json();
assert.equal((await post("admin/issue",{days:1,locked:true})).status,"denied");
const fresh=await post("admin/issue",{days:1,locked:true},env.ADMIN_TOKEN);
assert.equal(sql.prepare("SELECT activated FROM licenses WHERE id=?").get(fresh.id).activated,null);
const {createHash}=await import("node:crypto");
const auth={id:fresh.id,device:"4".repeat(64),proof:createHash("sha256").update("Universe/private/v2/"+fresh.key).digest("hex")};
assert.equal((await post("verify",{...auth,proof:digest})).status,"invalid");
const first=await post("verify",auth);
assert.ok(Math.abs(first.expires-Date.now()/1000-86400)<2);
assert.equal((await post("verify",{...auth,device:digest})).status,"device");
const profile={palette:"UNI1-010101-111111-222222-333333",theme:"Custom",scale:120,hud:96,opacity:13,motion:true};
assert.equal((await post("upload",{...auth,profile})).status,"ok");
assert.deepEqual((await post("download",auth)).profile,profile);
assert.equal((await post("account",auth)).logins,1);
assert.equal((await post("admin/reset",{id:auth.id},env.ADMIN_TOKEN)).history.length,2);
assert.equal((await post("verify",{...auth,device:digest})).expires,first.expires);
sql.prepare("UPDATE licenses SET activated=1 WHERE id=?").run(auth.id);
assert.equal((await post("download",{...auth,device:digest})).status,"expired");
await post("admin/revoke",{id:auth.id},env.ADMIN_TOKEN);
assert.equal((await post("verify",auth)).status,"invalid");
console.log("Studio activation, expiry, HWID, profile, history and revocation passed");
sql.close();
