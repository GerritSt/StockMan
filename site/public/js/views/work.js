// Work: the project's tasks (tasks/*.md in the repo), as plain project management: what is being done now, what is
// next with its estimate, and what is done with the hours it took. The server decides who sees hours, estimates and
// tokens (work.numbers); without them the page shows the tasks alone. Task text is the repo's own (trusted), but it
// is still escaped like everything else.
import { esc, fmtDate, plural } from "../lib/dom.js";
import { titleOf } from "../lib/project.js";
import { hero, sectionHead } from "../components/section.js";

const h = n => `${Math.round(n * 10) / 10} h`;
const tok = n => (n >= 1e6 ? `${Math.round(n / 1e5) / 10}M` : n >= 1e3 ? `${Math.round(n / 100) / 10}k` : String(n));
const LABEL = { in_progress: "In progress", blocked: "Blocked", todo: "To do", done: "Done" };

function row(t, w, kind) {
  const meta = [t.phase, t.who, kind === "done" && t.done ? fmtDate(t.done) : t.due ? "due " + fmtDate(t.due) : ""].filter(Boolean).map(esc).join(" · ");
  // Done: the time it took and how sure that is; still to come: time so far against the estimate.
  const est = t.estimate ? `est. ${h(t.estimate)}` : "no estimate";
  const nums = !w.numbers ? "" : kind === "done"
    ? (t.basis === "none" ? `<small>not recorded · ${est}</small>` : `${h(t.hours)}<small class="wsub">${t.basis === "estimate" ? "estimate, not confirmed" : `${est}${t.basis === "recorded" ? " · not confirmed" : " · confirmed"}`}</small>`)
    : t.actual ? `${h(t.actual)} <small>of ${t.estimate ? h(t.estimate) : "?"}</small>` : t.estimate ? `<small>est.</small> ${h(t.estimate)}` : `<small>no estimate</small>`;
  const tokens = w.numbers && t.tokens ? `<small class="wtok">${tok(t.tokens)} tokens</small>` : "";
  const body = t.body ? `<details><summary>${esc(t.title)}</summary><p class="wbody">${esc(t.body)}</p></details>` : `<b>${esc(t.title)}</b>`;
  return `<li class="wt ${esc(t.status)}"><div class="wmain">${t.status === "blocked" ? `<span class="wtag">${LABEL.blocked}</span>` : ""}${body}<small>${meta}</small></div>` +
    `<div class="wnum">${nums}${tokens}</div></li>`;
}
const list = (items, w, kind, empty) => items.length ? `<ul class="wlist">${items.map(t => row(t, w, kind)).join("")}</ul>` : `<p class="empty">${esc(empty)}</p>`;

function html(w) {
  const t = w.totals, acc = t && t.accuracy;
  const stats = t ? `<div class="stats tstats"><div><div class="num">${t.spent ? h(t.spent) : "–"}</div><small>${t.spent ? (t.unconfirmed ? "spent so far, partly estimated" : "spent so far") : "spent: not recorded yet"}</small></div>` +
    `<div><div class="num">${h(t.left)}</div><small>estimated still to do</small></div>` +
    `<div><div class="num">${w.doneCount}</div><small>${w.doneCount === 1 ? "task" : "tasks"} done</small></div>` +
    `<div><div class="num">${acc ? Math.round((acc.actual / acc.estimate) * 100) + "%" : "–"}</div><small>${acc ? `actual against estimate, over ${plural(acc.tasks, "confirmed task", "confirmed tasks")}` : "actual against estimate: nothing confirmed yet"}</small></div></div>` +
    [t.toConfirm ? `${plural(t.toConfirm, "done task", "done tasks")} (${h(t.unconfirmed)}) still need their actual time confirmed. Until then the estimate stands in.` : "",
     t.noEstimate ? `${plural(t.noEstimate, "task has", "tasks have")} no estimate yet.` : "",
     t.tokens ? `AI tokens so far: ${tok(t.tokens)}.` : ""].filter(Boolean).map(s => `<p class="lead wnote">${esc(s)}</p>`).join("") : "";
  const phases = w.byPhase.length ? `<div class="card"><h3>By phase</h3><div class="bars">${w.byPhase.map(p =>
    `<div class="bar-row"><span>${esc(p.phase)}</span><i style="--w:${(p.done / p.total) * 100}%"></i><b>${p.done} of ${p.total}</b></div>`).join("")}</div></div>` : "";
  return hero({ kicker: "Work", heading: "What's done and what's next", text: w.numbers ? "The project's tasks, with the time each took and the estimates for what's ahead." : "The project's tasks: what's being worked on, what's next and what's done." }) +
    stats + phases +
    sectionHead(1, "work-now", "Now", "Being worked on, or waiting on something.") + list(w.now, w, "now", "Nothing in progress right now.") +
    sectionHead(2, "work-next", "Next", w.numbers ? "Still to do, in phase order, with estimates." : "Still to do, in phase order.") + list(w.next, w, "next", "Nothing planned yet.") +
    sectionHead(3, "work-done", "Done", "Newest first.") + list(w.done, w, "done", "Nothing finished yet.") +
    (w.doneCount > w.done.length ? `<p class="empty">And ${w.doneCount - w.done.length} earlier.</p>` : "");
}

export function workView() {
  let el, last = "", state = null;
  return {
    mount(e) { el = e; el.innerHTML = `<div class="page" id="work-page"></div>`; },
    render(st, what) {
      if (what && what !== "server") return;
      state = st;
      const w = st.server.work, key = JSON.stringify(w || null);
      if (w && key !== last) { last = key; el.firstElementChild.innerHTML = html(w); }
    },
    path: () => "/work",
    title: () => titleOf("Work", state && state.server.hub.project),
  };
}
