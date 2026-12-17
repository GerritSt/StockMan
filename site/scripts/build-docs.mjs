// Renders the repo's shared docs into public/content/ for the hub (runs before every wrangler dev/deploy).
// A doc is shared when its front matter says `share: true`; it also gives `title` and `summary`.
// Nothing else in docs/ is published: working notes stay in the repo.
import { readFileSync, writeFileSync, mkdirSync, rmSync, readdirSync, statSync, existsSync } from "node:fs";
import { join, relative, basename, dirname, resolve } from "node:path";
import { marked } from "marked";
import "./build-tasks.mjs"; // the task files, bundled into the Worker

const root = resolve(import.meta.dirname, "../../docs"), out = resolve(import.meta.dirname, "../public/content");
const walk = d => !existsSync(d) ? [] : readdirSync(d).flatMap(f => { const p = join(d, f); return statSync(p).isDirectory() ? walk(p) : p.endsWith(".md") ? [p] : []; });
const front = s => { const m = s.match(/^---\n([\s\S]*?)\n---\n/); const meta = {}; if (m) for (const l of m[1].split("\n")) { const i = l.indexOf(":"); if (i > 0) meta[l.slice(0, i).trim()] = l.slice(i + 1).trim().replace(/^"(.*)"$/, "$1"); } return [meta, m ? s.slice(m[0].length) : s]; };
const GROUPS = { product: "Product", research: "Research", design: "Design", plans: "Plans", features: "Features", architecture: "Architecture", adr: "Decisions" };

const docs = walk(root).map(p => { const [meta, body] = front(readFileSync(p, "utf8")); return { p, meta, body }; }).filter(d => d.meta.share === "true");
const slugOf = new Map(docs.map(d => [resolve(d.p), basename(d.p, ".md")]));
rmSync(out, { recursive: true, force: true }); mkdirSync(out, { recursive: true });
const index = docs.map(({ p, meta, body }) => {
  const slug = basename(p, ".md"), group = GROUPS[relative(root, p).split("/")[0]] || "Notes";
  const renderer = new marked.Renderer();
  renderer.link = ({ href, text }) => {
    if (/^https?:/.test(href)) return `<a href="${href}" target="_blank" rel="noopener">${text}</a>`;
    const s = slugOf.get(resolve(dirname(p), href.split("#")[0]));
    return s ? `<a href="/docs/${s}">${text}</a>` : text; // links to unshared files become plain text
  };
  // The body goes into index.json too: the app loads every doc with /api/state and keeps them in the browser.
  const html = marked.parse(body, { renderer });
  writeFileSync(join(out, slug + ".html"), html);
  return { slug, title: meta.title || slug, summary: meta.summary || "", group, updated: meta.updated || "", html };
}).sort((a, b) => (b.updated || "").localeCompare(a.updated || ""));
writeFileSync(join(out, "index.json"), JSON.stringify(index, null, 1));
console.log(`docs: ${index.length} shared (${index.map(d => d.slug).join(", ")})`);
