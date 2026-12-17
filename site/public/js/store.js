// The browser's copy of the hub: the one place every page draws from, and where every change goes first.
//   server   the last /api/state (everything this person may see), replaced whole when sync.js pulls a new one
//   drafts   this person's own answers per questionnaire, as typed; they win over the server's copy while unsent
// It is kept in localStorage, so a visit draws at once from the last copy, also offline. Views subscribe and are
// told what changed ("server", "draft:<slug>"); they redraw only their part.
const KEY = "hub:state:v2";
const read = () => { try { return JSON.parse(localStorage.getItem(KEY)); } catch { return null; } };
let state = read() || { server: null, drafts: {} };
const subs = new Set();

let timer = 0;
const persist = () => { clearTimeout(timer); timer = setTimeout(flush, 150); };
const flush = () => { clearTimeout(timer); try { localStorage.setItem(KEY, JSON.stringify(state)); } catch { /* full or private mode */ } };
addEventListener("pagehide", flush);

const changed = what => { persist(); subs.forEach(fn => fn(state, what)); };

export const get = () => state;
export const subscribe = fn => { subs.add(fn); return () => subs.delete(fn); };

export function setServer(server) {
  // Someone else signed in on this browser: their drafts are not yours.
  if (state.server && state.server.me.email !== server.me.email) state = { server: null, drafts: {} };
  state = { ...state, server };
  changed("server");
}

export function setDraft(slug, me) {
  state = { ...state, drafts: { ...state.drafts, [slug]: me } };
  changed("draft:" + slug);
}
