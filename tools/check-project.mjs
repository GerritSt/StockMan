// Local, dependency-free checks for the source files used by the project hub.
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import assert from 'node:assert/strict';
import { assignments } from './team.mjs';

process.chdir(resolve(import.meta.dirname, '..'));
const read = path => readFileSync(path, 'utf8').replaceAll('\r', '');
console.log(assignments().length + ' active team assignments checked.');
const hub = JSON.parse(read('site/public/hub.json'));
const phases = new Set(hub.stages.map(stage => stage.name));
const tasks = readdirSync('tasks').filter(p => /^\d{4}-\d\d-\d\d-.*\.md$/.test(p));
assert(tasks.length, 'No project tasks');
for (const name of tasks) {
  const head = read('tasks/' + name).split('\n---')[0];
  const field = key => head.match(new RegExp('^' + key + ': (.+)$', 'm'))?.[1].trim();
  assert(field('title') && field('who') && Number(field('estimate')) > 0, name);
  assert(phases.has(field('phase')), name + ' unknown phase');
  assert(['todo','in_progress','done','blocked','dropped'].includes(field('status')), name);
  if (field('status') === 'done') assert(field('done'), name + ' missing completion date');
}
const docs = readdirSync('docs', {recursive: true}).filter(p => p.endsWith('.md')).map(p => 'docs/' + p);
const slugs = new Set();
for (const path of ['README.md','AGENTS.md','CONTEXT.md','CONTRIBUTING.md','handoff.md',...tasks.map(name => 'tasks/' + name),'stockman/README.md',...docs]) {
  const body = read(path);
  for (const [,target] of body.matchAll(/\]\(([^)]+)\)/g)) {
    if (/^(https?:|#)/.test(target)) continue;
    assert(existsSync(resolve(dirname(path), target.split('#')[0])), path + ' broken link ' + target);
  }
  if (/^share: true$/m.test(body)) {
    const slug = path.split(/[\\/]/).pop();
    assert(!slugs.has(slug), 'Duplicate shared document ' + slug);
    slugs.add(slug);
    for (const key of ['title','summary','status','updated']) assert(body.includes('\n' + key + ': '), path);
  }
}
assert(slugs.has('vision.md') && slugs.has('prd.md'));
console.log(tasks.length + ' tasks, ' + docs.length + ' documents, ' + slugs.size + ' shared. Links and headers OK.');
