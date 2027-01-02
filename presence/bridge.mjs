import RPC from "discord-rpc";
import { readFile } from "node:fs/promises";
import { setTimeout as wait } from "node:timers/promises";
import { activity } from "./activity.mjs";

const [, , clientId, file] = process.argv;
if (!/^\d{16,22}$/.test(clientId) || !file) {
  console.error('node bridge.mjs APPLICATION_ID "path/to/atlas/universe-presence.json"');
  process.exit(1);
}

let closing = false;
process.on("SIGINT", () => { closing = true; });
process.on("SIGTERM", () => { closing = true; });
while (!closing) {
  const client = new RPC.Client({ transport: "ipc" });
  let active = true;
  client.on("disconnected", () => { active = false; });
  try {
    await client.login({ clientId });
    console.log("Discord connected. Waiting for fresh Universe metrics.");
    let previous = null;
    while (active && !closing) {
      let next = null;
      try {
        next = activity(JSON.parse(await readFile(file, "utf8")));
      } catch (error) {
        if (error.code !== "ENOENT") console.warn("Waiting for a complete metrics file.");
      }
      if (JSON.stringify(previous) !== JSON.stringify(next)) {
        if (next) await client.setActivity(next);
        else await client.clearActivity();
        previous = next;
      }
      await wait(3000);
    }
    if (active && previous) await client.clearActivity();
  } catch (error) {
    console.error("Discord unavailable:", error.message);
  } finally {
    await client.destroy().catch(() => {});
  }
  if (!closing) await wait(10000);
}
