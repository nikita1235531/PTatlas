import test from "node:test";
import assert from "node:assert/strict";
import { activity } from "./activity.mjs";
test("Presence exports only current, opted-in metrics", () => {
  const sample = { time: 100, enabled: true, bag: 6, rate: "2.5B", name: "private" };
  assert.deepEqual(activity(sample, 110), { details: "2.5B honey / h", state: "Backpack 6%", instance: false });
  for (const extra of [{enabled:false},{time:0},{bag:200},{rate:"invalid"}]) {
    assert.equal(activity({...sample,...extra},110), null);
  }
});
