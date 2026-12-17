// Keeps the browser's copy (store.js) and the server in step. Nothing a person does waits for the network.
//   pull()        GET /api/state, one request with everything this person may see, into the store
//   send(key, …)  a change goes into the outbox (kept in localStorage, so nothing is lost on a reload or offline)
//                 and is sent shortly after; one entry per key, so a newer change replaces an unsent older one.
//                 Failed sends retry with backoff, when the connection comes back and when the tab is shown again.
//   live          a WebSocket to /api/live. When anyone saves, the server says "changed" and we pull again.
// onStatus(fn) reports { pending, offline } for the "saved" line on a page.
import * as store from "./store.js";

const OUT = "hub:outbox:v1";
let outbox = (() => { try { return JSON.parse(localStorage.getItem(OUT)) || {}; } catch { return {}; } })();
const keepOutbox = () => { try { localStorage.setItem(OUT, JSON.stringify(outbox)); } catch { /* ignore */ } };

const watchers = new Set();
let offline = false;
const report = () => watchers.forEach(fn => fn({ pending: Object.keys(outbox).length, offline }));
export const onStatus = fn => { watchers.add(fn); fn({ pending: Object.keys(outbox).length, offline }); return () => watchers.delete(fn); };
export const pending = key => key in outbox;

// Cloudflare Access ran out: reload once so it signs you in again (the outbox survives the reload).
function reauth() { if (!sessionStorage.getItem("reauth")) { sessionStorage.setItem("reauth", "1"); location.reload(); } }
async function request(path, opts) {
  const r = await fetch(path, { ...opts, headers: { accept: "application/json", ...(opts && opts.body ? { "content-type": "application/json" } : {}) } });
  if (r.status === 401) { reauth(); throw Object.assign(new Error("signed out"), { status: 401 }); }
  if (!r.ok) throw Object.assign(new Error(`${path}: ${r.status}`), { status: r.status });
  sessionStorage.removeItem("reauth");
  return r.json();
}

// ---- pull ----
let pulling = null, again = false, pullTimer = 0;
export function pull() {
  if (pulling) { again = true; return pulling; }
  pulling = request("/api/state").then(s => { offline = false; store.setServer(s); report(); return s; })
    .catch(e => { if (!e.status) { offline = true; report(); } throw e; })
    .finally(() => { pulling = null; if (again) { again = false; pull().catch(() => {}); } });
  return pulling;
}
const pullSoon = () => { clearTimeout(pullTimer); pullTimer = setTimeout(() => pull().catch(() => {}), 250); };

// ---- outbox ----
let sendTimer = 0, backoff = 1000, flushing = false;
export function send(key, path, body) {
  outbox[key] = { path, body, at: Date.now() + Math.random() };
  keepOutbox(); report();
  clearTimeout(sendTimer); sendTimer = setTimeout(flushOutbox, 700);
}
export async function flushOutbox() {
  clearTimeout(sendTimer);
  if (flushing) return;
  flushing = true;
  try {
    for (const [key, entry] of Object.entries(outbox)) {
      try {
        await request(entry.path, { method: "POST", body: JSON.stringify(entry.body) });
        offline = false; backoff = 1000;
      } catch (e) {
        if (!e.status || e.status >= 500 || e.status === 401) { // offline or the server's fault: try again later
          offline = !e.status; report();
          sendTimer = setTimeout(flushOutbox, backoff); backoff = Math.min(backoff * 2, 30000);
          return;
        }
        console.warn("dropped a change the server refused", key, e.status); // 400/403: it will never be accepted
      }
      if (outbox[key] && outbox[key].at === entry.at) delete outbox[key]; // unless it changed again meanwhile
      keepOutbox();
    }
  } finally { flushing = false; report(); }
  if (Object.keys(outbox).length) flushOutbox();
}

// ---- live ----
let ws = null, wsTries = 0, wsPing = 0, wsOpened = false;
function connect() {
  if (ws && ws.readyState <= 1) return;
  try { ws = new WebSocket(`${location.protocol === "https:" ? "wss" : "ws"}://${location.host}/api/live`); } catch { return retry(); }
  ws.onopen = () => { wsTries = 0; if (wsOpened) pullSoon(); wsOpened = true; clearInterval(wsPing); wsPing = setInterval(() => ws.readyState === 1 && ws.send("ping"), 25000); };
  ws.onmessage = e => { if (e.data === "pong") return; try { if (JSON.parse(e.data).type === "changed") pullSoon(); } catch { /* ignore */ } };
  ws.onclose = () => { clearInterval(wsPing); retry(); };
}
function retry() { if (document.hidden) return; setTimeout(connect, Math.min(1000 * 2 ** wsTries++, 30000)); }

// ---- start ----
export function start() {
  pull().catch(() => {});
  if (Object.keys(outbox).length) flushOutbox();
  connect();
  addEventListener("online", () => { flushOutbox(); pullSoon(); connect(); });
  document.addEventListener("visibilitychange", () => {
    if (document.hidden) flushOutbox();
    else { flushOutbox(); pullSoon(); connect(); }
  });
}
