import {test} from 'node:test';
import assert from 'node:assert/strict';
import {execFileSync} from 'node:child_process';
import {mkdtempSync, mkdirSync, writeFileSync, appendFileSync, cpSync, rmSync, realpathSync} from 'node:fs';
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

function issue(dir,name,{owns = file(name),status = 'in_progress',depends = 'none',story = 'P2',topic = branch(name)} = {}) {
  writeFileSync(join(dir,task(name)),[
    '---','title: Synthetic ' + name,'estimate: 1','who: ' + name,'phase: Build','status: ' + status,
    'branch: ' + topic,'story: ' + story,'contract: Retain leading zeroes.',
    'outcome: Confirm the intended animal.','depends: ' + depends,'owns: ' + owns,'---','','Original instructions.',''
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
function publish(dir) {
  commit(dir);
  git(dir,'update-ref','refs/remotes/origin/development','HEAD');
}

test('the portable brief reflects the live product sources', () => {
  const brief = node(root,'brief');
  assert.match(brief,/blob\/[a-f0-9]{40}\/docs\/plans\/product-experience\.md/);
  assert.match(brief,/Next demo/);
  assert.match(brief,/0008/);
  assert.match(brief,/0009/);
});

test('exclusive paths, coordinator files, branches and dependencies', t => {
  const repo = setup(t);
  assert.match(node(repo,'check'),/2 active/);
  for (const [change,error] of [
    [{owns:'src/Capture.dart',status:'blocked'},/claimed by/],
    [{owns:'handoff.md'},/Coordinator owns/],
    [{owns:'docs/product/vision.md'},/Coordinator owns/],
    [{owns:'src/../handoff.md'},/exact repository paths/],
    [{owns:'src/*'},/exact repository paths/],
    [{topic:branch('capture')},/Reused team branch/],
    [{story:'PX'},/valid PRD story/],
    [{depends:id('capture')},/waiting on/]
  ]) {
    issue(repo,'export',change);
    assert.throws(() => node(repo,'check'),error);
  }
  issue(repo,'capture',{status:'done'});
  issue(repo,'export',{depends:id('capture')});
  assert.match(node(repo,'check'),/1 active/);
});

test('two independent checkouts can deliver, but cannot expand their assignments', t => {
  const repo = setup(t);
  publish(repo);
  for (const name of ['capture','export']) {
    const work = join(dirname(repo),name);
    git(repo,'worktree','add','-b',branch(name),work,'development');
    assert.match(node(work,'brief',id(name)),name === 'capture' ? /P2 ·/ : /P7 ·/);
    writeFileSync(join(work,file(name)),'// synthetic');
    assert.throws(() => node(work,'verify'),/local changes/);
    commit(work);
    assert.throws(() => node(work,'verify'),/Understanding/);
    appendFileSync(join(work,task(name)),'\nUnderstanding: Preserve 0017 across the two independent jobs.\n');
    commit(work);
    assert.match(node(work,'verify'),/Scope verified/);
    assert.throws(() => node(work,'ready'),/Evidence/);
    appendFileSync(join(work,task(name)),'Evidence: Checked 0017 and 17.\nNext: Rehearse offline.\n');
    commit(work);
    assert.match(node(work,'ready'),/Scope verified/);
  }
  // Check the combined result separately from the still-running tasks.
  git(repo,'switch','-c','integration');
  git(repo,'merge','--ff-only',branch('capture'));
  git(repo,'merge','--no-edit',branch('export'));
  assert.equal(git(repo,'ls-files','src/capture.dart','src/export.dart'),'src/capture.dart\nsrc/export.dart');
  git(repo,'switch','development');
  const capture = join(dirname(repo),'capture');
  writeFileSync(join(capture,'handoff.md'),'unassigned');
  commit(capture);
  assert.throws(() => node(capture,'ready'),/Outside assignment/);
  issue(capture,'capture',{owns:'src/new.dart'});
  commit(capture);
  assert.throws(() => node(capture,'verify'),/Assignment changed/);
  const second = join(dirname(repo),'export');
  appendFileSync(join(repo,'docs/product/vision.md'),'\nNew decision\n');
  publish(repo);
  assert.throws(() => node(second,'ready'),/Development changed/);
  git(second,'merge','--no-edit','development');
  assert.match(node(second,'ready'),/Scope verified/);
  issue(repo,'export',{status:'blocked'});
  publish(repo);
  assert.throws(() => node(second,'ready'),/Assignment changed/);
});
