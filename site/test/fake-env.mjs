// A stand-in for the Worker's bindings: D1 on Node's built-in SQLite, ASSETS reading public/.
import { DatabaseSync } from "node:sqlite";
import { readFileSync, existsSync } from "node:fs";
import { resolve } from "node:path";

const PUBLIC = resolve(import.meta.dirname, "../public");

export function d1() {
  const db = new DatabaseSync(":memory:");
  const stmt = (sql, args = []) => ({
    bind: (...a) => stmt(sql, a),
    run: async () => { db.prepare(sql).run(...args); return { success: true }; },
    all: async () => ({ results: db.prepare(sql).all(...args) }),
  });
  return { prepare: sql => stmt(sql) };
}

export function assets(overrides = {}) {
  return {
    fetch: async u => {
      const path = new URL(u).pathname === "/" ? "/index.html" : new URL(u).pathname;
      if (path in overrides) return new Response(JSON.stringify(overrides[path]));
      const file = resolve(PUBLIC, "." + path + (path.endsWith(".json") || path.endsWith(".html") ? "" : ".html"));
      return existsSync(file) ? new Response(readFileSync(file)) : new Response("not found", { status: 404 });
    },
  };
}

// LIVE: a stand-in Durable Object namespace that records the notes sent to open pages.
export function live() {
  const notes = [];
  return { notes, idFromName: n => n, get: () => ({ fetch: async (u, init) => { if (init) notes.push(JSON.parse(init.body)); return new Response("connected"); } }) };
}

export const env = (extra = {}) => ({ DB: d1(), ASSETS: assets(extra.assets), LIVE: live(), OWNERS: "owner@x.co", ...extra });
