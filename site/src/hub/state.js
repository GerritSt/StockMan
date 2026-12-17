// The hub as one person sees it, worked out from hub.json and the live answers. Pure: no I/O, so it is tested directly.
//
// hub.attention items decide themselves whether they need this person now:
//   { kind: "form", form: "<slug>", ... }  a questionnaire. Team members see it until they have sent their answers.
//                                          Owners instead see "answers to read" once someone has sent answers after
//                                          `reviewed` (ISO time the owner last folded them in), and nothing before that.
//   { kind: "note", for?: [emails], until?: "YYYY-MM-DD", ... }  a manual item, for some people or everyone, until a date.
// A closed form (form.closed) never asks for attention. An empty list means the page shows no attention section.
import { questionsOf } from "../lib/content.js";

const total = form => questionsOf(form).length;

function formItem(item, form, rows, viewer) {
  if (!form || form.closed) return null;
  const team = rows.filter(r => (r.answered || r.finished) && r.id !== viewer.email).map(r => ({ name: r.name, answered: r.answered, finished: r.finished }));
  const base = { id: item.id || item.form, kind: "form", form: item.form, link: item.link || `/${item.form}`, total: total(form) };
  if (viewer.owner) {
    const fresh = rows.filter(r => r.sent && (!item.reviewed || r.sent > item.reviewed));
    if (!fresh.length) return null;
    return { ...base, kind: "review", title: `New answers to read: ${fresh.map(r => r.name).join(", ")}`,
      text: item.reviewText || "Read them and fold them into the project's docs.", button: "Read the answers", team };
  }
  const mine = rows.find(r => r.id === viewer.email);
  if (mine && mine.finished) return null;
  return { ...base, title: item.title, text: item.text, button: mine && mine.answered ? "Carry on answering" : item.button,
    mine: { answered: mine ? mine.answered : 0 }, team };
}

function noteItem(item, viewer, today) {
  if (item.for && !item.for.map(s => s.toLowerCase()).includes(viewer.email || "")) return null;
  if (item.until && today > item.until) return null;
  return { id: item.id || item.title, kind: "note", title: item.title, text: item.text, link: item.link || null, button: item.button || null };
}

// The project's name and words, with defaults so a half-filled hub.json still draws.
export const projectOf = h => ({ name: "Project", mark: "", tagline: "Development hub", owner: "the owner", footer: "", ...((h && h.project) || {}) });

export function buildHubState({ hub, forms, responses, docs, viewer, now = new Date() }) {
  const today = now.toISOString().slice(0, 10);
  const attention = (hub.attention || []).map(item =>
    (item.kind || "form") === "form" ? formItem(item, forms[item.form], responses[item.form] || [], viewer) : noteItem(item, viewer, today)
  ).filter(Boolean);

  // Latest: the written updates plus what happened live (someone sent their answers), newest first.
  const label = slug => ((hub.forms || []).find(f => f.slug === slug) || { title: "questions" }).title.toLowerCase();
  const events = Object.entries(responses).flatMap(([slug, rows]) => rows.filter(r => r.sent)
    .map(r => ({ date: r.sent, text: `${r.name} sent their answers to the ${label(slug)}.`, live: true })));
  const latest = [...(hub.updates || []), ...events].sort((a, b) => b.date.localeCompare(a.date)).slice(0, 6);

  const now_ = Math.max(0, (hub.stages || []).findIndex(s => s.status === "now"));
  return {
    viewer: { email: viewer.email, owner: viewer.owner },
    project: projectOf(hub), updated: hub.updated, hero: hub.hero, sections: hub.sections || {}, about: hub.about, purpose: hub.purpose,
    stages: hub.stages || [], stage: hub.stages && hub.stages[now_] ? { index: now_, name: hub.stages[now_].name } : null,
    next: hub.next || [], people: hub.people || [], latest, attention, docs: docs.slice(0, 4).map(({ html, ...d }) => d), docCount: docs.length,
    forms: (hub.forms || []).filter(f => forms[f.slug] && !forms[f.slug].closed),
  };
}
