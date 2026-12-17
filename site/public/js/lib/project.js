// The project's name and words (hub.json `project`, served in the hub state); nothing in the core names a project.
import { esc } from "./dom.js";

// The brand in the header: the project's mark (a letter; the theme may draw a logo over it), name and tagline.
export const brandHtml = p => `<div class="logo">${esc((p && p.mark) || "")}</div><div><b>${esc((p && p.name) || "")}</b><small>${esc((p && p.tagline) || "Development hub")}</small></div>`;
// "What · Project", or just the one when they are the same.
export const titleOf = (what, p) => { const n = p && p.name; return n && what !== n ? `${what} · ${n}` : what || n || ""; };
