// The project hub is one app: every page is drawn in the browser from one stored copy of the state, and the pages sit
// side by side so moving between them is a slide, never a page load.
//   store.js   the browser's copy (localStorage), drawn from at once on every visit
//   sync.js    keeps it in step with the server: one pull of everything, an outbox for changes, live updates
//   deck.js    the pages side by side, swiping, the nav and the address bar
//   views/     one view per page, each drawing its part of the state
import { esc } from "./lib/dom.js";
import { brandHtml } from "./lib/project.js";
import * as store from "./store.js";
import * as sync from "./sync.js";
import * as deck from "./deck.js";
import { homeView } from "./views/home.js";
import { docsView } from "./views/docs.js";
import { questionsView } from "./views/questions.js";
import { workView } from "./views/work.js";

const views = { home: homeView(), docs: docsView(), work: workView() };
const viewFor = slug => (views["form:" + slug] ||= questionsView(slug));

function pagesOf(server) {
  const forms = Object.values(server.forms).filter(f => f.open);
  return [{ key: "home", path: "/", label: "Home", view: views.home },
    ...forms.map(f => ({ key: f.slug, path: "/" + f.slug, label: f.title, view: viewFor(f.slug) })),
    { key: "docs", path: "/docs", label: "Documents", view: views.docs },
    ...(server.work ? [{ key: "work", path: "/work", label: "Work", view: views.work }] : [])];
}

// The address asked for. A page that only the fresh state has (say /work, new since the last visit) is not in the
// stored copy yet, so it waits for the fresh state instead of falling back to Home.
let started = false, fromCache = true, wanted = location.pathname;
function draw(state, what) {
  if (!state.server) return;
  const pages = pagesOf(state.server);
  const rebuilt = deck.setPages(pages, esc);
  const brand = brandHtml(state.server.hub.project), b = document.querySelector(".top .brand");
  if (b.innerHTML !== brand) b.innerHTML = brand;
  document.querySelector(".top .me").textContent = state.server.me.email || "";
  for (const p of deck.all()) p.view.render(state, rebuilt ? "server" : what);
  if (!started) { started = true; document.body.classList.add("ready"); }
  if (wanted && (deck.has(wanted) || !fromCache)) { deck.go(wanted, { push: false, smooth: false }); wanted = null; }
}

deck.init(document.getElementById("deck"), document.querySelector(".top .nav"));
sync.onStatus(({ offline }) => document.body.classList.toggle("offline", offline));
store.subscribe(draw);
draw(store.get(), "server"); // the last copy, at once
fromCache = false;
sync.start();                // then the fresh one, the outbox and the live channel
