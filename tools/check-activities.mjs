// Exercise the actual offline HTML, with no backend, package download or farm data.
import { strict as assert } from 'node:assert';
import { execFileSync } from 'node:child_process';
import { mkdtempSync, readFileSync, writeFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';

const html = readFileSync(new URL('../design-lab/activities/stockman-activities.html', import.meta.url), 'utf8');
function exercise(){
  const check = (condition,label) => {if (!condition) throw Error(label);};
  const click = (cmd,id) => {
    const button = [...document.querySelectorAll('[data-cmd]')].find(el=>
      el.dataset.cmd===cmd && (id===undefined || el.dataset.id===id));
    check(button,'Missing button '+cmd+' '+id);
    button.click();
    check(document.documentElement.scrollWidth<=innerWidth,'Page overflow after '+cmd);
  };
  const rejects = (f,label) => {
    let threw=false;
    try { f(); } catch { threw=true; }
    check(threw,label);
  };
  const clean = fresh();
  rejects(()=>startSession(clean,[]),'No jobs');
  rejects(()=>startSession(clean,[{id:'mass',v:1,values:[]}],[sample[0],sample[0]]),'Duplicate IDs');
  click('setup');
  $('pick-vac').click();
  click('start');
  check(db.sessions.length===0 && $('error').textContent.includes('Product'),'Missing session details');
  $('field-vac-0').value='Sample product';
  $('field-vac-1').value='Lot X';
  click('start');
  const original = session;
  $('query').value='17';
  $('query').oninput();
  check($('animals').querySelector('button').dataset.id==='b','Exact match first');
  check($('animals').querySelectorAll('button').length===2,'Do not collapse leading zeros');
  click('animal','a');
  $('raw').value='-2';
  click('record');
  check(!session.events.length,'Invalid weight saved');
  $('raw').value='348,5';
  click('record');
  check(session.events[0].value===348500 && tally(session,'vac').done===0,'Independent activities');
  check(!document.querySelector('[data-cmd=finish]'),'Premature finish');
  rejects(()=>record(session,'a','mass',{raw:'348.5'}),'Double submission');
  rejects(()=>record(session,'outside','vac'),'Outside roster');
  rejects(()=>finish(session),'Close incomplete session');
  click('skip');
  check(session.events.length===1,'Skip needs reason');
  $('skip').value='Needs follow-up';
  click('skip');
  check(tally(session,'vac').skipped===1 && tally(session,'vac').done===0,'Skip counted as done');
  click('job','mass');
  $('raw').value='344';
  click('record');
  check(session.events.length===2,'Correction requires reason');
  $('reason').value='Copied wrong figure';
  click('record');
  check(outcome(session,'a','mass').previous===1 && tally(session,'mass').done===1,'Correction chain');
  click('home');
  click('edit','mass');
  $('name').value='Weigh calves';
  $('note').click();
  click('saveTemplate');
  check(db.templates[0].v===2 && original.jobs[0].name==='Weigh','Template changed a live session');
  click('reuse',String(original.number));
  check($('pick-vac').checked && !$('field-vac-1').value, 'Reuse must clear the batch');
  click('up','vac');
  $('field-vac-0').value='New sample';
  $('field-vac-1').value='Y';
  click('start');
  check(session.jobs[0].id==='vac' && session.jobs[1].v===2 && !session.events.length,'New order and revision');
  check(original.jobs[0].id==='mass' && original.jobs[1].sharedValues[1].value==='Lot X','Old values changed');
  click('home');
  click('open',String(original.number));
  click('animal','b');
  $('raw').value='330';
  click('record');
  click('record','vac');
  check(tally(session,'vac').done===1 && remaining(session,'b')===0,'Explicit vaccination');
  click('review');
  check(document.querySelector('table').textContent.includes('344 kg'),'Missing corrected result');
  check(!document.querySelector('[data-cmd=finish]'),'Outstanding animals');
  click('home');
  click('edit','');
  $('name').value='Inspect hooves';
  $('kind').value='choice';
  $('kind').onchange();
  $('options').value='OK,ok';
  click('saveTemplate');
  check(db.templates.length===3,'Duplicate choices');
  $('options').value='OK,Recheck';
  click('saveTemplate');
  const id=db.templates.at(-1).id;
  click('setup');
  $('pick-mass').click();
  $('pick-'+id).click();
  click('start');
  for(const a of sample){
    click('animal',a.id);
    $('raw').value='OK';
    click('record');
    click('list');
  }
  click('review');
  click('finish');
  const completed=session;
  check(completed.closed && tally(completed,id).done===4,'Custom job');
  rejects(()=>record(completed,'a',id,{raw:'Recheck',previous:1,reason:'test'}),'Closed session');
  click('home');
  click('edit',id);
  $('options').value='Sound,Recheck';
  click('saveTemplate');
  check(completed.jobs[0].options[0]==='OK','Closed snapshot');
  if(!$('storage').textContent.includes('cannot store')){
    const saved=JSON.parse(localStorage.getItem(storeKey));
    check(saved.sessions[0].closed && saved.sessions.at(-1).events.length===5,'Persisted sample');
  }
  document.body.textContent='ACTIVITY_TRIAL_OK';
}

const dir=mkdtempSync(join(tmpdir(),'stockman-trial-'));
try{
  const file=join(dir,'trial.html');
  const script='<script>try { ('+exercise.toString()+')() } catch(e) { document.body.textContent="FAILED "+e.stack }</script>';
  const trial=html.replace('</body>',()=>script+'</body>');
  for (const width of [360, 1100]) {
    // Give the page an exact viewport even on Chrome versions with a minimum window size.
    const encoded=trial.replaceAll('&','&amp;').replaceAll('"','&quot;');
    writeFileSync(file,'<!doctype html><body><iframe width="'+width+'" height="820" onload="document.body.textContent=this.contentWindow.innerWidth+\':\'+this.contentDocument.body.textContent.trim().slice(0,450)" srcdoc="'+encoded+'"></iframe></body>');
    const output=execFileSync(process.env.CHROME || 'google-chrome',[
      '--headless','--disable-gpu','--disable-background-networking','--no-first-run',
      '--user-data-dir='+join(dir,'profile-'+width),'--window-size='+width+',820',
      '--dump-dom',pathToFileURL(file).href
    ],{encoding:'utf8',timeout:30000,stdio:['ignore','pipe','pipe']});
    const body=output.split('<body>')[1]?.split('</body>')[0].trim();
    assert.equal(body?.slice(0,450),width+':ACTIVITY_TRIAL_OK','Trial failed at '+width+'px: '+body?.slice(0,450));
    console.log('Activity trial passed at '+width+'px');
  }
} finally {
  rmSync(dir,{recursive:true,force:true,maxRetries:3});
}
