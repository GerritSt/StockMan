// DOM and formatting helpers. Everything from the database or a form is user input: pass it through esc().
export const esc = s => String(s ?? "").replace(/[&<>"']/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]);
export const $ = (sel, root = document) => root.querySelector(sel);
export const $$ = (sel, root = document) => [...root.querySelectorAll(sel)];
export const initials = n => String(n || "").trim().split(/\s+/).map(w => w[0]).slice(0, 2).join("").toUpperCase() || "?";
const COLORS = ["#1A61A7", "#EF2A63", "#4F8A12", "#B97E05", "#7A4FB5", "#E9272B"];
export const colorFor = n => { let h = 0; for (const c of String(n || "")) h = (h * 31 + c.charCodeAt(0)) >>> 0; return COLORS[h % COLORS.length]; };
export const avatar = (name, cls = "av") => `<span class="${cls}" style="background:${colorFor(name)}">${esc(initials(name))}</span>`;
export const fmtDate = iso => { const d = new Date(iso); return isNaN(d) ? esc(iso) : d.toLocaleDateString("en-GB", { day: "numeric", month: "short", year: "numeric", timeZone: "Africa/Johannesburg" }); };
export const plural = (n, one, many) => `${n} ${n === 1 ? one : many}`;
