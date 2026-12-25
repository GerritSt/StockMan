import { test } from "node:test";
import assert from "node:assert/strict";
import { existsSync, readdirSync, readFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { missingTime, parseTask } from "../src/work/tasks.js";

// The project's own task files (not there while this is still the template).
const dir = resolve(import.meta.dirname, "../../tasks");
const files = existsSync(dir) ? readdirSync(dir).filter(f => f.endsWith(".md")) : [];

test("every done task has the time it really took", () => {
  const tasks = files.map(f => parseTask(readFileSync(join(dir, f), "utf8"), f)).filter(Boolean);
  assert.deepEqual(missingTime(tasks).map(t => t.id), [], "add `actual` (hours, start to finish) and `time: measured` or `estimated`");
});
