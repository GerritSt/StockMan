// GET /api/state: everything this person may see, in one request and one database query. The browser keeps it
// (public/js/store.js) and draws every page from it; it asks again when the live channel says something changed.
//   { me, hub, docs, forms: { <slug>: { slug, title, summary, open, form, rows } }, work?, at }
// `work` (the project's tasks): the list goes to everyone unless WORK_LIST=viewers; hours, estimates and tokens only to
// owners and WORK_VIEWERS unless WORK_NUMBERS=everyone.
import { json } from "../lib/http.js";
import { loadHub, loadForm, loadDocs } from "../lib/content.js";
import { listAllResponses } from "../lib/responses.js";
import { buildHubState } from "../hub/state.js";
import { rowsFor } from "./responses.js";
import { workFor } from "../work/tasks.js";
import taskFiles from "../generated/tasks.js";

function workPart(env, viewer, h) {
  if (env.WORK_LIST === "viewers" && !viewer.worker) return {};
  return { work: workFor(env.TASKS || taskFiles, h.stages || [], { numbers: !!viewer.worker || env.WORK_NUMBERS === "everyone" }) };
}

export async function state(req, env, url, viewer) {
  const [h, docs] = await Promise.all([loadHub(env, url), loadDocs(env, url)]);
  if (!h) return json({ error: "hub.json missing" }, 500);
  const slugs = [...new Set([...(h.forms || []).map(f => f.slug), ...(h.attention || []).map(a => a.form).filter(Boolean)])];
  const defs = {};
  await Promise.all(slugs.map(async s => { const f = await loadForm(env, url, s); if (f) defs[s] = f; }));
  const responses = await listAllResponses(env, Object.keys(defs));
  const forms = {};
  for (const f of h.forms || []) if (defs[f.slug]) forms[f.slug] = { slug: f.slug, title: f.title, summary: f.summary || "", open: !defs[f.slug].closed, form: defs[f.slug], rows: rowsFor(defs[f.slug], responses[f.slug], viewer) };
  return json({
    me: { email: viewer.email, owner: viewer.owner, worker: !!viewer.worker },
    hub: buildHubState({ hub: h, forms: defs, responses, docs, viewer }),
    docs, forms, ...workPart(env, viewer, h), at: new Date().toISOString(),
  });
}
