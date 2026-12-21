// The integration branch owns the release. Task authors cannot widen it.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {execFileSync} from 'node:child_process';

export const releasePath = 'docs/plans/release.json';
export const releaseFile = p => /^(?:docs\/plans\/release\.json|tools\/release(?:\.test)?\.mjs)$/i.test(p);
const git = (...args) => execFileSync('git',args,{encoding:'utf8'}).trim();
const text = x => typeof x === 'string' && !!x.trim();
const label = {alpha:'Alpha (internal)',mvp:'Field MVP',beta:'Beta',production:'Production'};

export function release(tasks,rev) {
  const at = sha => JSON.parse(sha ? git('show',sha+':'+releasePath) : readFileSync(releasePath,'utf8'));
  const r = at(rev);
  const {stage,version,goal,phase,decision,checks,work,blockers,candidate,results} = r;
  assert(Object.hasOwn(label,stage) && /^\d+\.\d+\.\d+$/.test(version) && text(goal),'Specify stage, version and release goal');
  assert(['design','development','testing'].includes(phase),'Invalid release phase');
  assert([checks,work,blockers,results].every(Array.isArray),'Expected release lists');
  const ids = new Set(), scope = new Set(), proofs = new Map();
  for (const c of checks) {
    assert(text(c.id) && /^[A-Za-z0-9-]+$/.test(c.id) && text(c.check) && !ids.has(c.id),'Invalid or repeated release check');
    ids.add(c.id);
  }
  if (phase !== 'design') assert(text(decision) && checks.length,'Lock a nonempty scope with owner approval');
  const open = [];
  for (const item of work) {
    const t = tasks.find(t => t.id === item.task);
    assert(t?.branch && ids.has(item.check) && !scope.has(t.id),'Invalid release task or check: '+item.task);
    assert(t.phase === 'Build' && t.status !== 'dropped','Scope requires a Build task: '+item.task);
    scope.add(t.id);
    if (t.status !== 'done') open.push(t);
  }
  for (const t of open) {
    for (const id of t.depends === 'none' ? [] : (t.depends || '').split(/\s+/)) {
      assert(scope.has(id) || tasks.some(d => d.id === id && d.status === 'done'),'Unknown dependency or unfinished work outside release: '+id);
    }
  }
  for (const b of blockers) assert(ids.has(b.check) && text(b.issue),'Blocker needs a failed check and reproduction');
  if (phase === 'testing') {
    assert(!open.length,'Finish scoped work before testing');
    assert(candidate && /^[0-9a-f]{40}$/.test(candidate.commit) && text(candidate.build),'Pin the exact candidate commit and build');
    const base = candidate.commit;
    const end = rev || 'HEAD';
    git('merge-base','--is-ancestor',base,end);
    const frozen = at(base);
    assert(frozen.phase === 'development' && !frozen.blockers.length,'Pin a completed development baseline');
    for (const field of ['stage','version','goal','checks','work','decision'])
      assert.deepEqual(r[field],frozen[field],'Scope changed since candidate: '+field);
    // Allow evidence and milestone notes only. Never reuse a pass after a product change.
    const diff = git('diff','--name-only','--no-renames','-z',base,end,'--').split('\0').filter(Boolean);
    for (const path of diff) assert(path === releasePath || path === 'handoff.md' || path === 'site/public/hub.json'
      || /^docs\/releases\/[^/]+\.md$/.test(path),'Candidate changed at '+path+'. Reopen development.');
    for (const p of results) {
      assert(ids.has(p.check) && !proofs.has(p.check) && ['pass','fail'].includes(p.status),'Invalid or duplicate result');
      assert(p.commit === base && p.build === candidate.build && text(p.evidence),'Evidence must identify this commit and build');
      proofs.set(p.check,p);
    }
  } else assert(candidate === null && !results.length,'Clear candidate and results when leaving testing');

  const failed = results.filter(p => p.status === 'fail').length;
  const passed = results.length - failed;
  const blocked = !!(blockers.length || failed || open.some(t => t.status === 'blocked'));
  const state = phase === 'design' ? 'DESIGN' : blocked ? 'BLOCKED' :
    phase === 'development' ? (open.length ? 'DEVELOPMENT' : 'READY FOR TESTING') :
    passed === checks.length ? 'READY FOR REVIEW' : 'TESTING';
  const next = {
    DESIGN:'STOP coding. Review scope with the owner. No implementation approval implied.',
    BLOCKED:'Report failures. Only approved repairs in development may proceed.',
    DEVELOPMENT:'Only listed, approved work. Stop when complete. Do not fill the queue.',
    'READY FOR TESTING':'STOP building. Hand off the integrated revision for a dedicated test run.',
    TESTING:'Test the pinned build only. Record evidence. No development claims.',
    'READY FOR REVIEW':'STOP. Hand the build and results to the owner. No automatic promotion.'
  }[state];
  const lines = [
    label[stage]+' v'+version+' | Phase: '+phase+' | '+state,
    goal,
    passed+'/'+checks.length+' passed | '+failed+' failed | '+blockers.length+' reported blockers | '+open.length+' unfinished tasks',
    next,
    ...(candidate ? ['Candidate: '+candidate.build+' @ '+candidate.commit] : []),
    ...blockers.map(b => 'BLOCKER '+b.check+' '+b.issue),
    ...checks.map(c => {
      const proof = proofs.get(c.id);
      return (proof?.status || 'pending').toUpperCase()+' '+c.id+' '+c.check+(proof ? ' | '+proof.evidence : '');
    }),
    ...open.map(t => 'Work: '+t.id+' | '+t.status+' | '+t.approval)
  ];
  return {state,lines,gate:t => !scope.has(t.id) ? 'DEFERRED' :
    phase === 'design' ? 'DESIGN' : phase !== 'development' ? 'PAUSED' :
    blockers.length && !work.some(w => w.task === t.id && blockers.some(b => b.check === w.check)) ? 'PAUSED' : null};
}
