// Documents: the list (open questionnaires first, then the shared docs) and one doc at /docs/<slug>, both drawn from
// the stored state. Opening a doc slides it in within this page; "All documents" slides back.
// Doc bodies are rendered at build time from this repository's own docs (trusted), not from user input.
import { esc, fmtDate } from "../lib/dom.js";
import { titleOf } from "../lib/project.js";
import { hero } from "../components/section.js";

export function docsView() {
  let el, slug = null, last = "", state = null;
  const doc = () => state && state.server.docs.find(d => d.slug === slug);

  function draw(direction) {
    const s = state.server, page = el.firstElementChild;
    if (slug) {
      const d = doc();
      page.innerHTML = !d ? `<div class="card"><h2>Not found</h2><p><a href="/docs">Back to documents</a></p></div>` :
        `<a class="back" href="/docs">← All documents</a><article><span class="pill">${esc(d.group)}${d.updated ? " · updated " + fmtDate(d.updated) : ""}</span>${d.html}</article>`;
    } else {
      const forms = Object.values(s.forms).filter(f => f.open);
      page.innerHTML = hero({ kicker: "Documents", heading: "Everything we have written so far", text: s.hub.project.docsIntro || "Research, plans and decisions. They grow as we go; each one shows when it last changed." }) +
        `<div class="docs" style="margin-top:14px">` +
        forms.map(f => `<a class="doc" href="/${esc(f.slug)}"><span class="tag">Questionnaire</span><h3>${esc(f.title)}</h3><p>${esc(f.summary)}</p></a>`).join("") +
        s.docs.map(d => `<a class="doc" href="/docs/${esc(d.slug)}"><span class="tag">${esc(d.group)}${d.updated ? " · " + fmtDate(d.updated) : ""}</span><h3>${esc(d.title)}</h3><p>${esc(d.summary)}</p></a>`).join("") +
        `</div>` + (!s.docs.length && !forms.length ? `<p class="empty">Nothing shared yet.</p>` : "");
    }
    if (direction) { page.classList.remove("in-l", "in-r"); void page.offsetWidth; page.classList.add(direction); el.scrollTo({ top: 0 }); }
  }

  return {
    mount(e) { el = e; el.innerHTML = `<div class="page"></div>`; },
    render(st, what) {
      if (what && what !== "server") return;
      state = st;
      const key = JSON.stringify([st.server.docs, st.server.hub.project, Object.values(st.server.forms).map(f => [f.slug, f.title, f.summary, f.open]), slug]);
      if (key !== last) { last = key; draw(); }
    },
    route(path) {
      const next = (path.match(/^\/docs\/([a-z0-9-]+)\/?$/) || [])[1] || null;
      if (next === slug) return;
      const dir = next ? "in-r" : "in-l";
      slug = next;
      if (state) { last = ""; draw(dir); last = JSON.stringify([state.server.docs, state.server.hub.project, Object.values(state.server.forms).map(f => [f.slug, f.title, f.summary, f.open]), slug]); }
    },
    path: () => (slug ? `/docs/${slug}` : "/docs"),
    title: () => titleOf(doc() ? doc().title : "Documents", state && state.server.hub.project),
  };
}
