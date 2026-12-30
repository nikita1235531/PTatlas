import assert from "node:assert/strict";
import { once } from "node:events";
import { setTimeout as wait } from "node:timers/promises";

const clients = [];
async function join(room, id) {
  const ws = new WebSocket("ws://127.0.0.1:8788/v1/" + room.repeat(64) + "/" + id.repeat(64));
  clients.push(ws);
  ws.messages = [];
  ws.onmessage = e => ws.messages.push(e.data);
  await once(ws, "open");
  return ws;
}
async function expect(ws, message) {
  for (let i=0; i<100 && !ws.messages.length; ++i) await wait(20);
  assert.equal(ws.messages.shift(), message);
}
try {
  const a = await join("a","1"), b = await join("a","2"), c = await join("b","3");
  a.send("p");
  await expect(a,"p");
  a.send("1");
  await expect(b,"1".repeat(65));
  const d = await join("a","4");
  await expect(d,"1".repeat(65));
  b.send("1");
  await expect(a,"2".repeat(64)+"1");
  a.send("0");
  await expect(b,"1".repeat(64)+"0");
  b.close();
  await expect(a,"2".repeat(64)+"0");
  const closed = once(d,"close");
  d.send("invalid");
  assert.equal((await closed)[0].code,1008);
  assert.deepEqual(c.messages,[]);
  assert.deepEqual(a.messages,[]);
  console.log("OK: simultaneous flights, late join, landing, disconnect, invalid input, isolated rooms");
} finally {
  for (const ws of clients) ws.close();
}
