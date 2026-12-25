// Only "claim" publishes a new remote branch. Board reads Git, never chat history.
import {release,releaseFile} from './release.mjs';
import {randomUUID} from 'node:crypto';
import assert from 'node:assert/strict';
import {execFileSync} from 'node:child_process';
import {readFileSync, readdirSync, mkdtempSync, rmSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {dirname, join, resolve} from 'node:path';
import {fileURLToPath} from 'node:url';

const read = path => readFileSync(path, 'utf8').replaceAll('\r', '');
const git = (...args) => execFileSync('git', args, {encoding: 'utf8'}).replaceAll('\r', '').trimEnd();
const paths = (...args) => git(...args).split('\0').filter(Boolean);
const configPath = 'tools/team.json';
const config = JSON.parse(readFileSync(new URL('./team.json',import.meta.url),'utf8'));
// Finished app code gathers on one build branch until the owner lets it into development.
const line = config.buildBranch || 'development';
const lineName = line === 'development' ? 'Development' : line;
const reference = 'refs/remotes/origin/' + line;
const taskFile = id => 'tasks/' + id + '.md';
const slug = id => id.replace(/^\d{4}-\d\d-\d\d-/,'');
const words = value => value === 'none' ? [] : value.split(/\s+/);
const reserved = /^(?:AGENTS\.md|CLAUDE\.md|CONTRIBUTING\.md|CONTEXT\.md|README\.md|handoff\.md|tools\/team(?:\.test)?\.mjs|tools\/team\.json|tools\/check-project\.mjs|docs\/README\.md|docs\/development\/(?:parallel-agents|code-design-template)\.md|docs\/(?:adr|product|plans|architecture)\/.*|docs\/research\/README\.md|site\/.*|tasks\/.*|\.github\/.*)$/i;
const listed = (list = []) => p => list.some(x => x.endsWith('/') ? p.toLowerCase().startsWith(x.toLowerCase()) : p.toLowerCase() === x.toLowerCase());
// Living docs change with the code, so a task may own the listed architecture pages.
const living = listed(config.living);
const shared = p => reserved.test(p) && !(living(p) && /^docs\/architecture\//i.test(p));
// Dependencies, schema and migrations: a task may own one only when the code design names it.
const listedProtected = listed(config.protected);
const guarded = p => listedProtected(p) || /(?:^|\/)(?:package(?:-lock)?\.json|pnpm-lock\.yaml|yarn\.lock|pubspec\.(?:lock|yaml)|pyproject\.toml|uv\.lock|poetry\.lock|requirements[\w.-]*\.txt|Cargo\.(?:toml|lock)|go\.(?:mod|sum))$/i.test(p);
const mentions = (doc,path) => !!doc && doc.split(/[\s`'"()<>\[\],;|]+/).some(w => w.replace(/[.:]+$/,'') === path);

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

function at(rev,path) {
  return git('show',rev + ':' + path) + '\n';
}
function stories(rev) {
  const file = 'docs/product/prd.md';
  return new Map([...(rev ? at(rev,file) : read(file)).matchAll(/^\| (P\d+) · .+$/gm)].map(m => [m[1],m[0]]));
}

const completed = t => ['done','dropped'].includes(t.status);
const isTeam = t => ['branch','story','owns','depends','contract'].some(key => Object.hasOwn(t,key));
const pending = (t,tasks) => words(t.depends).filter(id => !tasks.some(d => d.id === id && d.status === 'done'));

// One batch process keeps board refreshes cheap even with a long task history.
function readTasks(rev,files) {
  if (!rev) return files.map(f => read('tasks/' + f));
  const data = execFileSync('git',['cat-file','--batch'],{
    input: files.map(f => rev + ':tasks/' + f + '\n').join(''), maxBuffer: 16*1024*1024
  });
  let offset = 0;
  return files.map(file => {
    const end = data.indexOf(10,offset);
    const header = data.toString('ascii',offset,end).match(/ blob (\d+)$/);
    assert(header,'Missing task blob ' + file);
    offset = end + 1 + Number(header[1]) + 1;
    return data.toString('utf8',end+1,offset-1).replaceAll('\r','');
  });
}

function plan(rev) {
  const files = rev ? git('ls-tree','--name-only',rev + ':tasks').split('\n') : readdirSync('tasks');
  const names = files.filter(f => /^\d{4}-\d\d-\d\d-.*\.md$/.test(f));
  const tasks = readTasks(rev,names).map((text,i) => parse(names[i].slice(0,-3),text));
  const milestone = release(tasks,rev,config,parse);
  const active = [], owners = new Map(), branches = new Set(), criteria = stories(rev);
  const designs = new Set([...tasks.map(t => t.design),milestone.codeDesign].map(p => p?.toLowerCase()));
  assert(criteria.size, 'No trial stories found in the PRD');
  for (const t of tasks.filter(isTeam)) {
    assert(/^(feature|fix|docs)\/team-[a-z0-9]+(-[a-z0-9]+)*$/.test(t.branch), 'Invalid team branch for ' + t.id);
    assert(!branches.has(t.branch), 'Reused team branch ' + t.branch);
    branches.add(t.branch);
    if (completed(t)) continue;
    for (const key of ['who','story','owns','contract','depends','outcome','design','acceptance']) assert(t[key], t.id + ' needs ' + key);
    assert(criteria.has(t.story), t.id + ' needs a valid PRD story');
    assert(/^docs\/[\w/-]+\.md$/.test(t.design),'Use a repository design path');
    if (rev) at(rev,t.design); else read(t.design);
    assert(['todo','blocked'].includes(t.status),'Use todo or blocked for open work: ' + t.id);
    for (const dep of words(t.depends)) assert(tasks.some(d => d.id === dep), 'Unknown dependency ' + dep);
    const files = words(t.owns);
    assert(files.length, 'No files assigned to ' + t.id);
    for (const path of files) {
      assert(/^[\w-][\w./-]*$/.test(path) && path.split('/').every(part => part && !part.startsWith('.') && !part.endsWith('.')),
        'Use exact repository paths for ' + t.id + ': ' + path);
      assert(!releaseFile(path) && !shared(path) && !designs.has(path.toLowerCase()), 'Shared file requires separate design work: ' + path);
      if (guarded(path) && milestone.gate(t) !== 'DEFERRED') assert(mentions(milestone.code,path),'Name this protected file in the code design first: ' + path);
      if (milestone.gate(t) === 'DEFERRED' || pending(t,tasks).length) continue;
      const key = path.toLowerCase();
      assert(!owners.has(key), path + ' claimed by ' + owners.get(key) + ' and ' + t.id);
      owners.set(key,t.id);
    }
    active.push(t);
  }
  const seen = new Set();
  function visit(t,chain) {
    if (!t || seen.has(t.id)) return;
    assert(!chain.includes(t.id),'Dependency cycle at ' + t.id);
    for (const id of words(t.depends)) visit(active.find(d => d.id === id),[...chain,t.id]);
    seen.add(t.id);
  }
  for (const t of active) visit(t,[]);
  return {tasks,milestone,active:active.sort((a,b) => (Number(a.order)||999)-(Number(b.order)||999) || a.id.localeCompare(b.id))};
}

export function assignments() { return plan().active; }

function snapshot() {
  const patterns = [...new Set([line,'development']),'feature/team-*','fix/team-*','docs/team-*','docs/design-*','design/*','test/*'];
  git('fetch','--no-tags','--quiet','origin', ...patterns.map(p => 'refs/heads/' + p + ':refs/remotes/origin/' + p));
  const rev = git('rev-parse',reference);
  assert.equal(at(rev,configPath).trim(),read(configPath).trim(),'Refresh the project configuration from ' + line + '.');
  const {tasks,active,milestone} = plan(rev);
  const refs = new Map(git('for-each-ref','--format=%(refname:strip=3) %(objectname)','refs/remotes/origin')
    .split('\n').map(line => line.split(' ')));
  const rows = active.map(t => {
    const tip = refs.get(t.branch);
    const waiting = pending(t,tasks);
    let state = milestone.gate(t) || (t.status === 'blocked' ? 'BLOCKED' :
      waiting.length ? 'WAITING' : tip ? 'BUSY' : 'AVAILABLE');
    let detail = state === 'STALE' ? 'Task or design differs from the approved plan. Needs a change request.' : waiting.join(' ');
    if (tip) {
      const entry = at(tip,taskFile(t.id));
      const update = entry.split('\n').filter(s => /^(Progress|Blocked|Next|Evidence): .+/.test(s)).at(-1);
      const owner = git('log','-1','--format=%s','--grep=^Claim ' + t.id + ' by ',tip);
      if (state === 'BUSY' && update?.startsWith('Blocked:')) state = 'BLOCKED';
      if (state === 'BUSY' && parse(t.id,entry).status === 'done') state = 'CHECK CI';
      detail = [owner,git('log','-1','--format=%h %cI %s',tip),update].filter(Boolean).join(' | ');
    }
    return {t,state,detail};
  });
  return {rev,refs,tasks,rows,milestone};
}

export function board() {
  const {rev,tasks,refs,rows,milestone} = snapshot();
  const lines = [lineName + ' ' + rev + ' | pushed checkpoints only'];
  lines.push(...milestone.lines);
  for (const {state,t,detail} of rows)
    lines.push([state,t.id,t.story,t.title,t.branch,detail].filter(Boolean).join(' | '));
  for (const [branch,tip] of refs) {
    if (/^(?:docs\/design-|design\/)/.test(branch) && git('rev-list','-1',tip,'--not',rev))
      lines.push('DESIGN BRANCH | ' + branch + ' | ' + git('log','-1','--format=%h %cI %s',tip));
  }
  if (!rows.some(row => row.state === 'AVAILABLE')) lines.push('No approved unclaimed task. Follow the release stop rule.');
  const legacy = tasks.filter(t => !isTeam(t) && ['blocked','in_progress'].includes(t.status));
  if (legacy.length) lines.push('Other open records (check for overlap, no live claim implied):',
    ...legacy.map(t => [t.status,t.id,t.title].join(' | ')));
  lines.push('Recently completed on ' + line + ':');
  for (const t of tasks.filter(t => t.status === 'done').sort((a,b) => (b.done||'').localeCompare(a.done||'')).slice(0,12))
    lines.push([t.done,t.id,t.title].join(' | '));
  lines.push('Latest integrated changes:',git('log','-5','--format=%h %s',rev));
  return lines.join('\n');
}

// Both contenders create different children of the same development snapshot.
// A normal non-forced push can create the branch once. The other push diverges.
export function claim(label,id) {
  assert(/^[a-z][a-z0-9-]{1,29}$/.test(label || ''),'Supply a short public role label');
  const {rev,rows} = snapshot();
  const row = rows.find(r => r.state === 'AVAILABLE' && (!id || r.t.id === id));
  assert(row,'No matching approved unclaimed task. Refresh board.');
  const t = row.t;
  const title = 'Claim ' + t.id + ' by ' + label + '-' + randomUUID().slice(0,8);
  const marker = git('commit-tree',rev+'^{tree}','-p',rev,'-m',title);
  const ref = 'refs/heads/' + t.branch;
  try {
    git('push','--porcelain','origin',marker + ':' + ref);
  } catch {
    throw Error('Claim not confirmed. Check board and remote permissions before retrying. Do not edit or force-push.');
  }
  assert(git('ls-remote','origin',ref).split(/\s/)[0] === marker,'Claim changed. Stop and refresh board.');
  return [title, 'Branch: ' + t.branch, 'Claim commit: ' + marker, lineName + ': ' + rev,
    'Use a separate checkout at this claim and read the task before coding.'].join('\n');
}

export function brief(id) {
  const {active,milestone} = plan();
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
  if (task) sources.push(taskFile(task.id),task.design);
  const lines = [
    '# StockMan at ' + sha,
    sources.map(path => '- [' + path + '](' + at + path + ')').join('\n'),
    'Read AGENTS.md, handoff.md and docs/development/parallel-agents.md. Check this revision against development.',
    vision.split('## Who owns the record?')[0].split('\n# StockMan on the farm\n').at(-1).trim(),
    goal, demo, '## Current handoff', start, read('docs/adr/README.md').trim(),
    '## Plans in this checkout. Run node tools/team.mjs board for current claims.',
    ...active.map(t => [t.id,milestone.gate(t) || t.status,t.branch,t.owns].join(' | '))
  ];
  lines.splice(1,0,milestone.lines.join('\n'));
  if (!active.length) lines.push('None. Existing tasks without a team assignment do not grant parallel ownership.');
  if (task) lines.push('## Your story', stories().get(task.story), read(taskFile(task.id)).trim());
  if (task && milestone.code) lines.push('## Code design to build to (' + milestone.codeDesign + ')',milestone.code);
  lines.push('Read CONTEXT.md, the full vision and product experience, relevant decisions, architecture and code. Explain the farm outcome, a failure to prevent, scope and proof before editing. Build to the code design. Claim only approved work. Verify the combined result before integrating to ' + line + '.');
  // Point readers to the pinned sources instead of broken relative links.
  return lines.join('\n\n').replace(/\[([^\]]+)\]\((?!https?:)[^)]+\)/g, '$1');
}

// Validate the published task rather than trusting scope supplied by the worker.
export function verify(branch, ready = false) {
  assert(!git('status','--porcelain','--untracked-files=all'), 'Commit or isolate local changes before verification');
  const rev = git('rev-parse',reference);
  const {active,tasks,milestone} = plan(rev);
  const t = active.find(t => t.branch === branch);
  assert(t && !milestone.gate(t) && t.status === 'todo' && !pending(t,tasks).length,
    'No approved available plan for ' + branch);
  const base = git('merge-base',rev,'HEAD');
  const file = taskFile(t.id);
  const allowed = new Set([...words(t.owns),file]);
  // Small shared files, such as the words on the screens. Every task may add what its own part needs.
  const open = listed(config.open);
  // A page that grows too long is split. So a new file beside an owned one is fine, when no other task has it.
  const folders = new Set(words(t.owns).map(path => dirname(path)).filter(folder => folder !== '.'));
  const taken = new Set(active.filter(other => other !== t).flatMap(other => words(other.owns)));
  const fresh = path => folders.has(dirname(path)) && !taken.has(path) && !shared(path) && !releaseFile(path) && !guarded(path) &&
    !git('ls-tree','--name-only',rev,'--',path);
  const diff = (from,to) => paths('diff','--name-only','--no-renames','-z',from,to,'--');
  for (const path of diff(base,rev)) {
    if (releaseFile(path) || allowed.has(path) || path === t.design || path === milestone.codeDesign || (shared(path) && !path.startsWith('tasks/'))) {
      throw Error(lineName + ' changed ' + path + '. Re-read the brief and merge ' + line + ' before continuing.');
    }
  }
  const changed = diff(base,'HEAD');
  // Screenshots for the build log carry the name of the task.
  const picture = 'docs/build-log/pictures/' + slug(t.id) + '-';
  for (const path of changed) {
    const mine = allowed.has(path) || open(path) || fresh(path) || path.startsWith(picture) && path.endsWith('.png');
    assert(mine,'Outside assignment: ' + path);
  }
  const remote = 'refs/remotes/origin/' + branch;
  git('merge-base','--is-ancestor',remote,'HEAD');
  // Part of the work may be on the line already, and the claim with it. The task is still open there, so it counts.
  const marker = git('log','-1','--format=%H','--grep=^Claim ' + t.id + ' by ',remote);
  assert(marker,'No published claim for ' + t.id);
  assert.equal(git('rev-parse',marker+'^{tree}'),git('rev-parse',marker+'^1^{tree}'),'Claim must be an empty checkpoint');
  if (!ready && marker === git('rev-parse','HEAD') && !changed.length) return t.id;
  const local = parse(t.id,read(file));
  const finishing = local.status === 'done';
  const header = finishing ? local.header.replace(/^status: done$/m,'status: todo').replace(/\n(?:done: \d{4}-\d\d-\d\d|actual: [\d.]+|review: [\d.]+|time: (?:measured|estimated))$/gm,'') : local.header;
  assert.equal(header,t.header,'Assignment changed. Reconcile with the published design.');
  assert(local.body.startsWith(t.body.trimEnd()), 'Preserve the issued task and append progress');
  for (const label of ready || finishing ? ['Understanding','Evidence','Next'] : ['Understanding']) {
    assert(local.body.split('\n').some(line => line.startsWith(label + ': ') && line.slice(label.length+1).trim()),
      'Append ' + label + ' to ' + file);
  }
  if (ready || finishing) {
    assert(finishing && local.done,'Set status to done and add a done date for the final candidate.');
    assert(Number(local.actual) > 0 && ['measured','estimated'].includes(local.time),'Add the hours it really took: actual, and time: measured or estimated.');
    assert(changed.some(path => path !== file),'No implementation changes to deliver');
  }
  return t.id;
}

// Puts a finished task and its page in the build log on development, where the owner reads them. No app code.
export function log(id) {
  assert(line !== 'development','Without a build branch the task itself reaches development.');
  assert(id,'Name the finished task.');
  const page = 'docs/build-log/' + slug(id) + '.md', index = 'docs/build-log/README.md';
  for (let attempt = 1; ; attempt++) {
    git('fetch','--no-tags','--quiet','origin',...['development',line].map(b => 'refs/heads/' + b + ':refs/remotes/origin/' + b));
    assert(parse(id,at(reference,taskFile(id))).status === 'done','Bring the finished task into ' + line + ' first.');
    const target = git('rev-parse','refs/remotes/origin/development');
    const folder = mkdtempSync(join(tmpdir(),'stockman-log-'));
    try {
      const env = {...process.env,GIT_INDEX_FILE:join(folder,'index')};
      const run = (args,input) => execFileSync('git',args,{encoding:'utf8',env,input}).trim();
      const put = (path,text) => run(['update-index','--add','--cacheinfo','100644,' + run(['hash-object','-w','--stdin'],text) + ',' + path]);
      run(['read-tree',target]);
      for (const path of [taskFile(id),page]) put(path,at(reference,path));
      const pictures = git('ls-tree','-r',reference,'docs/build-log/pictures/').split('\n').map(row => row.match(/ blob (\S+)\t(.+)$/)).filter(m => m?.[2].split('/').at(-1).startsWith(slug(id) + '-'));
      for (const [, blob, path] of pictures) run(['update-index','--add','--cacheinfo','100644,' + blob + ',' + path]);
      const pages = run(['ls-files','docs/build-log']).split('\n').filter(p => p.endsWith('.md') && p !== index);
      const rows = pages.map(p => [p,run(['cat-file','blob',':' + p])]).map(([p,text]) =>
        '| [' + text.match(/^title: (.+)$/m)[1] + '](' + p.split('/').at(-1) + ') | ' + text.match(/^summary: (.+)$/m)[1] + ' | ' + text.match(/^updated: (.+)$/m)[1] + ' |');
      put(index,at(target,index).split('\n| Task | ')[0] + '\n| Task | What you get | Finished |\n| --- | --- | --- |\n' + rows.join('\n') + '\n');
      const commit = git('commit-tree',run(['write-tree']),'-p',target,'-m','Log ' + id);
      try {
        git('push','--quiet','origin',commit + ':refs/heads/development');
        return 'Logged ' + id + ' on development in ' + commit;
      } catch (error) { if (attempt === 4) throw error; }
    } finally { rmSync(folder,{recursive:true,force:true}); }
  }
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  process.chdir(fileURLToPath(new URL('../',import.meta.url)));
  const [command = 'brief', id, requested] = process.argv.slice(2);
  try {
    if (command === 'brief') console.log(brief(id));
    else if (command === 'readiness') {
      const {rev,milestone} = snapshot();
      console.log(['Remote '+rev,...milestone.lines].join('\n'));
    }
    else if (command === 'board') console.log(board());
    else if (command === 'claim') console.log(claim(id,requested));
    else if (command === 'log') console.log(log(id));
    else if (command === 'check') console.log(assignments().length + ' open team plans checked.');
    else if (command === 'verify' || command === 'ready') {
      const branch = git('branch','--show-current');
      assert(branch, 'Check out your assigned branch before verification.');
      console.log('Scope verified for ' + verify(branch, command === 'ready'));
    } else throw Error('Usage: node tools/team.mjs [board | readiness | claim label [task-id] | brief [task-id] | check | verify | ready | log task-id]');
  } catch (error) {
    console.error(error.message);
    process.exitCode = 1;
  }
}
