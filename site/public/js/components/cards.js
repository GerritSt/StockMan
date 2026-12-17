// The cards in section 2: why an app, next steps, latest, who is involved, documents. Each hides when it has nothing to say.
import { esc, avatar, fmtDate } from "../lib/dom.js";

export const purpose = p => !p ? "" :
  `<div class="card"><h3>${esc(p.heading)}</h3><p>${esc(p.intro)}</p><div class="goal">${esc(p.goal)}</div><p>${esc(p.measure)}</p>${p.note ? `<span class="pill">${esc(p.note)}</span>` : ""}</div>`;

export const nextSteps = next => !next.length ? "" :
  `<div class="card"><h3>Next steps</h3><ol class="next">${next.map(s => `<li>${esc(s)}</li>`).join("")}</ol></div>`;

export const latest = items => !items.length ? "" :
  `<div class="card"><h3>Latest</h3><ul class="tl">${items.map(u => `<li${u.live ? ' class="live"' : ""}><small>${fmtDate(u.date)}</small>${esc(u.text)}</li>`).join("")}</ul></div>`;

export const people = list => !list.length ? "" :
  `<div class="card"><h3>Who is involved</h3><div class="people">${list.map(m => `<div class="person">${avatar(m.name)}<div><b>${esc(m.name)}</b><small>${esc(m.role)}</small></div></div>`).join("")}</div></div>`;

export const docsCard = (docs, count) => !docs.length ? "" :
  `<div class="card"><h3>Documents</h3>${docs.map(d => `<p style="margin:8px 0"><a href="/docs/${esc(d.slug)}"><b>${esc(d.title)}</b></a><br><small class="empty" style="font-style:normal">${esc(d.summary)}</small></p>`).join("")}` +
  `<a class="back" href="/docs">${count > docs.length ? `All ${count} documents` : "All documents"} →</a></div>`;
