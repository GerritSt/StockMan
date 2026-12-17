// A project hub on Cloudflare Workers + D1 (core file from the project-hub skill; the project's own words live in
// public/hub.json, its look in public/css/theme.css). Static files in public/ are served first; the Worker handles /api/*
// and the page paths that are not files. How it fits together: see ../README.md (Architecture).
//
//   GET  /api/state                           everything you may see: hub, docs, questionnaires and their answers, and the
//                                             project's tasks (Work), with hours for owners and WORK_VIEWERS
//   GET  /api/live                            WebSocket: a note whenever something changed, so pages ask again
//   GET  /api/forms/<slug>/responses          answers (others' only once you sent yours; owners see all)
//   POST /api/forms/<slug>/responses          save your answers {name, role, answers, finished}
//   GET  /api/forms/<slug>/export.csv         all answers as CSV (owners, or ?key=ADMIN_KEY)
import { json } from "./lib/http.js";
import { viewerOf } from "./lib/access.js";
import { connect } from "./lib/live.js";
import { state } from "./routes/state.js";
import { responses } from "./routes/responses.js";
import { page } from "./routes/pages.js";

export { Live } from "./lib/live.js";

export async function route(req, env, ctx) {
  const url = new URL(req.url);
  const viewer = await viewerOf(req, env);
  if (viewer.guarded && !viewer.email) return json({ error: "sign in first" }, 401);
  if (!url.pathname.startsWith("/api/")) return page(req, env, url);
  if (url.pathname === "/api/state") return state(req, env, url, viewer);
  if (url.pathname === "/api/live") return connect(req, env);
  const m = url.pathname.match(/^\/api\/forms\/([a-z0-9-]+)\/(responses|export\.csv)$/);
  if (m) return responses(req, env, url, viewer, m[1], m[2], ctx);
  return json({ error: "not found" }, 404);
}

export default { fetch: (req, env, ctx) => route(req, env, ctx) };
