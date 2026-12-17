// Page head and numbered section heads. Numbers come from the order of the sections actually shown.
import { esc } from "../lib/dom.js";

export const hero = ({ kicker, heading, text }, links = []) =>
  `<section class="hero">${kicker ? `<span class="kicker">${esc(kicker)}</span>` : ""}<h1>${esc(heading)}</h1><p>${esc(text)}</p>` +
  (links.length ? `<div class="jump">${links.map(l => `<a href="#${l.id}"${l.hot ? ' class="hot"' : ""}>${esc(l.label)}</a>`).join("")}</div>` : "") + `</section>`;

export const sectionHead = (n, id, title, sub) =>
  `<div class="sh" data-anchor="${id}"><span class="no">${n}</span><div><h2>${esc(title)}</h2>${sub ? `<p>${esc(sub)}</p>` : ""}</div></div>`;
