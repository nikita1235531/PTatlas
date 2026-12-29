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
