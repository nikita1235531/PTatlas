import { DurableObject } from "cloudflare:workers";
import { route, action } from "./profiles.mjs";

export default { fetch: route };
export class Profile extends DurableObject {
  async fetch(request) {
    const message = await request.json();
    return this.ctx.blockConcurrencyWhile(() => action(this.ctx.storage, message, Date.now()));
  }
  async alarm() {
    const row = await this.ctx.storage.get("profile");
    if (row && row.expires <= Date.now()) await this.ctx.storage.delete("profile");
  }
}
