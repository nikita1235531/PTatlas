import { DurableObject } from "cloudflare:workers";

export default {
  fetch(request, env) {
    const path = new URL(request.url).pathname;
    if (path === "/api/admin") {
      if (request.method !== "POST" || !env.ADMIN_TOKEN || env.ADMIN_TOKEN.length < 32)
        return new Response("Administration disabled", {status:403});
      const auth = request.headers.get("Authorization");
      if (auth !== "Bearer " + env.ADMIN_TOKEN) return new Response("Unauthorized", {status:401});
      return env.LIVE.get(env.LIVE.idFromName("admin")).fetch(request);
    }
    const live = /^\/(live|party)\/([a-f0-9]{32,64})$/.exec(path);
    if (live && request.headers.get("Upgrade")?.toLowerCase() === "websocket") {
      return env.LIVE.get(env.LIVE.idFromName(path)).fetch(request);
    }
    const match = /^\/v1\/([a-f0-9]{64})\/([a-f0-9]{64})$/.exec(path);
    if (!match || request.headers.get("Upgrade")?.toLowerCase() !== "websocket")
      return new Response("Expected Universe WebSocket", { status: 400 });
    return env.ROOM.get(env.ROOM.idFromName(match[1])).fetch(request);
  }
};

export class StormRoom extends DurableObject {
  fetch(request) {
    const id = new URL(request.url).pathname.split("/").pop();
    const peers = this.ctx.getWebSockets();
    if (peers.length >= 32) return new Response("Room full", { status: 429 });
    const [client, socket] = Object.values(new WebSocketPair());
    this.ctx.acceptWebSocket(socket);
    socket.serializeAttachment({ id, at: 0, on: false, count: 0, until: 0 });
    for (const other of peers) {
      const state = other.deserializeAttachment();
      if (state.id === id) {
        this.stop(other);
        other.close(1000, "Reconnected");
      } else if (state.on && Date.now() - state.at < 2500) {
        socket.send(state.id + "1");
      }
    }
    return new Response(null, { status: 101, webSocket: client });
  }

  broadcast(socket, state) {
    socket.serializeAttachment(state);
    for (const peer of this.ctx.getWebSockets()) {
      if (peer !== socket && peer.readyState === 1) {
        try { peer.send(state.id + (state.on ? "1" : "0")); } catch {}
      }
    }
  }

  webSocketMessage(socket, message) {
    if (socket.readyState !== 1) return;
    const state = socket.deserializeAttachment();
    const now = Date.now();
    if (now >= state.until) { state.until = now + 1000; state.count = 0; }
    if (++state.count > 16 || (message !== "1" && message !== "0" && message !== "p")) {
      this.stop(socket);
      socket.close(1008, "Invalid update");
      return;
    }
    if (message === "p") {
      socket.serializeAttachment(state);
      socket.send("p");
      return;
    }
    state.at = now;
    state.on = message === "1";
    this.broadcast(socket, state);
  }

  stop(socket) {
    const state = socket.deserializeAttachment();
    if (state?.on) {
      state.on = false;
      this.broadcast(socket, state);
    }
  }

  webSocketClose(socket) { this.stop(socket); socket.close(); }
  webSocketError(socket) { this.stop(socket); }
}

export { LiveRoom } from "./live.mjs";
