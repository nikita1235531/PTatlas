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
sql.close();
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
