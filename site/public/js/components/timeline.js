// "Where we are": the phases on a rail. The phase marked "now" is open until you point at or tap another.
import { esc, $$ } from "../lib/dom.js";

const LABEL = { now: "Now", done: "Done", next: "Next", later: "Later" };
const tag = s => { const l = LABEL[s.status] || "Later"; return s.when && s.when !== l ? `${l} · ${esc(s.when)}` : l; };

export const timeline = (stages, at, note = "Point at a phase, or tap it, to see what happens in it.") =>
  `<div class="card"><h3>Where we are</h3><p class="lead">${esc(note)}</p>` +
  `<div class="tl2" style="--n:${stages.length};--at:${at}"><div class="rail"><i></i></div>` +
  stages.map((s, i) => `<div class="ph ${esc(s.status)}" tabindex="0"><span class="dot">${s.status === "done" ? "✓" : i + 1}</span>` +
    `<div class="pc"><i>${tag(s)}</i><b>${esc(s.name)}</b><span>${esc(s.detail)}</span><ul>${(s.items || []).map(x => `<li>${esc(x)}</li>`).join("")}</ul></div></div>`).join("") +
  `</div></div>`;

// Clicks open a phase; the rail fills in once the page is in view (showRail), animated the first time only.
export function bindTimeline(root) {
  $$(".ph", root).forEach(el => (el.onclick = () => {
    const open = el.classList.contains("open");
    $$(".ph.open", root).forEach(x => x.classList.remove("open"));
    if (!open) el.classList.add("open");
  }));
}
export function showRail(root, animate) {
  const t = root.querySelector(".tl2");
  if (t) animate ? requestAnimationFrame(() => requestAnimationFrame(() => t.classList.add("go"))) : t.classList.add("go");
}
