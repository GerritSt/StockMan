import { test } from "node:test";
import assert from "node:assert/strict";
import { missingTime, parseTask, tokensOf, workFor } from "../src/work/tasks.js";
import { route } from "../src/worker.js";
import { resetKeyCache } from "../src/lib/access.js";
import { env as makeEnv } from "./fake-env.mjs";
import { assets } from "./fixtures.mjs";

const file = (meta, body = "What is wanted.") => `---\n${Object.entries(meta).map(([k, v]) => `${k}: ${v}`).join("\n")}\n---\n${body}\n`;
const T = [
  parseTask(file({ title: "Hub online", status: "done", phase: "Vision", who: "Gerrit and Claude", estimate: 2, actual: 3, confirmed: "yes", done: "2026-12-12" }), "2026-12-11-hub.md"),
  parseTask(file({ title: "Old idea", status: "done", phase: "Vision", estimate: 1, done: "2026-12-10" }), "2026-12-09-old.md"),
  parseTask(file({ title: "Vision doc", status: "in_progress", phase: "Vision", estimate: 4, spent: 1, tokens: "1.2M" }), "2026-12-12-vision.md"),
  parseTask(file({ title: "Mock-up", status: "todo", phase: "Design", estimate: 6 }), "2026-12-13-mockup.md"),
  parseTask(file({ title: "BRD", status: "todo", phase: "Vision", estimate: 3 }), "2026-12-13-brd.md"),
  parseTask(file({ title: "Waiting on Ivan", status: "blocked", phase: "Vision" }), "2026-12-13-wait.md"),
  parseTask(file({ title: "Dropped", status: "dropped", phase: "Vision", spent: 5 }), "2026-12-13-drop.md"),
  parseTask(file({ title: "Recorded", status: "done", phase: "Design", estimate: 2, actual: 2.5, done: "2026-12-11" }), "2026-12-10-rec.md"),
];
const stages = [{ name: "Vision" }, { name: "Design" }];

test("a task file parses: front matter, body, id and created from the file name, tokens like 1.2M", () => {
  const t = T[2];
  assert.equal(t.id, "2026-12-12-vision");
  assert.equal(t.created, "2026-12-12");
  assert.equal(t.tokens, 1200000);
  assert.equal(t.body, "What is wanted.");
  assert.equal(T[0].who, "Gerrit and Claude");
  assert.equal(parseTask("no front matter"), null);
  assert.equal(parseTask(file({ status: "todo" })), null, "no title: skipped, never guessed");
  assert.equal(tokensOf("250k"), 250000);
  assert.equal(parseTask(file({ title: "x", status: "todo            # todo | done" })).status, "todo", "a trailing # comment is ignored");
  assert.equal(parseTask(file({ title: "x", status: "doing" })).status, "in_progress");
  assert.equal(parseTask(file({ title: "x", time: "measured" })).time, "measured");
  assert.equal(parseTask(file({ title: "x", time: "a guess" })).time, "", "only measured or estimated");
});

test("next: `order` sets the order within a phase; without it, by due date, then created, then file name", () => {
  const n = [
    parseTask(file({ title: "Third", status: "todo", phase: "Vision" }), "2026-12-13-a.md"),
    parseTask(file({ title: "Second", status: "todo", phase: "Vision", order: 2 }), "2026-12-13-b.md"),
    parseTask(file({ title: "First", status: "todo", phase: "Vision", order: 1 }), "2026-12-13-c.md"),
    parseTask(file({ title: "Design", status: "todo", phase: "Design", order: 1 }), "2026-12-13-d.md"),
  ];
  assert.deepEqual(workFor(n, stages).next.map(t => t.title), ["First", "Second", "Third", "Design"]);
});

test("work: now (blocked last), next in stage order, done newest first; dropped left out", () => {
  const w = workFor(T, stages);
  assert.deepEqual(w.now.map(t => t.title), ["Vision doc", "Waiting on Ivan"]);
  assert.deepEqual(w.next.map(t => t.title), ["BRD", "Mock-up"]);
  assert.deepEqual(w.done.map(t => t.title), ["Hub online", "Recorded", "Old idea"]);
  assert.deepEqual(w.byPhase, [{ phase: "Vision", done: 2, total: 5, work: 4, review: 0 }, { phase: "Design", done: 1, total: 2, work: 2.5, review: 0 }]);
});

test("the estimate never stands in for the time a done task took; only confirmed tasks count for estimate against actual", () => {
  const w = workFor(T, stages);
  const by = Object.fromEntries(w.done.map(t => [t.title, t]));
  assert.deepEqual([by["Hub online"].hours, by["Hub online"].basis], [3, "confirmed"]);
  assert.deepEqual([by["Old idea"].hours, by["Old idea"].basis], [0, "none"]);
  assert.deepEqual(missingTime(T).map(t => t.title), ["Old idea"]);
  assert.deepEqual([by["Recorded"].hours, by["Recorded"].basis], [2.5, "recorded"]);
  assert.equal(T[2].actual, 1, "spent is read as the actual");
  const t = w.totals;
  assert.equal(t.spent, 3 + 2.5 + 1);
  assert.equal(t.unconfirmed, 2.5);
  assert.equal(t.toConfirm, 1);
  assert.equal(t.noTime, 1);
  assert.equal(t.noEstimate, 1);
  assert.equal(t.left, 3 + 3 + 6);
  assert.deepEqual(t.accuracy, { estimate: 2, actual: 3, tasks: 1 });
});

test("the owner's review time is kept apart from the work, counted in the total and hidden without numbers", () => {
  const n = [
    parseTask(file({ title: "Round 1", status: "done", phase: "Design", estimate: 2, actual: 0.5, review: 1.5, confirmed: "yes" }), "2026-12-13-a.md"),
    parseTask(file({ title: "Round 2", status: "in_progress", phase: "Design", estimate: 3, actual: 1, review: 0.5 }), "2026-12-14-b.md"),
  ];
  const w = workFor(n, stages), t = w.totals;
  assert.deepEqual([t.work, t.review, t.spent], [1.5, 2, 3.5]);
  assert.equal(t.left, 2, "review time does not use up the estimate");
  assert.deepEqual(t.accuracy, { estimate: 2, actual: 0.5, tasks: 1 });
  assert.deepEqual(w.byPhase, [{ phase: "Design", done: 1, total: 2, work: 1.5, review: 2 }]);
  const plain = workFor(n, stages, { numbers: false });
  assert.deepEqual(plain.byPhase, [{ phase: "Design", done: 1, total: 2 }]);
  assert.ok(!("review" in plain.done[0]) && !("review" in plain.now[0]));
});

test("every done task is in the list, however many there are", () => {
  const many = Array.from({ length: 45 }, (_, i) => parseTask(file({ title: `T${i}`, status: "done", phase: "Design", estimate: 1 }), "2026-12-13-t.md"));
  assert.equal(workFor(many, stages).done.length, 45);
});

test("without numbers, hours, estimates and tokens are stripped", () => {
  const w = workFor(T, stages, { numbers: false });
  assert.equal(w.totals, null);
  for (const t of [...w.now, ...w.next, ...w.done]) for (const k of ["estimate", "actual", "time", "review", "confirmed", "hours", "basis", "tokens"]) assert.ok(!(k in t), k);
});

test("/api/state: everyone gets the list, hours only for owners and WORK_VIEWERS; switches WORK_LIST and WORK_NUMBERS", async () => {
  const { subtle } = globalThis.crypto;
  const kp = await subtle.generateKey({ name: "RSASSA-PKCS1-v1_5", modulusLength: 2048, publicExponent: new Uint8Array([1, 0, 1]), hash: "SHA-256" }, true, ["sign", "verify"]);
  const pub = { ...(await subtle.exportKey("jwk", kp.publicKey)), kid: "w1" };
  const b64u = b => Buffer.from(b).toString("base64url");
  const tok = async email => { const hd = b64u(JSON.stringify({ alg: "RS256", kid: "w1" })), p = b64u(JSON.stringify({ aud: ["AUD"], iss: "https://team.example", exp: Date.now() / 1000 + 600, email })); return `${hd}.${p}.${b64u(await subtle.sign("RSASSA-PKCS1-v1_5", kp.privateKey, new TextEncoder().encode(hd + "." + p)))}`; };
  globalThis.fetch = async () => ({ json: async () => ({ keys: [pub] }) });
  const get = async (extra, email) => { resetKeyCache(); const r = await route(new Request("https://hub.test/api/state", { headers: { "cf-access-jwt-assertion": await tok(email) } }), makeEnv({ ACCESS_TEAM: "team.example", ACCESS_AUD: "AUD", assets, TASKS: T, ...extra })); return r.json(); };
  let s = await get({}, "pat@partner.example");
  assert.equal(s.me.worker, false);
  assert.equal(s.work.numbers, false);
  assert.ok(!("hours" in s.work.done[0]) && !("estimate" in s.work.done[0]));
  assert.equal((await get({}, "owner@x.co")).work.totals.spent, 6.5);
  assert.equal((await get({ WORK_VIEWERS: "pat@partner.example" }, "pat@partner.example")).work.numbers, true);
  assert.equal((await get({ WORK_NUMBERS: "everyone" }, "pat@partner.example")).work.numbers, true);
  assert.equal((await get({ WORK_LIST: "viewers" }, "pat@partner.example")).work, undefined);
  assert.ok((await get({ WORK_LIST: "viewers" }, "owner@x.co")).work);
});
