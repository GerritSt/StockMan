// Read-only, platform-independent views and checks over the existing StockMan tasks.
import assert from 'node:assert/strict';
import {execFileSync} from 'node:child_process';
import {readFileSync, readdirSync} from 'node:fs';
import {resolve} from 'node:path';
import {fileURLToPath} from 'node:url';

const read = path => readFileSync(path, 'utf8').replaceAll('\r', '');
const git = (...args) => execFileSync('git', args, {encoding: 'utf8'}).replaceAll('\r', '').trimEnd();
const paths = (...args) => git(...args).split('\0').filter(Boolean);
const reference = 'refs/remotes/origin/development';
const taskFile = id => 'tasks/' + id + '.md';
const words = value => value === 'none' ? [] : value.split(/\s+/);
const reserved = /^(?:AGENTS\.md|CLAUDE\.md|CONTRIBUTING\.md|CONTEXT\.md|README\.md|handoff\.md|tools\/team(?:\.test)?\.mjs|tools\/check-project\.mjs|docs\/README\.md|docs\/development\/parallel-agents\.md|docs\/(?:adr|product|plans|architecture)\/.*|docs\/research\/README\.md|site\/.*|tasks\/.*|\.github\/.*|.*\/(?:pubspec\.(?:yaml|lock)|package(?:-lock)?\.json))$/i;

function parse(id, text) {
  const [, header, body] = text.match(/^---\n([\s\S]*?)\n---\n([\s\S]*)$/) ?? [];
  assert(header, 'Missing task header in ' + id);
  const fields = {};
  for (const line of header.split('\n')) {
    const m = line.match(/^([a-z_]+):\s*(.*)$/);
    if (m) {
      assert(!Object.hasOwn(fields,m[1]), 'Duplicate field in ' + id + ': ' + m[1]);
      fields[m[1]] = m[2].trim();
    }
  }
  return {...fields, id, header, body};
}

function stories() {
  return new Map([...read('docs/product/prd.md').matchAll(/^\| (P\d+) · .+$/gm)].map(m => [m[1],m[0]]));
}

export function assignments() {
  const tasks = readdirSync('tasks').filter(f => /^\d{4}-\d\d-\d\d-.*\.md$/.test(f))
    .map(file => parse(file.slice(0,-3), read('tasks/' + file)));
  const active = [], owners = new Map(), branches = new Set(), criteria = stories();
  assert(criteria.size, 'No trial stories found in the PRD');
  for (const t of tasks) {
    if (!['branch','story','owns','depends','contract'].some(key => Object.hasOwn(t,key))) continue;
    assert(/^(feature|fix|docs)\/team-[a-z0-9]+(-[a-z0-9]+)*$/.test(t.branch), 'Invalid team branch for ' + t.id);
    assert(!branches.has(t.branch), 'Reused team branch ' + t.branch);
    branches.add(t.branch);
    if (['done','dropped'].includes(t.status)) continue;
    for (const key of ['who','story','owns','contract','depends','outcome']) assert(t[key], t.id + ' needs ' + key);
    assert(criteria.has(t.story), t.id + ' needs a valid PRD story');
    if (t.status === 'todo') continue;
    assert(['in_progress','blocked'].includes(t.status), 'Invalid active status for ' + t.id);
    if (t.status === 'in_progress') {
      for (const dep of words(t.depends)) {
        assert(tasks.some(d => d.id === dep && d.status === 'done'), t.id + ' is waiting on ' + dep);
      }
    }
    const files = words(t.owns);
    assert(files.length, 'No files assigned to ' + t.id);
    for (const path of files) {
      assert(/^[\w-][\w./-]*$/.test(path) && path.split('/').every(part => part && !part.startsWith('.') && !part.endsWith('.')),
        'Use exact repository paths for ' + t.id + ': ' + path);
      assert(!reserved.test(path), 'Coordinator owns ' + path);
      const key = path.toLowerCase();
      assert(!owners.has(key), path + ' claimed by ' + owners.get(key) + ' and ' + t.id);
      owners.set(key,t.id);
    }
    active.push(t);
  }
  return active;
}

export function brief(id) {
  const active = assignments();
  const task = active.find(t => t.id === id);
  if (id) assert(task, 'No active assignment for ' + id);
  const vision = read('docs/product/vision.md');
  const start = read('handoff.md').split('## Start here')[1]?.split('\n## ')[0]?.trim();
  assert(start, 'Missing Start here in handoff.md');
  const experience = read('docs/plans/product-experience.md');
  const goal = experience.match(/^\*\*First goal .*$/m)?.[0];
  const demo = experience.match(/^\*\*Next demo\..*$/m)?.[0];
  assert(goal && demo, 'Check the goal and next demo in product-experience.md');
  const sha = git('rev-parse','HEAD');
  const at = 'https://github.com/GerritSt/StockMan/blob/' + sha + '/';
  const sources = ['AGENTS.md','handoff.md','docs/development/parallel-agents.md','docs/product/vision.md',
    'docs/plans/product-experience.md','CONTEXT.md','docs/product/prd.md','docs/adr/README.md','docs/architecture/overview.md'];
  if (task) sources.push(taskFile(task.id));
  const lines = [
    '# StockMan at ' + sha,
    sources.map(path => '- [' + path + '](' + at + path + ')').join('\n'),
    'Read AGENTS.md, handoff.md and docs/development/parallel-agents.md. Check this revision against development.',
    vision.split('## Who owns the record?')[0].split('\n# StockMan on the farm\n').at(-1).trim(),
    goal, demo, '## Current handoff', start, read('docs/adr/README.md').trim(),
    '## Assignments in this checkout. Confirm against origin/development.',
    ...active.map(t => [t.id,t.status,t.who,t.branch,t.owns].join(' | '))
  ];
  if (!active.length) lines.push('None. Existing tasks without a team assignment do not grant parallel ownership.');
  if (task) lines.push('## Your story', stories().get(task.story), read(taskFile(task.id)).trim());
  lines.push('Read CONTEXT.md, the full vision and product experience, relevant decisions, architecture and code. Explain the farm outcome, a failure to prevent, scope and proof before editing. Only the coordinator integrates.');
  // Point readers to the pinned sources instead of broken relative links.
  return lines.join('\n\n').replace(/\[([^\]]+)\]\((?!https?:)[^)]+\)/g, '$1');
}

// Compare with the published assignment, never the worker's own list of allowed paths.
export function verify(branch, ready = false) {
  assert(!git('status','--porcelain','--untracked-files=all'), 'Commit or isolate local changes before verification');
  const t = assignments().find(t => t.branch === branch);
  assert(t && t.status === 'in_progress', 'No in-progress assignment for ' + branch);
  const base = git('merge-base',reference,'HEAD');
  const file = taskFile(t.id);
  const published = parse(t.id,git('show',reference + ':' + file) + '\n');
  assert.equal(t.header,published.header,'Assignment changed. Reconcile with the coordinator.');
  const allowed = new Set([...words(published.owns),file]);
  const diff = (from,to) => paths('diff','--name-only','--no-renames','-z',from,to,'--');
  for (const path of diff(base,reference)) {
    if (allowed.has(path) || (reserved.test(path) && !path.startsWith('tasks/'))) {
      throw Error('Development changed ' + path + '. Re-read the brief and merge development before continuing.');
    }
  }
  for (const path of diff(base,'HEAD')) assert(allowed.has(path), 'Outside assignment: ' + path);
  assert(t.body.startsWith(published.body.trimEnd()), 'Preserve the issued task and append progress');
  const report = t.body.slice(published.body.trimEnd().length);
  for (const label of ready ? ['Understanding','Evidence','Next'] : ['Understanding']) {
    assert(report.split('\n').some(line => line.startsWith(label + ': ') && line.slice(label.length+1).trim()),
      'Append ' + label + ' to ' + file);
  }
  return t.id;
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  process.chdir(fileURLToPath(new URL('../',import.meta.url)));
  const [command = 'brief', id] = process.argv.slice(2);
  try {
    if (command === 'brief') console.log(brief(id));
    else if (command === 'check') console.log(assignments().length + ' active team assignments checked.');
    else if (command === 'verify' || command === 'ready') {
      const branch = git('branch','--show-current');
      assert(branch, 'Check out your assigned branch before verification.');
      console.log('Scope verified for ' + verify(branch, command === 'ready'));
    } else throw Error('Usage: node tools/team.mjs [brief [task-id] | check | verify | ready]');
  } catch (error) {
    console.error(error.message);
    process.exitCode = 1;
  }
}
