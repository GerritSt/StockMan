// The pages sit side by side in one strip (the deck), in the order of the nav. Going to a page slides the strip;
// on a phone or trackpad you swipe between them, and the nav's underline follows your finger. Each page keeps its
// own scroll position, and the address bar follows the page in view (Back goes to the page you came from).
// A page is a view: { mount(el), render(state, what), path(), title(), route?(path), shown?() }.
const reduced = matchMedia("(prefers-reduced-motion: reduce)").matches;
let deck, nav, ink, pages = [], active = null;

export function keyOf(path) {
  path = path.replace(/\/+$/, "") || "/";
  if (path === "/") return "home";
  if (path === "/docs" || path.startsWith("/docs/")) return "docs";
  return path.slice(1).toLowerCase();
}
const indexOf = key => pages.findIndex(p => p.key === key);
export const current = () => pages[indexOf(active)];
export const all = () => pages;
export const has = path => indexOf(keyOf(path)) >= 0;

// list: [{ key, path, label, view }]. Panes that stay keep their element, scroll and state.
export function setPages(list, navHtml) {
  if (list.map(p => p.key).join() === pages.map(p => p.key).join()) return false;
  const old = new Map(pages.map(p => [p.key, p]));
  pages = list.map(p => old.get(p.key) || p);
  for (const p of pages) if (!p.el) { p.el = document.createElement("section"); p.el.className = "pane"; p.el.dataset.key = p.key; p.view.mount(p.el); }
  deck.replaceChildren(...pages.map(p => p.el));
  nav.innerHTML = pages.map(p => `<a href="${p.path}" data-key="${p.key}">${navHtml(p.label)}</a>`).join("") + `<i class="ink"></i>`;
  ink = nav.querySelector(".ink");
  if (active) align(false);
  return true;
}

export function go(path, { push = true, smooth = true } = {}) {
  let key = keyOf(path);
  if (indexOf(key) < 0) { key = "home"; path = "/"; }
  const p = pages[indexOf(key)];
  if (p.view.route) p.view.route(path);
  if (push && location.pathname !== path) history.pushState(null, "", path);
  else if (!push && location.pathname !== path) history.replaceState(null, "", path);
  setActive(key);
  align(smooth);
}

// Our own slide instead of the browser's smooth scroll (which takes 0.5-0.7 s): about 0.3 s, easing out, with snapping
// paused while it runs so the two don't fight.
let anim = 0;
function align(smooth) {
  cancelAnimationFrame(anim);
  const to = indexOf(active) * deck.clientWidth, from = deck.scrollLeft, dist = to - from;
  if (Math.abs(dist) < 2) { deck.style.scrollSnapType = ""; settle(); return; }
  if (!smooth || reduced) { deck.style.scrollSnapType = ""; deck.scrollTo({ left: to, behavior: "instant" }); settle(); return; }
  const pages = Math.abs(dist) / deck.clientWidth, ms = 260 + 60 * Math.min(pages - 1, 3), t0 = performance.now();
  deck.style.scrollSnapType = "none";
  const step = now => {
    const t = Math.min(1, (now - t0) / ms), e = 1 - Math.pow(1 - t, 3);
    deck.scrollLeft = from + dist * e;
    if (t < 1) anim = requestAnimationFrame(step);
    else { deck.style.scrollSnapType = ""; settle(); }
  };
  anim = requestAnimationFrame(step);
}

function setActive(key) {
  const changed = key !== active;
  active = key;
  const p = current();
  document.title = p.view.title();
  nav.querySelectorAll("a").forEach(a => a.classList.toggle("on", a.dataset.key === key));
  pages.forEach(x => (x.el.inert = false));
  if (changed && p.view.shown) p.view.shown();
}

// The strip stopped moving: the page in view is the current one (a swipe is a page change), the others go inert.
function settle() {
  if (deck.style.scrollSnapType === "none") return; // our slide is still running; it settles when it ends
  const i = Math.round(deck.scrollLeft / deck.clientWidth), p = pages[i];
  if (!p) return;
  if (p.key !== active) { const path = p.view.path(); if (location.pathname !== path) history.pushState(null, "", path); setActive(p.key); }
  pages.forEach(x => (x.el.inert = x.key !== active));
  moveInk();
}

// The underline sits between two nav links in proportion to how far the strip has moved.
function moveInk() {
  const links = [...nav.querySelectorAll("a")];
  if (!links.length || !ink) return;
  const x = deck.scrollLeft / (deck.clientWidth || 1), i = Math.max(0, Math.min(links.length - 1, Math.floor(x))), f = Math.min(1, Math.max(0, x - i));
  const a = links[i], b = links[Math.min(i + 1, links.length - 1)], base = nav.getBoundingClientRect().left;
  const ra = a.getBoundingClientRect(), rb = b.getBoundingClientRect();
  const left = ra.left + (rb.left - ra.left) * f - base, width = ra.width + (rb.width - ra.width) * f;
  ink.style.transform = `translateX(${left}px)`; ink.style.width = width + "px";
}

export function init(deckEl, navEl) {
  deck = deckEl; nav = navEl;
  let raf = 0, idle = 0;
  deck.addEventListener("scroll", () => {
    if (!raf) raf = requestAnimationFrame(() => { raf = 0; moveInk(); });
    if (!("onscrollend" in window)) { clearTimeout(idle); idle = setTimeout(settle, 120); }
  }, { passive: true });
  deck.addEventListener("scrollend", settle);
  // A finger or wheel during our slide takes over from it.
  const takeOver = () => { if (deck.style.scrollSnapType === "none") { cancelAnimationFrame(anim); deck.style.scrollSnapType = ""; } };
  deck.addEventListener("touchstart", takeOver, { passive: true });
  deck.addEventListener("wheel", takeOver, { passive: true });
  new ResizeObserver(() => { if (active) { deck.scrollTo({ left: indexOf(active) * deck.clientWidth, behavior: "instant" }); moveInk(); } }).observe(deck);
  addEventListener("popstate", () => go(location.pathname, { push: false }));
  // Links inside the app slide instead of loading a page; "#section" links glide within the page.
  document.addEventListener("click", e => {
    const a = e.target.closest("a[href]");
    if (!a || a.target || e.defaultPrevented || e.button || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
    const href = a.getAttribute("href");
    if (href.startsWith("#")) {
      const t = current() && current().el.querySelector(`[data-anchor="${CSS.escape(href.slice(1))}"]`);
      if (t) { e.preventDefault(); t.scrollIntoView({ behavior: reduced ? "instant" : "smooth", block: "start" }); }
      return;
    }
    const url = new URL(a.href, location.href);
    if (url.origin !== location.origin || url.pathname.startsWith("/api/") || indexOf(keyOf(url.pathname)) < 0) return;
    e.preventDefault();
    go(url.pathname);
  });
}
