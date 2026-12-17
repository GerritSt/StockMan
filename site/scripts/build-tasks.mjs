// Bundles the project's task files (../tasks/*.md) into src/generated/tasks.js for the Worker (run by build-docs.mjs).
// They are never copied into public/: the Worker decides who sees the list and who sees hours (src/routes/state.js).
import { readFileSync, writeFileSync, mkdirSync, existsSync, readdirSync } from "node:fs";
import { resolve, join } from "node:path";
import { parseTask } from "../src/work/tasks.js";

const dir = resolve(import.meta.dirname, "../../tasks"), out = resolve(import.meta.dirname, "../src/generated");
const files = existsSync(dir) ? readdirSync(dir).filter(f => f.endsWith(".md") && f.toLowerCase() !== "readme.md") : [];
const tasks = files.map(f => parseTask(readFileSync(join(dir, f), "utf8"), f)).filter(Boolean);
mkdirSync(out, { recursive: true });
writeFileSync(resolve(out, "tasks.js"), "// Generated from tasks/*.md by scripts/build-tasks.mjs. Do not edit.\nexport default " + JSON.stringify(tasks) + ";\n");
console.log(`tasks: ${tasks.length} (${files.length - tasks.length} skipped without front matter or title)`);
