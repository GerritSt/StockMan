// Section "About": who the partner is. A quote, a paragraph, and optionally steps (a funnel) and figures, each from hub.json.
import { esc } from "../lib/dom.js";

export const about = a => {
  const side = (a.funnel && a.funnel.length ? `${a.funnelTitle ? `<h3>${esc(a.funnelTitle)}</h3>` : ""}<div class="funnel">${a.funnel.map(s => `<span>${esc(s)}</span>`).join("")}</div>` : "") +
    (a.stats && a.stats.length ? `<div class="stats">${a.stats.map(([n, l]) => `<div><div class="num">${esc(n)}</div><small>${esc(l)}</small></div>`).join("")}</div>` : "") +
    (a.source ? `<p class="empty" style="margin-top:10px">${esc(a.source)}</p>` : "");
  return `<div class="card about"><div>${a.quote ? `<div class="goal">“${esc(a.quote)}”</div>` : ""}${a.text ? `<p>${esc(a.text)}</p>` : ""}</div>` +
    (side ? `<div>${side}</div>` : "") + `</div>`;
};
