// Tasks: one plain-text file per task in the project repo, tasks/YYYY-MM-DD-<slug>.md, front matter then the body
// (what is wanted, then notes). The same shape as the Agent system's task files. Read at build time
// (scripts/build-tasks.mjs) into src/generated/tasks.js. Pure: tested directly.
//   ---
//   title: Write the vision          status: todo | in_progress | blocked | done | dropped
//   phase: Vision                    a stage name from hub.json
//   who: Gerrit                      estimate: 3   (hours: always, also on done tasks; the agent's best guess)
//   actual: 3.5                      (hours it really took, start to finish; `spent` is read the same)
//   time: measured | estimated       (how the actual was found: timed while working, or worked out afterwards)
//   review: 0.5                      (hours the owner spent reading, trying and deciding, on top of the actual)
//   confirmed: yes                   (only when Gerrit has confirmed or given the actual)
//   tokens: 1.2M (optional)          due: 2026-12-20 (optional)
// A task is only done with its actual: the estimate never stands in for it. missingTime() finds the ones without, and
// test/tasks.test.mjs fails on them. Estimates and actuals are both kept, so estimating can be measured and improved.
//   created: 2026-12-13              done: 2026-12-14            from: the thread or chat that made it
//   order: 2                         optional: the order within its phase on Next (lower first)
//   ---
export const STATUSES = ["todo", "in_progress", "blocked", "done", "dropped"];
export const TIMES = ["measured", "estimated"];

export const tokensOf = v => {
  const m = String(v ?? "").trim().replace(/[\s_,]/g, "").match(/^(\d+(?:\.\d+)?)([kKmM]?)$/);
  return m ? Math.round(Number(m[1]) * ({ k: 1e3, m: 1e6 }[m[2].toLowerCase()] || 1)) : 0;
};
const hours = v => { const n = Number(String(v ?? "").replace(/h$/i, "").trim()); return isFinite(n) && n > 0 ? n : 0; };
const date = v => (/^\d{4}-\d{2}-\d{2}/.test(String(v || "")) ? String(v).slice(0, 10) : "");

// One file's text → a task, or null when it has no front matter or no title (never guessed).
export function parseTask(text, file = "") {
  const m = String(text || "").replace(/\r\n/g, "\n").match(/^---\n([\s\S]*?)\n---\n?([\s\S]*)$/);
  if (!m) return null;
  const meta = {};
  for (const l of m[1].split("\n")) { const i = l.indexOf(":"); if (i > 0) meta[l.slice(0, i).trim().toLowerCase()] = l.slice(i + 1).replace(/\s+#\s.*$/, "").trim().replace(/^["'](.*)["']$/, "$1"); }
  if (!meta.title) return null;
  const status = STATUSES.includes(meta.status) ? meta.status : meta.status === "doing" ? "in_progress" : "todo";
  const id = file.replace(/^.*\//, "").replace(/\.md$/, "");
  return { id, title: meta.title, status, phase: meta.phase || "", who: meta.who || "", estimate: hours(meta.estimate), actual: hours(meta.actual) || hours(meta.spent), time: TIMES.includes(meta.time) ? meta.time : "", review: hours(meta.review), confirmed: /^(yes|true|y)$/i.test(meta.confirmed || ""),
    tokens: tokensOf(meta.tokens), due: date(meta.due), order: isFinite(Number(meta.order)) && meta.order !== "" && meta.order != null ? Number(meta.order) : null, created: date(meta.created) || date(id), done: date(meta.done), from: meta.from || "", body: m[2].trim() };
}

const round = n => Math.round(n * 100) / 100;
const NUMBERS = ["estimate", "actual", "time", "review", "confirmed", "hours", "basis", "tokens"];

// The hours of work a task counts, and where that number comes from (the owner's review time is kept apart in `review`):
//   confirmed  Gerrit confirmed or gave the actual      recorded  an actual was written, not yet confirmed
//   none       no actual: nothing to count, and on a done task the time is missing
export function hoursOf(t) {
  if (t.actual) return { hours: t.actual, basis: t.confirmed ? "confirmed" : "recorded" };
  return { hours: 0, basis: "none" };
}

// Done tasks without the time they really took. There should be none.
export const missingTime = tasks => tasks.filter(t => t.status === "done" && !t.actual);

// The Work page for one person: Now (in progress, blocked), Next (to do, in stage order), Done (newest first), and totals.
// Without `numbers` (not an owner or work viewer, unless WORK_NUMBERS=everyone) hours, estimates and tokens are left out.
export function workFor(tasks, stages = [], { numbers = true } = {}) {
  const order = stages.map(s => s.name);
  const stageIx = t => { const i = order.indexOf(t.phase); return i < 0 ? 99 : i; };
  const strip = t => { const o = { ...t }; if (!numbers) for (const k of NUMBERS) delete o[k]; return o; };
  const live = tasks.filter(t => t.status !== "dropped").map(t => ({ ...t, ...hoursOf(t) }));
  const now = live.filter(t => t.status === "in_progress" || t.status === "blocked").sort((a, b) => (a.status === "blocked") - (b.status === "blocked") || stageIx(a) - stageIx(b));
  const next = live.filter(t => t.status === "todo").sort((a, b) => stageIx(a) - stageIx(b) || (a.order ?? 999) - (b.order ?? 999) || (a.due || "9").localeCompare(b.due || "9") || a.created.localeCompare(b.created) || a.id.localeCompare(b.id));
  const done = live.filter(t => t.status === "done").sort((a, b) => (b.done || b.created).localeCompare(a.done || a.created));
  const sum = (list, k) => round(list.reduce((s, t) => s + (t[k] || 0), 0));
  // The review time stays out of it: the estimate is for the work.
  // Estimate against actual counts only the times Gerrit has confirmed.
  const confirmed = done.filter(t => t.estimate && t.basis === "confirmed");
  const totals = numbers ? {
    work: sum(live, "hours"), review: sum(live, "review"), spent: round(sum(live, "hours") + sum(live, "review")), tokens: sum(live, "tokens"),
    unconfirmed: round(done.filter(t => t.basis !== "confirmed").reduce((s, t) => s + t.hours + t.review, 0)),
    toConfirm: done.filter(t => t.basis === "recorded").length,
    noTime: missingTime(done).length,
    noEstimate: live.filter(t => !t.estimate).length,
    left: round([...now, ...next].reduce((s, t) => s + Math.max(0, t.estimate - t.actual), 0)),
    accuracy: confirmed.length ? { estimate: sum(confirmed, "estimate"), actual: sum(confirmed, "hours"), tasks: confirmed.length } : null,
  } : null;
  const byPhase = order.map(p => {
    const all = live.filter(t => t.phase === p);
    return { phase: p, done: done.filter(t => t.phase === p).length, total: all.length, ...(numbers && { work: sum(all, "hours"), review: sum(all, "review") }) };
  }).filter(p => p.total);
  return { numbers, now: now.map(strip), next: next.map(strip), done: done.map(strip), doneCount: done.length, byPhase, totals };
}
