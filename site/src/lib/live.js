// Live updates. One Durable Object ("hub") holds every open page's WebSocket. When anyone saves, the Worker tells it,
// and it passes a short note to every page: {type:"changed", what, form}. The note carries no data: each page asks
// /api/state again, so what a person may see is always decided by the server (others' answers stay hidden until you
// have sent yours). Sockets hibernate between notes, and "ping" is answered without waking the object, so an idle
// hub costs nothing.
export class Live {
  constructor(state) {
    this.state = state;
    if (typeof WebSocketRequestResponsePair !== "undefined") state.setWebSocketAutoResponse(new WebSocketRequestResponsePair("ping", "pong"));
  }
  async fetch(req) {
    if (new URL(req.url).pathname === "/notify") {
      const note = await req.text();
      for (const ws of this.state.getWebSockets()) { try { ws.send(note); } catch { /* closing */ } }
      return new Response("ok");
    }
    if (req.headers.get("upgrade") !== "websocket") return new Response("expected a WebSocket", { status: 426 });
    const [client, server] = Object.values(new WebSocketPair());
    this.state.acceptWebSocket(server);
    return new Response(null, { status: 101, webSocket: client });
  }
  webSocketMessage() { /* pages only ping */ }
  webSocketClose(ws, code) { try { ws.close(code, "closed"); } catch { /* already closed */ } }
}

const hubObject = env => env.LIVE.get(env.LIVE.idFromName("hub"));

// A page opening its live connection (/api/live); the Worker has already checked who is asking.
export const connect = (req, env) => (env.LIVE ? hubObject(env).fetch(req) : new Response("no live updates here", { status: 404 }));

// Tell every open page that something changed. Runs after the response is sent (ctx.waitUntil) when it can.
export function notify(env, ctx, note) {
  if (!env.LIVE) return;
  const p = hubObject(env).fetch("https://live/notify", { method: "POST", body: JSON.stringify({ type: "changed", ...note }) }).catch(() => {});
  ctx && ctx.waitUntil ? ctx.waitUntil(p) : p;
}
