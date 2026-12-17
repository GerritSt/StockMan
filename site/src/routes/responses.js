// /api/forms/<slug>/responses (GET, POST) and /api/forms/<slug>/export.csv
import { json, text, clip } from "../lib/http.js";
import { loadForm, questionsOf } from "../lib/content.js";
import { listResponses, saveResponse } from "../lib/responses.js";
import { notify } from "../lib/live.js";

// Others' answers stay hidden until you have sent your own (owners always see them); names and progress always show.
export const visibleTo = (rows, viewer) => {
  const open = !viewer.email || viewer.owner || rows.some(r => r.id === viewer.email && r.finished);
  return rows.map(r => ({ ...r, answers: open || r.id === viewer.email ? r.answers : {} }));
};

// What this person may see of a questionnaire's rows (also used by /api/state).
export const rowsFor = (form, rows, viewer) =>
  form.showOthers === false && !viewer.owner ? rows.filter(r => r.id === viewer.email) : visibleTo(rows, viewer);

export async function responses(req, env, url, viewer, slug, what, ctx) {
  const form = await loadForm(env, url, slug);
  if (!form) return json({ error: "no such form" }, 404);

  if (what === "responses" && req.method === "GET") {
    return json(rowsFor(form, await listResponses(env, slug), viewer));
  }
  if (what === "responses" && req.method === "POST") {
    if (form.closed) return json({ error: "closed" }, 403);
    const p = await req.json().catch(() => null);
    if (p && viewer.email) p.id = viewer.email;
    if (!p || !(viewer.email || /^[a-z0-9]{6,40}$/.test(p.id || "")) || clip(p.name, 120).trim().length < 2) return json({ error: "bad request" }, 400);
    const ids = new Set(questionsOf(form).map(q => q.id));
    const answers = {};
    for (const [k, v] of Object.entries(p.answers || {})) if (ids.has(k)) answers[k] = clip(v, 5000);
    const updated = await saveResponse(env, slug, { id: p.id, name: clip(p.name, 120).trim(), role: clip(p.role, 120), answers, finished: !!p.finished });
    notify(env, ctx, { what: "answers", form: slug });
    return json({ ok: true, updated });
  }
  if (what === "export.csv" && req.method === "GET") {
    if (!viewer.owner && !(env.ADMIN_KEY && url.searchParams.get("key") === env.ADMIN_KEY)) return json({ error: "forbidden" }, 403);
    const qs = questionsOf(form), rows = await listResponses(env, slug);
    const cell = v => `"${String(v ?? "").replace(/"/g, '""')}"`;
    const lines = [["name", "email", "role", "updated", "sent", ...qs.map(q => q.text)].map(cell).join(",")];
    for (const r of rows) lines.push([r.name, r.email || "", r.role, r.updated, r.sent || "", ...qs.map(q => r.answers[q.id] || "")].map(cell).join(","));
    return text("﻿" + lines.join("\r\n"), 200, "text/csv; charset=utf-8", { "content-disposition": `attachment; filename="${slug}.csv"` });
  }
  return json({ error: "method not allowed" }, 405);
}
