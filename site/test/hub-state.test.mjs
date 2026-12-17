import { test } from "node:test";
import assert from "node:assert/strict";
import { buildHubState } from "../src/hub/state.js";

const form = { sections: [{ questions: [{ id: "a" }, { id: "b" }] }] };
const hub = {
  updated: "2026-12-13", sections: {}, stages: [{ name: "Vision", status: "now" }, { name: "Design", status: "next" }],
  forms: [{ slug: "f", title: "Vision questions" }],
  updates: [{ date: "2026-12-12", text: "Hub online" }],
  attention: [{ kind: "form", form: "f", title: "Answer", text: "t", button: "Go" }],
};
const row = (id, name, answered, sent) => ({ id, email: id, name, answers: {}, answered, finished: !!sent, sent: sent || null });
const state = (rows, viewer, h = hub, forms = { f: form }) => buildHubState({ hub: h, forms, responses: { f: rows }, docs: [], viewer, now: new Date("2026-12-14T08:00:00Z") });
const pat = { email: "pat@partner.example", owner: false };
const owner = { email: "owner@x.co", owner: true };

test("a team member who has not sent answers is asked, with their progress", () => {
  const s = state([row("pat@partner.example", "Pat", 1)], pat);
  assert.equal(s.attention.length, 1);
  assert.equal(s.attention[0].mine.answered, 1);
  assert.equal(s.attention[0].button, "Carry on answering");
  assert.equal(s.attention[0].total, 2);
});

test("once you have sent your answers the item disappears", () => {
  assert.equal(state([row("pat@partner.example", "Pat", 2, "2026-12-13T10:00:00Z")], pat).attention.length, 0);
});

test("others who have not answered anything are not listed", () => {
  const s = state([row("a@x", "A", 0), row("b@x", "B", 3)], pat);
  assert.deepEqual(s.attention[0].team.map(t => t.name), ["B"]);
});

test("a closed form never asks for attention", () => {
  assert.equal(state([], pat, hub, { f: { ...form, closed: true } }).attention.length, 0);
});

test("owners see nothing until answers are sent, then a review item; `reviewed` clears it", () => {
  assert.equal(state([row("pat@partner.example", "Pat", 1)], owner).attention.length, 0);
  const sent = [row("pat@partner.example", "Pat", 2, "2026-12-13T10:00:00Z")];
  assert.equal(state(sent, owner).attention[0].kind, "review");
  const h = { ...hub, attention: [{ ...hub.attention[0], reviewed: "2026-12-13T12:00:00Z" }] };
  assert.equal(state(sent, owner, h).attention.length, 0);
});

test("notes respect `for` and `until`", () => {
  const h = { ...hub, attention: [{ kind: "note", title: "Call Gerrit", for: ["pat@partner.example"], until: "2026-12-20" }, { kind: "note", title: "Old", until: "2026-12-01" }] };
  assert.deepEqual(state([], pat, h).attention.map(a => a.title), ["Call Gerrit"]);
  assert.equal(state([], owner, h).attention.length, 0);
});

test("latest merges written updates with sent answers, newest first; the stage is the one marked now", () => {
  const s = state([row("pat@partner.example", "Pat", 2, "2026-12-13T10:00:00Z")], owner);
  assert.equal(s.latest[0].text, "Pat sent their answers to the vision questions.");
  assert.equal(s.latest[1].text, "Hub online");
  assert.deepEqual(s.stage, { index: 0, name: "Vision" });
});

test("the project block has defaults, and the owner's review text can be set per item", () => {
  assert.equal(state([], owner).project.name, "Project");
  const h = { ...hub, project: { name: "X app", owner: "Gerrit" }, attention: [{ ...hub.attention[0], reviewText: "Fold them in." }] };
  const s = state([row("pat@partner.example", "Pat", 2, "2026-12-13T10:00:00Z")], owner, h);
  assert.equal(s.project.name, "X app");
  assert.equal(s.attention[0].text, "Fold them in.");
});
