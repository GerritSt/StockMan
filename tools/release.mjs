// The integration branch owns the release. Task authors cannot widen it.
// Phases on record: design, build, test. Review is what a fully passed test shows.
import assert from 'node:assert/strict';
import {readFileSync,existsSync} from 'node:fs';
import {execFileSync} from 'node:child_process';

export const releasePath = 'docs/plans/release.json';
export const releaseFile = p => /^(?:docs\/plans\/release\.json|tools\/release(?:\.test)?\.mjs)$/i.test(p);
const git = (...args) => execFileSync('git',args,{encoding:'utf8',stdio:['ignore','pipe','pipe']}).replaceAll('\r','').trim();
const text = x => typeof x === 'string' && !!x.trim();
const label = {alpha:'Alpha (internal)',mvp:'Field MVP',beta:'Beta',production:'Production'};
const sections = ['Goal','Structure','Interfaces','Data','Efficiency','Reliability','Gaps'];
const issued = ['outcome','design','contract','acceptance','depends','owns'];

const show = (path,sha) => sha ? git('show',sha+':'+path) : readFileSync(path,'utf8').replaceAll('\r','').trim();
function has(path,sha) {
  if (!sha) return existsSync(path);
  return git('ls-tree','--name-only',sha,'--',path) === path;
}
// A heading with nothing but template comments under it is still unanswered.
function unanswered(doc) {
  const parts = new Map(doc.replace(/<!--[\s\S]*?-->/g,'').split(/^## /m).slice(1)
    .map(s => [s.split('\n')[0].trim(),s.split('\n').slice(1).join('\n').trim()]));
  return sections.filter(name => !parts.get(name));
}

export function release(tasks,rev,config,parse) {
  const at = sha => JSON.parse(show(releasePath,sha));
  const r = at(rev);
  const {stage,version,goal,phase,decision,approved,codeDesign,questions,checks,work,blockers,candidate,results} = r;
  assert(Object.hasOwn(label,stage) && /^\d+\.\d+\.\d+$/.test(version) && text(goal),'Specify stage, version and release goal');
  assert(['design','build','test'].includes(phase),'Invalid release phase');
  assert([questions,checks,work,blockers,results].every(Array.isArray),'Expected release lists');
  assert(codeDesign === null || (text(codeDesign) && /^[\w-][\w./-]*\.md$/.test(codeDesign)),'Use a repository path for codeDesign');
  assert(questions.every(text),'Write each open question as text');
  const ids = new Set(), scope = new Set(), proofs = new Map();
  for (const c of checks) {
    assert(text(c.id) && /^[A-Za-z0-9-]+$/.test(c.id) && text(c.check) && !ids.has(c.id),'Invalid or repeated release check');
    assert(c.existing === undefined || text(c.existing),'Say which existing behaviour covers '+c.id);
    ids.add(c.id);
  }
  for (const b of blockers) assert(ids.has(b.check) && text(b.issue),'Blocker needs a failed check and reproduction');
  const failing = new Set(blockers.map(b => b.check));
  const open = [];
  for (const item of work) {
    const t = tasks.find(t => t.id === item.task);
    assert(t?.branch && ids.has(item.check) && !scope.has(t.id),'Invalid release task or check: '+item.task);
    assert(t.phase === 'Build' && t.status !== 'dropped','Scope requires a Build task: '+item.task);
    scope.add(t.id);
    if (t.status === 'done') continue;
    open.push(t);
    assert(!item.repair || failing.has(item.check),'A repair needs a recorded blocker on its check: '+item.task);
  }
  for (const t of open) {
    for (const id of t.depends === 'none' ? [] : (t.depends || '').split(/\s+/)) {
      assert(scope.has(id) || tasks.some(d => d.id === id && d.status === 'done'),'Unknown dependency or unfinished work outside release: '+id);
    }
  }

  // What Gate 1 needs. The design phase reports it. Later phases require it.
  const plan = work.filter(w => !w.repair);
  const uncovered = checks.filter(c => !c.existing && !plan.some(w => w.check === c.id)).map(c => c.id);
  const code = codeDesign && has(codeDesign,rev) ? show(codeDesign,rev) : null;
  const gaps = code ? unanswered(code) : [];
  const missing = [
    !checks.length && 'no release checks',
    uncovered.length && 'checks without a task or existing behaviour: '+uncovered.join(' '),
    questions.length && questions.length+' open question(s)',
    !code && 'no code design',
    gaps.length && 'code design sections to fill: '+gaps.join(', '),
    !text(config.testEnvironment) && 'no testEnvironment in tools/team.json'
  ].filter(Boolean);
  const stale = new Set();
  if (phase === 'design') assert(approved === null && !work.some(w => w.repair),'Clear the approved commit and repairs when returning to design');
  else {
    assert(!missing.length,'Not ready for Gate 1: '+missing.join('; '));
    assert(text(decision) && /^[0-9a-f]{40}$/.test(approved || ''),'Record the Gate 1 decision and the full approved commit');
    try { git('merge-base','--is-ancestor',approved,rev || 'HEAD'); }
    catch { throw Error('Approved commit is not in this history. Fetch full history and integrate designs without squashing.'); }
    const plan1 = at(approved);
    for (const field of ['stage','version','goal','checks','codeDesign'])
      assert.deepEqual(r[field],plan1[field],'Differs from the approved plan: '+field);
    assert.deepEqual(plan,plan1.work.filter(w => !w.repair),'Differs from the approved plan: work');
    // A task may only be built from the text and designs the owner approved.
    const changed = path => !has(path,approved) || show(path,approved) !== show(path,rev);
    const codeChanged = changed(codeDesign);
    for (const t of open) {
      if (codeChanged || changed(t.design)) { stale.add(t.id); continue; }
      if (work.find(w => w.task === t.id).repair) continue;
      const path = 'tasks/'+t.id+'.md';
      const before = has(path,approved) && parse(t.id,show(path,approved)+'\n');
      if (!before || issued.some(f => before[f] !== t[f]) || !t.body.trimEnd().startsWith(before.body.trimEnd())) stale.add(t.id);
    }
  }

  if (phase === 'test') {
    assert(!open.length && !blockers.length,'Finish scoped work and clear blockers before testing');
    assert(candidate && /^[0-9a-f]{40}$/.test(candidate.commit) && text(candidate.build),'Pin the exact candidate commit and build');
    assert(/^test\/[\w][\w.-]*$/.test(candidate.branch || ''),'Name the fixed test branch of the candidate, e.g. test/v1.0.0-alpha.1');
    const base = candidate.commit;
    const end = rev || 'HEAD';
    git('merge-base','--is-ancestor',base,end);
    const frozen = at(base);
    assert(frozen.phase === 'build' && !frozen.blockers.length,'Pin a completed build baseline');
    for (const field of ['stage','version','goal','checks','work','decision','approved','codeDesign'])
      assert.deepEqual(r[field],frozen[field],'Scope changed since candidate: '+field);
    // The tested build stays on its own branch, so other work can move on. Never reuse a pass after that branch moves.
    let tip;
    try { tip = git('rev-parse','--verify','--quiet','refs/remotes/origin/'+candidate.branch+'^{commit}'); }
    catch { throw Error('Missing origin/'+candidate.branch+'. Fetch origin, or publish the candidate on that branch.'); }
    assert(tip === base,'Candidate changed: '+candidate.branch+' is not at the pinned commit. Reopen the build phase.');
    for (const p of results) {
      assert(ids.has(p.check) && !proofs.has(p.check) && ['pass','fail'].includes(p.status),'Invalid or duplicate result');
      assert(p.commit === base && p.build === candidate.build && text(p.evidence),'Evidence must identify this commit and build');
      proofs.set(p.check,p);
    }
  } else assert(candidate === null && !results.length,'Clear candidate and results when leaving testing');

  const failed = results.filter(p => p.status === 'fail').length;
  const passed = results.length - failed;
  const blocked = !!(blockers.length || failed || open.some(t => t.status === 'blocked'));
  const state = phase === 'design' ? (missing.length ? 'DESIGN' : 'READY FOR GATE 1') : blocked ? 'BLOCKED' :
    phase === 'build' ? (open.length ? 'BUILD' : 'READY FOR TEST') :
    passed === checks.length && text(candidate.structure) ? 'READY FOR REVIEW' : 'TEST';
  const next = {
    DESIGN:'No coding. Settle the design, the code design and the task plan with the owner.',
    'READY FOR GATE 1':'No coding yet. Show the owner the design, code design and task plan. One yes approves them together.',
    BLOCKED:phase === 'test' ? 'Report the failure, return to build and add a repair task for the failed check.'
      : 'Unblock the listed tasks or finish approved repairs. Unaffected work may continue unless a check has a blocker.',
    BUILD:'Only listed, approved work. Stop when complete. Do not fill the queue.',
    'READY FOR TEST':'STOP building. A fresh chat may start testing the integrated revision. No approval needed.',
    TEST:'Test the pinned build only. Record evidence, then the structure check. No claims.',
    'READY FOR REVIEW':'STOP. Gate 2: hand the build and results to the owner. No automatic promotion.'
  }[state];
  const lines = [
    label[stage]+' v'+version+' | Phase: '+(state === 'READY FOR REVIEW' ? 'review' : phase)+' | '+state,
    goal,
    passed+'/'+checks.length+' passed | '+failed+' failed | '+blockers.length+' reported blockers | '+open.length+' unfinished tasks',
    next,
    ...(phase === 'design' ? missing.map(m => 'Before Gate 1: '+m) : ['Approved plan: '+approved+' | '+decision]),
    ...questions.map(q => 'QUESTION '+q),
    ...(codeDesign ? ['Code design: '+codeDesign] : []),
    ...(text(config.testEnvironment) ? ['Candidates run in: '+config.testEnvironment] : []),
    ...(candidate ? ['Candidate: '+candidate.build+' @ '+candidate.commit+' on '+candidate.branch,
      'Structure check: '+(text(candidate.structure) ? candidate.structure : 'pending')] : []),
    ...blockers.map(b => 'BLOCKER '+b.check+' '+b.issue),
    ...checks.map(c => {
      const proof = proofs.get(c.id);
      return (proof?.status || 'pending').toUpperCase()+' '+c.id+' '+c.check+(proof ? ' | '+proof.evidence : '');
    }),
    ...open.map(t => 'Work: '+t.id+' | '+t.status+(work.find(w => w.task === t.id).repair ? ' | repair' : ''))
  ];
  return {state,lines,codeDesign,code,gate:t => !scope.has(t.id) ? 'DEFERRED' :
    phase === 'design' ? 'DESIGN' : phase !== 'build' ? 'PAUSED' : stale.has(t.id) ? 'STALE' :
    blockers.length && !work.some(w => w.task === t.id && failing.has(w.check)) ? 'PAUSED' : null};
}
