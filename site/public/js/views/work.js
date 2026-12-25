// Work: the project's tasks (tasks/*.md in the repo), as plain project management: what is being done now, what is
// next with its estimate, and what is done with the hours it took. The server decides who sees hours, estimates and
// tokens (work.numbers); without them the page shows the tasks alone. Task text is the repo's own (trusted), but it
// is still escaped like everything else.
import { esc, fmtDate, plural } from "../lib/dom.js";
import { titleOf } from "../lib/project.js";
import { hero, sectionHead } from "../components/section.js";

const h = n => `${Math.round(n * 10) / 10} h`;
const tok = n => (n >= 1e6 ? `${Math.round(n / 1e5) / 10}M` : n >= 1e3 ? `${Math.round(n / 100) / 10}k` : String(n));
const reviewOf = owner => (owner ? `${owner}'s review` : "review");
const SHOWN = 30; // done tasks in view; the rest open on request
const LABEL = { in_progress: "In progress", blocked: "Blocked", todo: "To do", done: "Done" };

function row(t, w, kind, owner) {
  const meta = [t.phase, t.who, kind === "done" && t.done ? fmtDate(t.done) : t.due ? "due " + fmtDate(t.due) : ""].filter(Boolean).map(esc).join(" · ");
  // Done: the time it took and how sure that is; still to come: time so far against the estimate.
  const est = t.estimate ? `est. ${h(t.estimate)}` : "no estimate";
  const review = w.numbers && t.review ? `<small class="wsub">+ ${h(t.review)} ${esc(reviewOf(owner))}</small>` : "";
  const nums = !w.numbers ? "" : kind === "done"
    ? (t.basis === "none" ? `<small>time missing · ${est}</small>${review}` : `${h(t.hours)}${review}<small class="wsub">${est}${t.basis === "confirmed" ? " · confirmed" : `${t.time ? ` · ${t.time}` : ""} · not confirmed`}</small>`)
    : t.actual ? `${h(t.actual)} <small>of ${t.estimate ? h(t.estimate) : "?"}</small>${review}` : t.estimate ? `<small>est.</small> ${h(t.estimate)}` : `<small>no estimate</small>`;
  const tokens = w.numbers && t.tokens ? `<small class="wtok">${tok(t.tokens)} tokens</small>` : "";
  const body = t.body ? `<details><summary>${esc(t.title)}</summary><p class="wbody">${esc(t.body)}</p></details>` : `<b>${esc(t.title)}</b>`;
  return `<li class="wt ${esc(t.status)}"><div class="wmain">${t.status === "blocked" ? `<span class="wtag">${LABEL.blocked}</span>` : ""}${body}<small>${meta}</small></div>` +
    `<div class="wnum">${nums}${tokens}</div></li>`;
}
const list = (items, w, kind, empty, owner) => items.length ? `<ul class="wlist">${items.map(t => row(t, w, kind, owner)).join("")}</ul>` : `<p class="empty">${esc(empty)}</p>`;

function html(w, owner) {
  const t = w.totals, acc = t && t.accuracy;
  const stats = t ? `<div class="stats tstats"><div><div class="num">${t.spent ? h(t.spent) : "–"}</div><small>${t.spent ? (t.toConfirm ? `spent so far, ${t.toConfirm === w.doneCount ? "none" : "not all"} confirmed` : "spent so far") : "spent: not recorded yet"}${t.review ? `: ${h(t.work)} work and ${h(t.review)} ${esc(owner ? `${owner}'s reviews` : "reviews")}` : ""}</small></div>` +
    `<div><div class="num">${h(t.left)}</div><small>estimated still to do</small></div>` +
    `<div><div class="num">${w.doneCount}</div><small>${w.doneCount === 1 ? "task" : "tasks"} done</small></div>` +
    `<div><div class="num">${acc ? Math.round((acc.actual / acc.estimate) * 100) + "%" : "–"}</div><small>${acc ? `actual against estimate, over ${plural(acc.tasks, "confirmed task", "confirmed tasks")}` : "actual against estimate: nothing confirmed yet"}</small></div></div>` +
    [t.toConfirm ? `${plural(t.toConfirm, "done task", "done tasks")} (${h(t.unconfirmed)}) still need their time confirmed.` : "",
     t.noTime ? `${plural(t.noTime, "done task has", "done tasks have")} no time yet, so the hours above are too low.` : "",
     t.noEstimate ? `${plural(t.noEstimate, "task has", "tasks have")} no estimate yet.` : "",
     t.tokens ? `AI tokens so far: ${tok(t.tokens)}.` : ""].filter(Boolean).map(s => `<p class="lead wnote">${esc(s)}</p>`).join("") : "";
  const phases = w.byPhase.length ? `<div class="card"><h3>By phase</h3><div class="bars">${w.byPhase.map(p =>
    `<div class="bar-row"><span>${esc(p.phase)}</span><i style="--w:${(p.done / p.total) * 100}%"></i><b>${p.done} of ${p.total}</b></div>`).join("")}</div></div>` : "";
  const most = Math.max(0, ...w.byPhase.map(p => (p.work || 0) + (p.review || 0)));
  const time = t && most ? `<div class="card"><h3>Hours by phase</h3><div class="bars hours">${w.byPhase.map(p =>
    `<div class="bar-row"><span>${esc(p.phase)}</span><i style="--w:${(p.work / most) * 100}%;--r:${(p.review / most) * 100}%"></i><b>${h(p.work + p.review)}</b></div>`).join("")}</div>` +
    `<p class="hkey"><span class="k1">Work</span>${t.review ? `<span class="k2">${esc(owner ? `${owner}'s reviews` : "Reviews")}</span>` : ""}</p></div>` : "";
  const early = w.done.slice(SHOWN);
  return hero({ kicker: "Work", heading: "What's done and what's next", text: w.numbers ? "The project's tasks, with the time each took and the estimates for what's ahead." : "The project's tasks: what's being worked on, what's next and what's done." }) +
    stats + phases + time +
    sectionHead(1, "work-now", "Now", "Being worked on, or waiting on something.") + list(w.now, w, "now", "Nothing in progress right now.", owner) +
    sectionHead(2, "work-next", "Next", w.numbers ? "Still to do, in phase order, with estimates." : "Still to do, in phase order.") + list(w.next, w, "next", "Nothing planned yet.", owner) +
    sectionHead(3, "work-done", "Done", "Newest first.") + list(w.done.slice(0, SHOWN), w, "done", "Nothing finished yet.", owner) +
    (early.length ? `<details class="wmore"><summary>Show ${plural(early.length, "earlier task", "earlier tasks")}</summary>${list(early, w, "done", "", owner)}</details>` : "");
}

export function workView() {
  let el, last = "", state = null;
  return {
    mount(e) { el = e; el.innerHTML = `<div class="page" id="work-page"></div>`; },
    render(st, what) {
      if (what && what !== "server") return;
      state = st;
      const w = st.server.work, owner = st.server.hub.project?.owner, key = JSON.stringify([w || null, owner]);
      if (w && key !== last) { last = key; el.firstElementChild.innerHTML = html(w, owner); }
    },
    path: () => "/work",
    title: () => titleOf("Work", state && state.server.hub.project),
  };
}
