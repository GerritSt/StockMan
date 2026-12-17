// A questionnaire at /<slug>: every question on one page. Local first: what you type goes into the browser's copy
// at once (store.js drafts) and the outbox sends it (sync.js), so nothing waits for the network, and it is kept on
// this device until the server has it. What the page shows depends on where you stand:
//   not sent yet  → your answers, and a Send button at the end
//   sent          → a thank-you; others' answers appear quietly under yours (a bonus, not the point)
//   owner         → others' answers show as they come in (the server lets owners see them)
//   form closed   → read-only, no Send
// Others' answers arrive live: when anyone saves, the server says so and the stored state is pulled again.
// Signed-in people are their email; without sign-in (local dev) a name picks up that person's earlier answers.
import { esc, $$, avatar } from "../lib/dom.js";
import { titleOf } from "../lib/project.js";
import * as store from "../store.js";
import * as sync from "../sync.js";

const SKELETON = id => `<div class="page">
  <div class="qhead"><div class="txt"><h1 data-el="heading"></h1><p data-el="intro"></p><div class="as" data-el="as"></div></div></div>
  <div class="card hide" data-el="who">
    <h3>Who's answering?</h3>
    <p class="sec-intro" data-el="howSave">Your answers save as you go, so you can stop and come back on any device by using the same name.</p>
    <div class="row">
      <div><label class="f" for="${id}-name">Your name</label><input class="t" id="${id}-name" data-el="name" autocomplete="name" placeholder="e.g. Thandi Mokoena"></div>
      <div><label class="f" for="${id}-role">Your role (optional)</label><input class="t" id="${id}-role" data-el="role" placeholder="e.g. Founder"></div>
      <div style="flex:none"><button class="btn" data-el="setName" disabled>Save</button></div>
    </div>
  </div>
  <div class="note" data-el="status"></div>
  <div data-el="list"></div>
  <div class="card center" data-el="end">
    <h2 style="font-size:24px">That's all the questions</h2>
    <p class="sec-intro" data-el="endText"></p>
    <div class="acts"><button class="btn" data-el="finish">Send my answers</button></div>
  </div>
</div>
<footer class="qfoot"><div class="bar"><i data-el="prog"></i></div><div class="in"><span class="saved" data-el="saved">Answers save as you go</span><span class="count" data-el="count"></span></div></footer>`;

export function questionsView(slug) {
  const KEY = "answers:" + slug, PATH = `/api/forms/${slug}/responses`;
  let el, q = {}, entry = null, viewer = { email: null, owner: false }, project = {}, questions = [], rows = [], me = null, formKey = "";
  const owner = () => project.owner || "the team";
  const answered = () => questions.filter(x => (me.answers[x.id] || "").trim()).length;

  // ---- who is answering: your unsent draft, else the server's row, else a guess from your email ----
  function whoAmI() {
    const draft = store.get().drafts[slug];
    const row = viewer.email && rows.find(r => r.id === viewer.email);
    if (draft && (sync.pending(KEY) || !row) && (!viewer.email || draft.email === viewer.email)) return { ...draft, answers: { ...draft.answers } };
    if (row) return { id: row.id, email: row.id, name: row.name, role: row.role, answers: { ...row.answers }, finished: row.finished };
    if (viewer.email) {
      const l = viewer.email.split("@")[0].split(/[._-]/)[0];
      return { id: viewer.email, email: viewer.email, name: l.charAt(0).toUpperCase() + l.slice(1), role: "", answers: {}, finished: false, guessed: true };
    }
    return draft || { id: ("c" + Date.now().toString(36) + Math.random().toString(36).slice(2, 10)).toLowerCase(), name: "", role: "", answers: {}, finished: false };
  }

  // A change: into the store at once, and into the outbox once we know who you are.
  function commit() {
    store.setDraft(slug, me);
    if (me.name && entry.open) sync.send(KEY, PATH, { id: me.id, name: me.name, role: me.role, answers: me.answers, finished: me.finished });
  }

  function showAs() {
    q.as.innerHTML = me.name ? `Answering as <b>${esc(me.name)}</b>${me.role ? " · " + esc(me.role) : ""}${entry.open ? ' · <a data-el="chName" href="#change">change</a>' : ""}` : "";
    const ch = q.as.querySelector("[data-el=chName]");
    if (ch) ch.onclick = e => { e.preventDefault(); askName(); };
  }
  function askName() {
    q.name.value = me.name || ""; q.role.value = me.role || ""; canSet();
    q.who.classList.remove("hide"); q.name.focus({ preventScroll: true });
  }
  const canSet = () => (q.setName.disabled = q.name.value.trim().length < 2);

  // ---- the questions ----
  function drawList() {
    const form = entry.form, ro = entry.open ? "" : " disabled";
    let h = "";
    form.sections.forEach((s, i) => {
      h += `<div class="sec-h"><div class="badge">${i + 1}</div><div><h2>${esc(s.title)}</h2>${s.intro ? `<div class="sec-intro">${esc(s.intro)}</div>` : ""}</div></div>`;
      if (s.quote) h += `<div class="goal">${esc(s.quote)}</div>`;
      s.questions.forEach(x => {
        h += `<div class="card q"><h3><span class="n">${esc(x.n)}</span><span>${esc(x.text)}</span></h3>` +
          (x.hint ? `<p class="hint">${esc(x.hint)}</p>` : "") +
          (x.leaning ? `<div class="lean"><b>Our leaning</b><span>${esc(x.leaning)}</span></div>` : "") +
          (x.chips && entry.open ? `<div class="chips">${x.chips.map(c => `<button class="chip" data-q="${esc(x.id)}">${esc(c)}</button>`).join("")}</div>` : "") +
          `<div class="mine"><span class="me-av"></span><textarea data-q="${esc(x.id)}"${ro} placeholder="Your answer… a few words or 'not sure yet' is fine"></textarea></div>` +
          `<div class="others" data-q="${esc(x.id)}"></div></div>`;
      });
    });
    q.list.innerHTML = h;
    $$("textarea", q.list).forEach(t => {
      t.value = me.answers[t.dataset.q] || "";
      t.oninput = () => { me.answers[t.dataset.q] = t.value; markChips(); count(); commit(); };
    });
    $$(".chip", q.list).forEach(c => (c.onclick = () => toggleChip(c)));
    markChips(); paintAvatars(); count();
  }
  const paintAvatars = () => $$(".me-av", q.list).forEach(s => (s.outerHTML = avatar(me.name || "?", "qav me-av")));

  // Chips put tags on the answer's first line ("Jobs created · Funding raised"); the rest of the text is kept.
  function toggleChip(c) {
    const t = q.list.querySelector(`textarea[data-q="${CSS.escape(c.dataset.q)}"]`), all = (questions.find(x => x.id === c.dataset.q) || {}).chips || [];
    const lines = t.value.split("\n");
    let tags = lines[0].split(/\s*·\s*/).filter(Boolean);
    if (!tags.every(x => all.includes(x))) { tags = []; lines.unshift(""); }
    const i = tags.indexOf(c.textContent);
    i >= 0 ? tags.splice(i, 1) : tags.push(c.textContent);
    lines[0] = tags.join(" · ");
    t.value = lines.join("\n").replace(/^\n/, "");
    t.oninput();
  }
  const markChips = () => $$(".chip", q.list).forEach(c => c.classList.toggle("on", (me.answers[c.dataset.q] || "").split("\n")[0].split(/\s*·\s*/).includes(c.textContent)));
  function count() { const a = answered(); q.count.textContent = `${a} of ${questions.length} answered`; q.prog.style.width = Math.max(3, (a / (questions.length || 1)) * 100) + "%"; }

  // ---- where you stand: status line, the end card and others' answers ----
  function paintState() {
    const others = rows.filter(r => r.name && r.id !== me.id), visible = viewer.owner || me.finished;
    q.end.classList.toggle("hide", !entry.open || me.finished);
    q.status.innerHTML = !entry.open ? "<b>This questionnaire is closed.</b> Thank you for your answers."
      : me.finished ? `<b>Thank you, your answers are with ${esc(owner())}.</b> You can keep changing them here; they save as you type.`
      : viewer.owner ? "<b>You see everyone's answers as they come in.</b>" : "";
    $$(".others", q.list).forEach(d => {
      const id = d.dataset.q, list = visible ? others.filter(r => (r.answers[id] || "").trim()) : [];
      const html = list.map(r => `<div class="p">${avatar(r.name, "qav")}<div><small>${esc(r.name)}${r.role ? " · " + esc(r.role) : ""}</small>${esc(r.answers[id])}</div></div>`).join("");
      if (d.innerHTML !== html) d.innerHTML = html;
    });
  }

  // Your own answers changed elsewhere (another device): take them, but never under the cursor.
  function adopt(next) {
    me = next;
    $$("textarea", q.list).forEach(t => { if (t !== document.activeElement && t.value !== (me.answers[t.dataset.q] || "")) t.value = me.answers[t.dataset.q] || ""; });
    if (!q.who.contains(document.activeElement) && me.name && !me.guessed) q.who.classList.add("hide");
    showAs(); paintAvatars(); markChips(); count();
  }

  function start() {
    const form = entry.form;
    questions = []; let n = 0;
    form.sections.forEach((s, i) => s.questions.forEach(x => { x.sec = i; x.n = x.label || String(++n); questions.push(x); }));
    q.heading.textContent = form.welcome.heading; q.intro.textContent = form.welcome.text;
    q.endText.textContent = `When you're happy with your answers, send them to ${owner()}. You can still change them afterwards.`;
    if (viewer.email) q.howSave.textContent = `You're signed in as ${viewer.email}, so your answers are linked to that email.`;
    me = whoAmI();
    showAs(); if (entry.open && (!me.name || me.guessed)) askName();
    drawList(); paintState();
  }

  return {
    mount(e) {
      el = e; el.classList.add("qpane"); el.innerHTML = SKELETON(slug);
      el.querySelectorAll("[data-el]").forEach(x => (q[x.dataset.el] = x));
      q.name.oninput = canSet;
      q.setName.onclick = () => {
        const n = q.name.value.trim();
        const match = !me.email && rows.find(r => r.name.toLowerCase() === n.toLowerCase());
        if (match) { Object.assign(me, { id: match.id, answers: { ...match.answers }, finished: match.finished, role: me.role || match.role }); drawList(); }
        Object.assign(me, { guessed: false, name: n, role: q.role.value.trim() });
        q.who.classList.add("hide"); showAs(); paintAvatars(); commit(); paintState();
      };
      q.finish.onclick = () => {
        if (!me.name) { askName(); el.scrollTo({ top: 0, behavior: "smooth" }); return; }
        me.finished = true; commit(); paintState(); el.scrollTo({ top: 0, behavior: "smooth" });
      };
      sync.onStatus(({ pending, offline }) => {
        const mine = sync.pending(KEY);
        q.saved.textContent = mine ? (offline ? "Saved on this device; it sends when you're back online" : "Saving…") : me && me.name ? "✓ Saved" : "Answers save as you go";
        q.saved.className = "saved" + (!mine && me && me.name ? " ok" : "");
      });
    },
    render(state, what) {
      if (what === "draft:" + slug) return; // our own change: already on screen
      if (what && what !== "server") return;
      const s = state.server;
      entry = s.forms[slug]; viewer = s.me; rows = entry.rows; project = s.hub.project;
      const fk = JSON.stringify([entry.form, entry.open, viewer.email, project.owner]);
      if (fk !== formKey) { formKey = fk; start(); return; }
      const next = whoAmI();
      if (JSON.stringify(next) !== JSON.stringify(me)) adopt(next);
      paintState();
    },
    path: () => "/" + slug,
    title: () => titleOf(entry ? entry.form.title : "Questionnaire", project),
  };
}
