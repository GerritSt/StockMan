import {promisify} from 'node:util';
import {test} from 'node:test';
import assert from 'node:assert/strict';
import {execFileSync,execFile} from 'node:child_process';
import {mkdtempSync, mkdirSync, writeFileSync, appendFileSync, cpSync, readFileSync, rmSync, realpathSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join, dirname} from 'node:path';

const root = join(import.meta.dirname,'..');
const node = (cwd,...args) => execFileSync(process.execPath,['tools/team.mjs',...args],
  {cwd,encoding:'utf8',stdio:'pipe'});
const git = (cwd,...args) => execFileSync('git',args,{cwd,stdio:'pipe',encoding:'utf8'}).trim();
const id = name => '2026-12-21-' + name;
const task = name => 'tasks/' + id(name) + '.md';
const branch = name => 'feature/team-' + name;
const file = name => 'src/' + name + '.dart';

function issue(dir,name,{owns = file(name),approval = 'approved',status = 'todo',depends = 'none',story = 'P2',topic = branch(name)} = {}) {
  writeFileSync(join(dir,task(name)),[
    '---','title: Synthetic ' + name,'estimate: 1','who: ' + name,'phase: Build','status: ' + status,
    'branch: ' + topic,'story: ' + story,'contract: Retain leading zeroes.',
    'design: docs/plans/product-experience.md','approval: ' + approval,'decision: Synthetic test authorisation',
    'acceptance: Save and reconcile one synthetic row.', 'outcome: Confirm the intended animal.','depends: ' + depends,'owns: ' + owns,'---','','Original instructions.',''
  ].join('\n'));
}

function setup(t) {
  const parent = realpathSync(tmpdir());
  const dir = mkdtempSync(join(parent,'stockman-team-'));
  t.after(() => {
    assert.equal(dirname(realpathSync(dir)),parent);
    rmSync(dir,{recursive:true,force:true,maxRetries:3});
  });
  const repo = join(dir,'repo');
  mkdirSync(join(repo,'tasks'),{recursive:true});
  mkdirSync(join(repo,'src'));
  writeFileSync(join(repo,'src','base.dart'),'// initial');
  for (const p of ['tools/team.mjs','handoff.md','docs/product','docs/plans','docs/adr/README.md']) {
    cpSync(join(root,p),join(repo,p),{recursive:true});
  }
  cpSync(join(import.meta.dirname,'release.mjs'),join(repo,'tools/release.mjs'));
  mkdirSync(join(repo,'docs/plans'),{recursive:true});
  writeFileSync(join(repo,'docs/plans/release.json'), JSON.stringify({
    stage:'alpha',version:'1.0.0',phase:'development',goal:'Test capture',decision:'Fixture only',
    checks:[{id:'A',check:'Match records'}],candidate:null,results:[],blockers:[],
    work:['capture','export'].map(name => ({task:id(name),check:'A'}))
  }));
  git(repo,'init','-b','development');
  git(repo,'config','user.name','Test');
  git(repo,'config','user.email','test@example.invalid');
  git(repo,'config','commit.gpgsign','false');
  issue(repo,'capture');
  issue(repo,'export',{story:'P7'});
  return repo;
}

function commit(dir) {
  git(dir,'add','.');
  git(dir,'commit','-m','Synthetic test');
}


test('the portable brief reflects the live product sources', () => {
  const brief = node(root,'brief');
  assert.match(brief,/blob\/[a-f0-9]{40}\/docs\/plans\/product-experience\.md/);
  assert.match(brief,/Next demo/);
  assert.match(brief,/0008/);
  assert.match(brief,/0009/);
});

test('a plan rejects shared edits, collisions, cycles and invalid inputs', t => {
  const repo = setup(t);
  assert.match(node(repo,'check'),/2 open team plans/);
  for (const [change,error] of [
    [{owns:'src/Capture.dart',status:'blocked'},/claimed by/],
    [{owns:'handoff.md'},/Shared file/],
    [{owns:'docs/product/vision.md'},/Shared file/],
    [{owns:'src/../handoff.md'},/exact repository paths/],
    [{owns:'src/*'},/exact repository paths/],
    [{topic:branch('capture')},/Reused team branch/],
    [{story:'PX'},/valid PRD story/],
    [{depends:'unknown'},/Unknown dependency/],
    [{depends:id('export')},/cycle/]
  ]) {
    issue(repo,'export',change);
    assert.throws(() => node(repo,'check'),error);
  }
});

function clones(t,prepare = () => {}) {
  const repo = setup(t);
  prepare(repo);
  commit(repo);
  const origin = join(dirname(repo),'remote.git');
  git(repo,'init','--bare',origin);
  git(repo,'remote','add','origin',origin);
  git(repo,'push','origin','development');
  const agents = ['one','two'].map(name => {
    const dir = join(dirname(repo),name);
    git(repo,'clone','-b','development',origin,dir);
    git(dir,'config','user.name','Test');
    git(dir,'config','user.email','test@example.invalid');
    git(dir,'config','commit.gpgsign','false');
    return dir;
  });
  return {repo,agents};
}

test('pending approval and open dependencies cannot be claimed', t => {
  const {agents:[work]} = clones(t,repo => {
    issue(repo,'capture',{approval:'pending'});
    issue(repo,'export',{depends:id('capture')});
  });
  assert.match(node(work,'board'),/DESIGN .*capture[\s\S]*WAITING .*export/);
  assert.throws(() => node(work,'claim','agent'),/No matching/);
  assert.equal(git(work,'ls-remote','--heads','origin','feature/team-*'),'');
});

test('independent sessions race for one task, publish progress and integrate separately', async t => {
  const {repo,agents} = clones(t);
  const race = await Promise.allSettled(agents.map((cwd,i) => promisify(execFile)(process.execPath,
    ['tools/team.mjs','claim','agent-'+i,id('capture')],{cwd})));
  const wins = race.filter(r => r.status === 'fulfilled');
  assert.equal(wins.length,1,JSON.stringify(race));
  const winner = race.indexOf(wins[0]);
  const first = agents[winner], second = agents[1-winner];
  assert.match(node(second,'board'),/BUSY .*capture.*agent-/);
  assert.match(node(second,'claim','other'),/Claim .*export/);
  for (const [work,name] of [[first,'capture'],[second,'export']]) {
    git(work,'fetch','origin');
    git(work,'switch','--track','origin/' + branch(name));
    assert.match(node(work,'verify'),/Scope verified/);
    assert.match(node(work,'brief',id(name)), name==='capture' ? /P2 ·/ : /P7 ·/);
    writeFileSync(join(work,file(name)),'// synthetic');
    assert.throws(() => node(work,'verify'),/local changes/);
    commit(work);
    assert.throws(() => node(work,'verify'),/Understanding/);
    appendFileSync(join(work,task(name)),'\nUnderstanding: Preserve 0017 across jobs.\nProgress: Checking tag text.\n');
    commit(work);
    assert.match(node(work,'verify'),/Scope verified/);
    assert.throws(() => node(work,'ready'),/Evidence/);
    git(work,'push','origin','HEAD');
    assert.match(node(repo,'board'),/Checking tag text/);
    const path = join(work,task(name));
    writeFileSync(path,readFileSync(path,'utf8').replace('status: todo','status: done\ndone: 2026-12-21') +
      'Evidence: Checked 0017 and 17.\nNext: Rehearse offline.\n');
    commit(work);
    assert.match(node(work,'ready'),/Scope verified/);
    git(work,'push','origin','HEAD');
  }
  assert.match(node(repo,'board'),/CHECK CI/);
  git(first,'push','origin','HEAD:development');
  assert.throws(() => git(second,'push','origin','HEAD:development'),/rejected/);
  git(second,'fetch','origin');
  git(second,'merge','--no-edit','origin/development');
  assert.match(node(second,'ready'),/Scope verified/);
  git(second,'push','origin','HEAD:development');
  const result = node(repo,'board');
  assert.match(result,/No approved unclaimed/);
  assert.doesNotMatch(result,/BUSY|CHECK CI/);
  assert.equal(git(repo,'ls-tree','-r','--name-only','origin/development','src/capture.dart','src/export.dart'),
    'src/capture.dart\nsrc/export.dart');
});

test('worker cannot expand scope or ignore new decisions and revoked work', t => {
  const {repo,agents:[work]} = clones(t);
  node(work,'claim','agent',id('capture'));
  git(work,'fetch','origin');
  git(work,'switch','--track','origin/' + branch('capture'));
  issue(work,'capture',{owns:'src/new.dart'});
  commit(work);
  assert.throws(() => node(work,'verify'),/Assignment changed/);
  issue(work,'capture');
  appendFileSync(join(work,'handoff.md'),'\nUnassigned\n');
  commit(work);
  assert.throws(() => node(work,'verify'),/Outside assignment/);
  appendFileSync(join(repo,'docs/product/vision.md'),'\nNew direction\n');
  commit(repo);
  git(repo,'push','origin','development');
  git(work,'fetch','origin');
  assert.throws(() => node(work,'verify'),/Development changed/);
  issue(repo,'capture',{status:'blocked'});
  commit(repo);
  git(repo,'push','origin','development');
  git(work,'fetch','origin');
  assert.throws(() => node(work,'verify'),/No approved/);
});

function manifest(repo,edit) {
  const file = join(repo,'docs/plans/release.json');
  const data = JSON.parse(readFileSync(file,'utf8'));
  edit(data);
  writeFileSync(file,JSON.stringify(data));
}

test('design and scope lock override individual approvals and stale worker claims', t => {
  const {repo,agents:[a]} = clones(t,dir => manifest(dir,r => {
    r.phase = 'design';
    r.work.pop();
  }));
  const publish = () => { commit(repo); git(repo,'push','origin','HEAD'); };
  assert.match(node(a,'board'),/DESIGN .*capture[\s\S]*DEFERRED .*export/);
  assert.throws(() => node(a,'claim','dev'),/No matching/);
  manifest(repo,r => r.phase = 'development');
  publish();
  assert.throws(() => node(a,'claim','dev',id('export')),/No matching/);
  node(a,'claim','dev',id('capture'));
  git(a,'fetch','origin');
  git(a,'switch','--track','origin/'+branch('capture'));
  manifest(repo,r => r.phase = 'design');
  publish();
  git(a,'fetch','origin');
  assert.throws(() => node(a,'verify'),/No approved/);
});

test('finishing development stops claims, proof must match the frozen candidate', t => {
  const {repo,agents:[a]} = clones(t,dir => manifest(dir,r => r.work = []));
  const publish = () => { commit(repo); git(repo,'push','origin','HEAD'); };
  assert.match(node(a,'readiness'),/READY FOR TESTING/);
  const candidate = {commit:git(repo,'rev-parse','HEAD'),build:'demo-7'};
  manifest(repo,r => { r.phase = 'testing'; r.candidate = candidate; });
  publish();
  assert.match(node(a,'readiness'),/TESTING[\s\S]*0\/1 passed/);
  assert.throws(() => node(a,'claim','dev'),/No matching/);
  const result = {...candidate,check:'A',status:'pass',evidence:'Test fixture'};
  manifest(repo,r => r.results = [{...result,build:'old'}]);
  assert.throws(() => node(repo,'check'),/Evidence/);
  manifest(repo,r => r.results = [{...result,status:'fail'}]);
  publish();
  assert.match(node(a,'readiness'),/BLOCKED/);
  manifest(repo,r => { r.results = [result]; r.blockers = [{check:'A',issue:'test problem'}]; });
  publish();
  assert.match(node(a,'readiness'),/BLOCKED/);
  manifest(repo,r => r.blockers = []);
  publish();
  assert.match(node(a,'readiness'),/READY FOR REVIEW/);
  manifest(repo,r => r.checks[0].check = 'Changed');
  assert.throws(() => node(repo,'check'),/Scope changed/);
  manifest(repo,r => r.checks[0].check = 'Match records');
  writeFileSync(join(repo,file('capture')),'different code');
  publish();
  assert.throws(() => node(a,'readiness'),/Candidate changed/);
});
