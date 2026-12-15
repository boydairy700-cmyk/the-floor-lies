// floorlies-relay - room relay for The Floor Lies online co-op.
// One Durable Object per room code, two seats, messages relayed to the peer.
// Not deployed. Deploy steps and the free-tier maths are in README.md.

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (url.pathname === "/health") {
      return new Response("ok", { headers: { "content-type": "text/plain" } });
    }
    const m = url.pathname.match(/^\/room\/([A-Z0-9]{4,8})$/);
    if (!m) return new Response("not found", { status: 404 });
    if (request.headers.get("Upgrade") !== "websocket") {
      return new Response("expected websocket", { status: 426 });
    }
    const id = env.ROOM.idFromName(m[1]);
    return env.ROOM.get(id).fetch(request);
  },
};

export class Room {
  constructor(state, env) {
    this.state = state;
    this.seats = [];          // up to two WebSockets
    this.state.blockConcurrencyWhile(async () => {
      this.seats = (await this.state.storage.get("seats")) || [];
    });
  }

  async fetch(request) {
    const pair = new WebSocketPair();
    const [client, server] = Object.values(pair);
    server.accept();
    if (this.seats.length >= 2) {
      server.send(JSON.stringify({ t: "full" }));
      server.close(1013, "room full");
      return new Response(null, { status: 101, webSocket: client });
    }
    const seat = this.seats.length;
    this.seats.push(server);
    server.send(JSON.stringify({ t: "hello", seat, peer: this.seats.length === 2 }));
    if (this.seats.length === 2) this.broadcast({ t: "peer", joined: true }, server);

    server.addEventListener("message", (msg) => {
      for (const s of this.seats) {
        if (s !== server) {
          try { s.send(msg.data); } catch (e) { /* peer gone */ }
        }
      }
    });
    const drop = () => {
      this.seats = this.seats.filter((s) => s !== server);
      this.broadcast({ t: "peer", joined: false });
    };
    server.addEventListener("close", drop);
    server.addEventListener("error", drop);
    return new Response(null, { status: 101, webSocket: client });
  }

  broadcast(obj, except) {
    const data = JSON.stringify(obj);
    for (const s of this.seats) {
      if (s === except) continue;
      try { s.send(data); } catch (e) { /* peer gone */ }
    }
  }
}
