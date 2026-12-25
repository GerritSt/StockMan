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

function issue(dir,name,{owns = file(name),status = 'todo',depends = 'none',story = 'P2',topic = branch(name)} = {}) {
  writeFileSync(join(dir,task(name)),[
    '---','title: Synthetic ' + name,'estimate: 1','who: ' + name,'phase: Build','status: ' + status,
    'branch: ' + topic,'story: ' + story,'contract: Preserve the source ID.',
    'design: docs/design.md',
    'acceptance: Reopen a saved sample row.', 'outcome: Identify each record.','depends: ' + depends,'owns: ' + owns,'---','','Original instructions.',''
  ].join('\n'));
}

const codeDesign = 'docs/plans/alpha-code-design.md';
const sections = ['Goal','Structure','Interfaces','Data','Efficiency','Reliability','Gaps'];
const codeText = sections.map(s => '## '+s+'\n\nFixture answer.\n').join('\n') + '\nTasks may change `package.json` and db/schema.sql.\n';

// Leaves a repository whose plan is committed and approved, with the Gate 1 record still to commit.
function setup(t,{plan = () => {},gate = true} = {}) {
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
  writeFileSync(join(repo,'tools/team.json'), JSON.stringify({
    testEnvironment:'Local fixture',living:['docs/architecture/'],protected:['db/'],open:['words/']
  }));
  writeFileSync(join(repo,'docs/design.md'),'Test design');
  cpSync(join(import.meta.dirname,'release.mjs'),join(repo,'tools/release.mjs'));
  mkdirSync(join(repo,'docs/plans'),{recursive:true});
  mkdirSync(join(repo,'docs/architecture'));
  writeFileSync(join(repo,'docs/architecture/overview.md'),'One module.');
  writeFileSync(join(repo,codeDesign),codeText);
  writeFileSync(join(repo,'docs/plans/release.json'), JSON.stringify({
    stage:'alpha',version:'1.0.0',phase:'design',goal:'Test capture',decision:null,approved:null,codeDesign,questions:[],
    checks:[{id:'A',check:'Match records'}],candidate:null,results:[],blockers:[],
    work:['capture','export'].map(name => ({task:id(name),check:'A'}))
  }));
  git(repo,'init','-b','development');
  git(repo,'config','user.name','Test');
  git(repo,'config','user.email','test@example.invalid');
  git(repo,'config','commit.gpgsign','false');
  issue(repo,'capture');
  issue(repo,'export',{story:'P7'});
  plan(repo);
  commit(repo);
  if (gate) approve(repo);
  return repo;
}

function commit(dir) {
  git(dir,'add','.');
  git(dir,'commit','--allow-empty','-m','Synthetic test');
}

function manifest(repo,edit) {
  const file = join(repo,'docs/plans/release.json');
  const data = JSON.parse(readFileSync(file,'utf8'));
  edit(data);
  writeFileSync(file,JSON.stringify(data));
}

function approve(repo) {
  const approved = git(repo,'rev-parse','HEAD');
  manifest(repo,r => Object.assign(r,{phase:'build',approved,decision:'Fixture owner said yes'}));
}


test('the portable brief reflects the live product sources', () => {
  const brief = node(root,'brief');
  assert.match(brief,/blob\/[a-f0-9]{40}\/docs\/plans\/product-experience\.md/);
  assert.match(brief,/Next demo/);
  assert.match(brief,/0008/);
  assert.match(brief,/0009/);
});

test('a task brief carries the code design', t => {
  assert.match(node(setup(t),'brief',id('capture')),/P2 ·[\s\S]*Code design to build to[\s\S]*## Interfaces/);
});

test('a plan rejects shared edits, collisions, cycles and invalid inputs', t => {
  const repo = setup(t,{gate:false});
  assert.match(node(repo,'check'),/2 open team plans/);
  for (const [change,error] of [
    [{owns:'src/Capture.dart',status:'blocked'},/claimed by/],
    [{owns:'handoff.md'},/Shared file/],
    [{owns:'docs/product/vision.md'},/Shared file/],
    [{owns:'src/../handoff.md'},/exact repository paths/],
    [{owns:'src/*'},/exact repository paths/],
    [{topic:branch('capture')},/Reused team branch/],
    [{owns:'docs/design.md'},/Shared file/],
    [{owns:codeDesign},/Shared file/],
    [{owns:'uv.lock'},/Name this protected file/],
    [{owns:'db/other.sql'},/Name this protected file/],
    [{story:'PX'},/valid PRD story/],
    [{depends:'unknown'},/Unknown dependency/],
    [{depends:id('export')},/cycle/]
  ]) {
    issue(repo,'export',change);
    assert.throws(() => node(repo,'check'),error);
  }
  for (const owns of ['package.json','db/schema.sql','docs/architecture/overview.md']) {
    issue(repo,'export',{owns});
    assert.match(node(repo,'check'),/2 open/);
  }
});

function clones(t,options) {
  const repo = setup(t,options);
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

test('unapproved plans and open dependencies cannot be claimed', t => {
  const {repo,agents:[work]} = clones(t,{gate:false,plan:repo => issue(repo,'export',{depends:id('capture')})});
  assert.match(node(work,'board'),/READY FOR GATE 1[\s\S]*DESIGN .*capture/);
  assert.throws(() => node(work,'claim','agent'),/No matching/);
  approve(repo);
  commit(repo);
  git(repo,'push','origin','HEAD');
  assert.match(node(work,'board'),/AVAILABLE .*capture[\s\S]*WAITING .*export/);
  assert.throws(() => node(work,'claim','agent',id('export')),/No matching/);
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
    writeFileSync(path,readFileSync(path,'utf8').replace('status: todo','status: done\ndone: 2026-12-21\nactual: 0.5\ntime: measured\nreview: 0.2') +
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

test('worker may add to open files and split its own file, but not touch the files of others', t => {
  const {agents:[work]} = clones(t);
  node(work,'claim','agent',id('capture'));
  git(work,'fetch','origin');
  git(work,'switch','--track','origin/' + branch('capture'));
  appendFileSync(join(work,task('capture')),'\nUnderstanding: Record one weight.\n');
  mkdirSync(join(work,'words'));
  writeFileSync(join(work,'words/count.dart'),'// one cow');
  writeFileSync(join(work,'src/capture_sheet.dart'),'// split off');
  commit(work);
  node(work,'verify');
  for (const path of ['src/base.dart',file('export'),'src/pubspec.yaml','elsewhere.dart']) {
    writeFileSync(join(work,path),'// not mine');
    commit(work);
    assert.throws(() => node(work,'verify'),/Outside assignment/,path);
    git(work,'reset','--hard','HEAD~1');
  }
});

test('a claim still counts after a first part of the work was brought in', t => {
  const {agents:[work]} = clones(t);
  node(work,'claim','agent',id('capture'));
  git(work,'fetch','origin');
  git(work,'switch','--track','origin/' + branch('capture'));
  appendFileSync(join(work,task('capture')),'\nUnderstanding: Record one weight.\n');
  writeFileSync(join(work,file('capture')),'// first part');
  commit(work);
  git(work,'push','origin','HEAD','HEAD:development');
  git(work,'fetch','origin');
  writeFileSync(join(work,file('capture')),'// second part');
  commit(work);
  node(work,'verify');
  assert.match(node(work,'board'),/BUSY.*capture.*Claim/);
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

test('Gate 1 needs a covered, answered and complete plan', t => {
  const repo = setup(t,{gate:false});
  const path = join(repo,codeDesign);
  const config = join(repo,'tools/team.json');
  const refuse = (error,undo) => {
    assert.match(node(repo,'brief'),new RegExp('Before Gate 1: .*'+error.source));
    commit(repo);
    approve(repo);
    assert.throws(() => node(repo,'check'),error);
    manifest(repo,r => Object.assign(r,{phase:'design',approved:null,decision:null}));
    undo();
  };
  manifest(repo,r => r.questions = ['Who may export?']);
  refuse(/1 open question/,() => manifest(repo,r => r.questions = []));
  manifest(repo,r => r.checks.push({id:'B',check:'Reopen offline'}));
  refuse(/existing behaviour: B/,() => manifest(repo,r => r.checks[1].existing = 'Journal already reopens'));
  writeFileSync(path,codeText.replace('## Reliability\n\nFixture answer.','## Reliability\n\n<!-- What happens on a crash. -->'));
  refuse(/sections to fill: Reliability/,() => writeFileSync(path,codeText));
  manifest(repo,r => r.codeDesign = null);
  refuse(/no code design/,() => manifest(repo,r => r.codeDesign = codeDesign));
  const before = readFileSync(config,'utf8');
  writeFileSync(config,JSON.stringify({...JSON.parse(before),testEnvironment:null}));
  refuse(/no testEnvironment/,() => writeFileSync(config,before));
  assert.match(node(repo,'brief'),/READY FOR GATE 1/);
  commit(repo);
  approve(repo);
  assert.match(node(repo,'check'),/2 open/);
});

test('changes after Gate 1 need a new approval, untouched tasks keep going', t => {
  const {repo,agents:[a]} = clones(t);
  const publish = () => { commit(repo); git(repo,'push','origin','HEAD'); };
  issue(repo,'capture',{owns:'src/capture.dart src/wider.dart'});
  publish();
  assert.match(node(a,'board'),/STALE .*capture[\s\S]*AVAILABLE .*export/);
  assert.throws(() => node(a,'claim','dev',id('capture')),/No matching/);
  approve(repo);
  publish();
  assert.match(node(a,'board'),/AVAILABLE .*capture/);
  appendFileSync(join(repo,codeDesign),'\nA second module.\n');
  publish();
  assert.match(node(a,'board'),/STALE .*capture[\s\S]*STALE .*export/);
  approve(repo);
  manifest(repo,r => r.work.pop());
  assert.throws(() => node(repo,'check'),/Differs from the approved plan: work/);
  manifest(repo,r => r.work.push({task:id('export'),check:'A'}));
  manifest(repo,r => r.goal = 'Something wider');
  assert.throws(() => node(repo,'check'),/Differs from the approved plan: goal/);
});

test('design and scope lock override individual approvals and stale worker claims', t => {
  const {repo,agents:[a]} = clones(t,{gate:false,plan:dir => manifest(dir,r => r.work.pop())});
  const publish = () => { commit(repo); git(repo,'push','origin','HEAD'); };
  assert.match(node(a,'board'),/DESIGN .*capture[\s\S]*DEFERRED .*export/);
  assert.throws(() => node(a,'claim','dev'),/No matching/);
  approve(repo);
  publish();
  assert.throws(() => node(a,'claim','dev',id('export')),/No matching/);
  node(a,'claim','dev',id('capture'));
  git(a,'fetch','origin');
  git(a,'switch','--track','origin/'+branch('capture'));
  manifest(repo,r => Object.assign(r,{phase:'design',approved:null}));
  publish();
  git(a,'fetch','origin');
  assert.throws(() => node(a,'verify'),/No approved/);
});

test('testing pins a build, a failure allows only its repair, review needs every proof', t => {
  const {repo,agents:[a]} = clones(t,{plan:dir => manifest(dir,r => {
    r.work = [];
    r.checks = [{id:'A',check:'Match records',existing:'Already there'},{id:'B',check:'Reopen',existing:'Already there'}];
  })});
  const publish = () => { commit(repo); git(repo,'push','origin','HEAD'); };
  const pin = build => {
    const candidate = {commit:git(repo,'rev-parse','HEAD'),build,branch:'test/'+build};
    git(repo,'push','origin','HEAD:refs/heads/'+candidate.branch);
    manifest(repo,r => Object.assign(r,{phase:'test',candidate}));
    return candidate;
  };
  assert.match(node(a,'readiness'),/READY FOR TEST[\s\S]*Candidates run in: Local fixture/);
  let candidate = pin('demo-7');
  publish();
  assert.match(node(a,'readiness'),/\| TEST[\s\S]*0\/2 passed/);
  assert.throws(() => node(a,'claim','dev'),/No matching/);
  const result = (check,extra) => ({...candidate,check,status:'pass',evidence:'Test fixture',...extra});
  manifest(repo,r => r.results = [result('A',{build:'old'})]);
  assert.throws(() => node(repo,'check'),/Evidence/);
  manifest(repo,r => r.results = [result('A',{status:'fail'}),result('B')]);
  publish();
  assert.match(node(a,'readiness'),/BLOCKED/);

  manifest(repo,r => Object.assign(r,{phase:'build',candidate:null,results:[],
    work:[{task:id('capture'),check:'A',repair:true}]}));
  assert.throws(() => node(repo,'check'),/repair needs a recorded blocker/);
  manifest(repo,r => r.blockers = [{check:'B',issue:'Lost on reopen'}]);
  assert.throws(() => node(repo,'check'),/repair needs a recorded blocker/);
  manifest(repo,r => r.blockers = [{check:'A',issue:'0017 became 17'}]);
  publish();
  assert.match(node(a,'board'),/BLOCKED[\s\S]*AVAILABLE .*capture[\s\S]*DEFERRED .*export/);
  issue(repo,'capture',{status:'done\ndone: 2026-12-22'});
  writeFileSync(join(repo,file('capture')),'repaired');
  manifest(repo,r => r.blockers = []);
  publish();
  assert.match(node(a,'readiness'),/READY FOR TEST/);

  candidate = pin('demo-8');
  manifest(repo,r => r.results = ['A','B'].map(c => result(c)));
  publish();
  assert.match(node(a,'readiness'),/\| TEST[\s\S]*2\/2 passed[\s\S]*Structure check: pending/);
  manifest(repo,r => r.candidate.structure = 'Matches the code design');
  publish();
  assert.match(node(a,'readiness'),/Phase: review \| READY FOR REVIEW/);
  manifest(repo,r => r.checks[0].check = 'Changed');
  assert.throws(() => node(repo,'check'),/Differs from the approved plan/);
  manifest(repo,r => r.checks[0].check = 'Match records');
  writeFileSync(join(repo,file('capture')),'the next release');
  publish();
  assert.match(node(a,'readiness'),/READY FOR REVIEW/);
  git(repo,'push','origin','HEAD:refs/heads/'+candidate.branch);
  assert.throws(() => node(a,'readiness'),/Candidate changed/);
  manifest(repo,r => delete r.candidate.branch);
  assert.throws(() => node(repo,'check'),/Name the fixed test branch/);
});

test('app code gathers on the build branch while the owner reads the log on development', t => {
  const {repo,agents:[work]} = clones(t);
  const config = JSON.parse(readFileSync(join(repo,'tools/team.json'),'utf8'));
  writeFileSync(join(repo,'tools/team.json'),JSON.stringify({...config,buildBranch:'feature/version',open:['stockman/test/path_test.dart']}));
  const issued = readFileSync(join(repo,task('capture')),'utf8');
  writeFileSync(join(repo,task('capture')),issued.replace('owns: '+file('capture'),'owns: '+file('capture')+' docs/build-log/capture.md'));
  mkdirSync(join(repo,'docs/build-log'));
  writeFileSync(join(repo,'docs/build-log/README.md'),'# Build log\n\nWhat was built.\n');
  commit(repo);
  const release = JSON.parse(readFileSync(join(repo,'docs/plans/release.json'),'utf8'));
  writeFileSync(join(repo,'docs/plans/release.json'),JSON.stringify({...release,approved:git(repo,'rev-parse','HEAD')}));
  commit(repo);
  git(repo,'push','origin','development','development:feature/version');
  git(work,'fetch','origin');
  git(work,'reset','--hard','origin/feature/version');
  assert.match(node(work,'claim','builder',id('capture')),/feature\/version: /);
  git(work,'fetch','origin');
  git(work,'switch','--track','origin/'+branch('capture'));
  writeFileSync(join(work,file('capture')),'// synthetic');
  mkdirSync(join(work,'stockman/test'),{recursive:true});
  writeFileSync(join(work,'stockman/test/path_test.dart'),'// an open test');
  mkdirSync(join(work,'docs/build-log'),{recursive:true});
  writeFileSync(join(work,'docs/build-log/capture.md'),'---\ntitle: Capture\nsummary: A tag can be saved.\nupdated: 2026-12-22\n---\n\nDone.\n');
  mkdirSync(join(work,'docs/build-log/pictures'));
  writeFileSync(join(work,'docs/build-log/pictures/capture-tag.png'),'synthetic picture');
  const path = join(work,task('capture'));
  writeFileSync(path,readFileSync(path,'utf8').replace('status: todo','status: done\ndone: 2026-12-22\nactual: 0.5')+
    '\nUnderstanding: Save a tag.\nEvidence: Saved 0017.\nNext: Nothing.\n');
  commit(work);
  assert.throws(() => node(work,'ready'),/hours it really took/);
  writeFileSync(path,readFileSync(path,'utf8').replace('actual: 0.5','actual: 0.5\ntime: measured'));
  commit(work);
  assert.match(node(work,'ready'),/Scope verified/);
  assert.throws(() => node(work,'log',id('capture')),/Bring the finished task/);
  git(work,'push','origin','HEAD:feature/version');
  // Someone else changes development meanwhile. Both stay.
  writeFileSync(join(repo,'docs/note.md'),'A plan.');
  commit(repo);
  git(repo,'push','origin','development');
  assert.match(node(work,'log',id('capture')),/on development/);
  git(repo,'fetch','origin');
  const shown = p => git(repo,'show','origin/development:'+p);
  assert.match(shown('docs/build-log/README.md'),/What was built\.\n\n\| Task .*\n.*\n\| \[Capture\]\(capture\.md\) \| A tag can be saved\. \| 2026-12-22 \|/);
  assert.match(shown(task('capture')),/status: done/);
  assert.equal(shown('docs/note.md'),'A plan.');
  assert.equal(shown('docs/build-log/pictures/capture-tag.png'),'synthetic picture');
  assert.equal(git(repo,'ls-tree','--name-only','origin/development',file('capture')),'');
  assert.match(node(work,'board'),/Recently completed on feature\/version:\n.*capture/);
});
