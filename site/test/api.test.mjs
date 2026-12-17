import { test, beforeEach } from "node:test";
import assert from "node:assert/strict";
import { route } from "../src/worker.js";
import { resetKeyCache } from "../src/lib/access.js";
import { env as makeEnv } from "./fake-env.mjs";
import { assets } from "./fixtures.mjs";

const { subtle } = globalThis.crypto;
const kp = await subtle.generateKey({ name: "RSASSA-PKCS1-v1_5", modulusLength: 2048, publicExponent: new Uint8Array([1, 0, 1]), hash: "SHA-256" }, true, ["sign", "verify"]);
const pub = { ...(await subtle.exportKey("jwk", kp.publicKey)), kid: "k1" };
const b64u = b => Buffer.from(b).toString("base64url");
async function tok(claims) {
  const h = b64u(JSON.stringify({ alg: "RS256", kid: "k1" })), p = b64u(JSON.stringify(claims));
  return `${h}.${p}.${b64u(await subtle.sign("RSASSA-PKCS1-v1_5", kp.privateKey, new TextEncoder().encode(h + "." + p)))}`;
}
globalThis.fetch = async () => ({ json: async () => ({ keys: [pub] }) });
const claims = email => ({ aud: ["AUD"], iss: "https://team.example", exp: Date.now() / 1000 + 600, email });

let env;
beforeEach(() => { env = makeEnv({ ACCESS_TEAM: "team.example", ACCESS_AUD: "AUD", assets }); resetKeyCache(); });
const call = async (path, email, body) => {
  const headers = { "content-type": "application/json" };
  if (email) headers["cf-access-jwt-assertion"] = await tok(claims(email));
  const r = await route(new Request("https://hub.test" + path, { method: body ? "POST" : "GET", headers, body: body && JSON.stringify(body) }), env);
  return { status: r.status, body: r.headers.get("content-type")?.includes("json") ? await r.json() : await r.text() };
};

test("sign-in: no token, wrong audience, expired and tampered tokens are refused", async () => {
  assert.equal((await call("/api/state")).status, 401);
  for (const bad of [{ aud: ["X"] }, { exp: 1 }, { iss: "https://evil" }]) {
    const t = await tok({ ...claims("pat@partner.example"), ...bad });
    const r = await route(new Request("https://hub.test/api/state", { headers: { "cf-access-jwt-assertion": t } }), env);
    assert.equal(r.status, 401);
  }
  const s = await call("/api/state", "Pat@Partner.example");
  assert.equal(s.body.me.email, "pat@partner.example");
  assert.equal(s.body.me.owner, false);
  assert.ok(s.body.forms.vision.open);
  assert.ok(s.body.hub.project.name && s.body.hub.project.owner, "the header's project block comes from hub.json");
});

test("answers: saved under your email, unknown questions dropped, others hidden until you send", async () => {
  await call("/api/forms/vision/responses", "pat@partner.example", { id: "spoof", name: "Pat", answers: { goal: "Jobs", nope: "x" } });
  await call("/api/forms/vision/responses", "sam@partner.example", { name: "Sam", answers: { goal: "Mentors" } });
  let rows = (await call("/api/forms/vision/responses", "sam@partner.example")).body;
  const pat = rows.find(r => r.name === "Pat");
  assert.equal(pat.id, "pat@partner.example");
  assert.deepEqual(pat.answers, {}, "hidden before Sam sends");
  assert.equal(pat.answered, 1, "progress still shows");
  await call("/api/forms/vision/responses", "sam@partner.example", { name: "Sam", answers: { goal: "Mentors" }, finished: true });
  rows = (await call("/api/forms/vision/responses", "sam@partner.example")).body;
  assert.deepEqual(rows.find(r => r.name === "Pat").answers, { goal: "Jobs" });
  const owner = (await call("/api/forms/vision/responses", "owner@x.co")).body;
  assert.ok(owner.every(r => r.answered === Object.keys(r.answers).length), "owners see every answer");
});

test("sent time is kept from the first Send, not moved by later edits", async () => {
  await call("/api/forms/vision/responses", "pat@partner.example", { name: "Pat", answers: { goal: "a" }, finished: true });
  const first = (await call("/api/forms/vision/responses", "pat@partner.example")).body[0].sent;
  await new Promise(r => setTimeout(r, 5));
  await call("/api/forms/vision/responses", "pat@partner.example", { name: "Pat", answers: { goal: "b" }, finished: true });
  assert.equal((await call("/api/forms/vision/responses", "pat@partner.example")).body[0].sent, first);
});

test("state: one call with the hub, docs with bodies and each questionnaire with what you may see", async () => {
  const hub = async email => (await call("/api/state", email)).body.hub;
  assert.equal((await hub("pat@partner.example")).attention.length, 1);
  assert.equal((await hub("owner@x.co")).attention.length, 0);
  await call("/api/forms/vision/responses", "sam@partner.example", { name: "Sam", answers: { goal: "Mentors" } });
  await call("/api/forms/vision/responses", "pat@partner.example", { name: "Pat", answers: { goal: "a" }, finished: true });
  const s = (await call("/api/state", "pat@partner.example")).body;
  assert.equal(s.hub.attention.length, 0);
  assert.match(s.hub.latest[0].text, /Pat sent their answers/);
  assert.deepEqual(s.forms.vision.rows.find(r => r.name === "Sam").answers, { goal: "Mentors" }, "Pat sent, so Pat sees others");
  const sam = (await call("/api/state", "sam@partner.example")).body;
  assert.deepEqual(sam.forms.vision.rows.find(r => r.name === "Pat").answers, {}, "Sam has not sent yet");
  assert.ok(s.docs.length && s.docs.every(d => typeof d.html === "string"), "docs come with their bodies");
  assert.ok(s.hub.docs.every(d => !("html" in d)), "the hub's doc list stays small");
  assert.equal((await hub("owner@x.co")).attention[0].kind, "review");
});

test("live: every save sends a note to open pages, with no answers in it", async () => {
  await call("/api/forms/vision/responses", "pat@partner.example", { name: "Pat", answers: { goal: "secret" } });
  assert.deepEqual(env.LIVE.notes, [{ type: "changed", what: "answers", form: "vision" }]);
  assert.equal((await call("/api/live", "pat@partner.example")).status, 200, "the upgrade is passed to the live object");
  assert.equal((await call("/api/live")).status, 401, "not signed in: no live connection");
});

test("pages and CSV: form paths serve the questions page, others 404; CSV only for owners", async () => {
  assert.equal((await call("/vision", "pat@partner.example")).status, 200);
  assert.equal((await call("/docs/example", "pat@partner.example")).status, 200);
  assert.equal((await call("/docs", "pat@partner.example")).status, 200);
  assert.equal((await call("/nope", "pat@partner.example")).status, 404);
  assert.equal((await call("/api/forms/vision/export.csv", "pat@partner.example")).status, 403);
  assert.equal((await call("/api/forms/vision/export.csv", "owner@x.co")).status, 200);
});
