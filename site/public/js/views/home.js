// Home: the hub, drawn from the hub part of the stored state (worked out per person by the server, src/hub/state.js).
// Sections with nothing to show are left out and the rest are numbered in order. It redraws only when that part
// changed, and the timeline's rail fills in the first time the page comes into view.
import { esc } from "../lib/dom.js";
import { titleOf } from "../lib/project.js";
import { hero, sectionHead } from "../components/section.js";
import { about } from "../components/about.js";
import { timeline, bindTimeline, showRail } from "../components/timeline.js";
import { purpose, nextSteps, latest, people, docsCard } from "../components/cards.js";
import { attentionCards } from "../components/attention.js";

// Every word comes from hub.json (`project`, `sections`, ...); these are only fallbacks.
const DEFAULTS = {
  about: { title: "About", sub: "", jump: "About" },
  plan: { title: "Where we are and what is next", sub: "How far the work is, and the steps ahead.", jump: "The plan" },
  attention: { title: "Needs your attention", sub: "Where we need your input now." },
};
const sec = (s, k) => ({ ...DEFAULTS[k], ...((s.sections || {})[k] || {}) });

function sections(s) {
  const list = [], a = sec(s, "about"), p = sec(s, "plan"), t = sec(s, "attention");
  if (s.about) list.push({ id: "about", jump: a.jump, title: a.title, sub: a.sub, body: about(s.about) });
  list.push({
    id: "plan", jump: p.jump + (s.stage ? `: ${s.stage.name.toLowerCase()} stage` : ""), title: p.title, sub: p.sub,
    body: (s.stages.length ? timeline(s.stages, s.stage ? s.stage.index : 0, p.note) : "") +
      `<div class="cols"><div>${purpose(s.purpose)}${nextSteps(s.next)}</div><div>${latest(s.latest)}${people(s.people)}${docsCard(s.docs, s.docCount)}</div></div>`,
  });
  if (s.attention.length) list.push({ id: "attention", jump: `${t.title} (${s.attention.length})`, hot: true, title: t.title, sub: t.sub, body: attentionCards(s.attention) });
  return list;
}

export function homeView() {
  let el, last = "", seen = false, project = null;
  return {
    mount(e) { el = e; el.innerHTML = `<div class="page"></div>`; },
    render(state, what) {
      if (what && what !== "server") return;
      const s = state.server.hub, key = JSON.stringify(s);
      project = s.project;
      if (key === last) return;
      last = key;
      const list = sections(s), page = el.firstElementChild;
      page.innerHTML =
        hero(s.hero, list.map((x, i) => ({ id: x.id, label: `${i + 1} · ${x.jump}`, hot: x.hot }))) +
        list.map((x, i) => sectionHead(i + 1, x.id, x.title, x.sub) + x.body).join("") +
        (s.project.footer ? `<p class="foot">${esc(s.project.footer)}</p>` : "");
      bindTimeline(page);
      if (seen) showRail(page, false);
    },
    shown() { if (!seen) { seen = true; showRail(el, true); } },
    path: () => "/",
    title: () => titleOf(project && project.tagline, project),
  };
}
