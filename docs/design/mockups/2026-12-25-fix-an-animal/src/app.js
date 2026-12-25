{
// ---------- the farm ----------
const COLOURS={blue:['#BFD6E4','#7FA6BC','#17303F'],yellow:['#F6DA7C','#CFA93A','#40300A'],green:['#C2D9A4','#8DAF66','#23360F'],white:['#FFFFFF','#8C9A78','#1D2414']};
const KINDS=['cow','heifer','bull','steer','heifer calf','bull calf'],BREEDS=['Bonsmara','Angus','Nguni','Brahman'],MONTHS=['January','February','March','April','May','June','July','August','September','October','November','December'];
const REASONS=['Wrong animal','Filled in wrong','Did not happen','Entered twice'];
const fresh=()=>({herd:[
 {tag:'0009',colour:'yellow',kind:'cow',breed:'Bonsmara',group:'1',camp:'Ridge',kg:512},
 {tag:'0014',colour:'green',kind:'heifer',breed:'Bonsmara',group:'1',camp:'Ridge',kg:318},
 {tag:'17',colour:'yellow',kind:'heifer',breed:'Angus',group:'1',camp:'Ridge',kg:312},
 {tag:'0017',colour:'blue',kind:'heifer',breed:'Angus',group:'1',camp:'Ridge',kg:334,hist:[
  {id:'treat',day:'Yesterday',title:'Treated, lame',lines:['6.5 ml Sample LA','No slaughter until 7 Jan'],by:'Ben, 16:40',until:'7 Jan'},
  {id:'move',day:'2 Dec',title:'Moved to Group 1',lines:['From Group 3'],by:'Anna, 09:12'},
  {id:'weigh',day:'12 Nov',title:'Weighed',lines:['334 kg'],by:'Ben, 10:05',session:'Group 1, 12 Nov'},
  {id:'birth',day:'14 Sep',title:'Gave birth',lines:['Heifer calf, 0412'],by:'Anna, 07:30',stuck:'0412 was weighed on 2 December, so this birth can\'t be taken back.'},
  {id:'join',day:'8 Oct 2024',title:'Joined the herd',lines:[],by:'Anna',stuck:'0017 has other work recorded, so joining can\'t be taken back.'}]},
 {tag:'0021',colour:'blue',kind:'cow',breed:'Bonsmara',group:'2',camp:'Hill',kg:467},
 {tag:'204',colour:'green',kind:'bull',breed:'Bonsmara',group:'2',camp:'Hill',kg:812},
 {tag:'0412',colour:'white',kind:'heifer calf',breed:'Bonsmara',group:'1',camp:'Ridge',kg:148}]});
const FIELDS={kind:'Kind',breed:'Breed',born:'Born',mother:'Mother',father:'Father',colour:'Tag colour'};
const NAMES=['Card','Correct','Record'];
const S={v:0,farm:[fresh(),fresh(),fresh()]};
let U={};                                   // what is open on the screen now
const F=()=>S.farm[S.v],A=()=>F().herd.find(a=>a.tag=='0017');
const esc=s=>String(s).replace(/[&<>"']/g,c=>'&#'+c.charCodeAt()+';'),up=s=>s[0].toUpperCase()+s.slice(1),same=(a,b)=>JSON.stringify(a??null)==JSON.stringify(b??null);
const bornW=b=>!b?'Not known':[b.d,b.m&&MONTHS[b.m-1],b.y].filter(Boolean).join(' ');
const words=(f,v)=>f=='born'?bornW(v):v?(f=='kind'||f=='colour'?up(v):v):'Not known';
const what=a=>`${a.breed||''} ${a.kind}`.trim();
const until=a=>a.hist?.find(h=>h.until&&!h.back)?.until;
const tag=(t,c,w=46)=>{const[f,e,n]=COLOURS[c];return `<svg class="tg" width="${w}" height="${w*55/60}" viewBox="0 0 60 55" aria-hidden="true"><path d="M17 2H43L58 15V49a4 4 0 0 1-4 4H6a4 4 0 0 1-4-4V15z" fill="${f}" stroke="${e}" stroke-width="1.5"/><circle cx="30" cy="10" r="3.2" fill="#fff" stroke="${e}"/><text x="30" y="37" text-anchor="middle" font-family="Roboto,sans-serif" font-weight="700" font-size="${t.length>3?19:22}" fill="${n}">${esc(t)}</text></svg>`};
const IC={x:'M6 6l12 12M18 6L6 18',back:'M20 12H5M11 5l-7 7 7 7',go:'M9 5l7 7-7 7',find:'M10.500 4a6.500 6.500 0 1 0 0 13 6.500 6.500 0 0 0 0-13zM15.500 15.500L21 21',treat:'M9 4h6v5h5v6h-5v5H9v-5H4V9h5z',tag:'M8 4h8l4 4v12H4V8zM12 8v.1',swap:'M4 8h15l-4-4M20 16H5l4 4',flag:'M6 21V4h11l-2 4 2 4H6',plus:'M12 4a8 8 0 1 0 0 16 8 8 0 0 0 0-16zM12 8v8M8 12h8',sell:'M4 4h8l9 9-8 8-9-9zM8 8v.1',q:'M12 4a8 8 0 1 0 0 16 8 8 0 0 0 0-16zM10 10a2 2 0 1 1 2 2.500V14M12 16.500v.1',min:'M12 4a8 8 0 1 0 0 16 8 8 0 0 0 0-16zM8 12h8',pen:'M4 20l1-5L16 4l4 4L9 19zM14 6l4 4'};
const ic=(n,s=24)=>`<svg width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${IC[n]}"/></svg>`;
const X=`<button class="x" data-do="close" aria-label="Close">${ic('x')}</button>`;

// ---------- the same parts in every version ----------
const chips=(f,list,v)=>`<div class="chs">${list.map(([k,w])=>`<button data-do="set" data-f="${f}" data-v="${esc(k)}" aria-pressed="${v==k}">${esc(w)}</button>`).join('')}</div>`;
const parents=(f,typed='')=>F().herd.filter(a=>a.tag!='0017'&&a.tag.includes(typed)&&(f=='father'?a.kind=='bull':a.kind=='cow'));
const born=(b={},plain)=>{const y=[];for(let i=2026;i>2009;i--)y.push(i);const op=(l,v,n)=>`<option value="">${n}</option>`+l.map(([k,w])=>`<option value="${k}" ${v==k?'selected':''}>${w}</option>`).join(''),
 one=(p,t,h,off)=>`<label>${plain?'':t}<select data-born="${p}" aria-label="${t}" ${off?'disabled':''}>${h}</select></label>`,none='–';b=b||{};
 return `<div class="sel">${one('y','Year',op(y.map(i=>[i,i]),b.y,plain?'Year':'Choose'))}${one('m','Month',op(MONTHS.map((m,i)=>[i+1,m]),b.m,plain?'Month':none),!b.y)}${one('d','Day',op([...Array(new Date(b.y||2024,b.m||1,0).getDate())].map((_,i)=>[i+1,i+1]),b.d,plain?'Day':none),!b.m)}</div>`};
const parentPick=(f,v)=>`<input class="find" id="find" inputmode="numeric" autocomplete="off" placeholder="Type the tag" aria-label="Tag of the ${f}" value="${esc(U.typed||'')}"><div class="par" id="par">${parentTags(f,v)}</div>`;
const parentTags=(f,v)=>parents(f,U.typed||'').map(a=>`<button data-do="set" data-f="${f}" data-v="${a.tag}" aria-pressed="${v==a.tag}">${tag(a.tag,a.colour,52)}${up(a.kind)}</button>`).join('')||`<p class="was">No ${f=='father'?'bull':'cow'} with this tag</p>`;
const editor=(f,v)=>({kind:()=>chips(f,KINDS.map(k=>[k,up(k)]),v),breed:()=>chips(f,[...BREEDS.map(b=>[b,b]),['mix','A mix'],['','Not sure']],v),born:()=>born(v),mother:()=>parentPick(f,v),father:()=>parentPick(f,v),
 colour:()=>`<div class="dots">${Object.keys(COLOURS).map(c=>`<button data-do="set" data-f="colour" data-v="${c}" aria-label="${up(c)}" aria-pressed="${v==c}">${tag('','' +c,42)}</button>`).join('')}</div>`})[f]();
const sayNew=(f,v)=>({kind:`0017 is a ${v}`,breed:v?`0017 is ${/^[AEIOU]/.test(v)?'an':'a'} ${v}`:'The breed is not known',born:`0017 was born ${v?.d?'on ':'in '}${bornW(v)}`,mother:`${v} is the mother of 0017`,father:`${v} is the father of 0017`,colour:`0017 has a ${v} tag`})[f];

// ---------- saving ----------
const keep=()=>JSON.stringify(F().herd);
function toast(t,undo){U.toast={t,undo};clearTimeout(toast.h);toast.h=setTimeout(()=>{U.toast=null;document.querySelector('#ph .toast')?.remove()},7000)}
function correct(ch){const a=A(),was=keep(),l=Object.entries(ch).map(([f,v])=>`${FIELDS[f]} was ${words(f,a[f]).toLowerCase()==='not known'?'not known':words(f,a[f])}, now ${words(f,v)}`);Object.assign(a,ch);a.hist.unshift({id:'c'+Date.now(),day:'Today',title:'Details corrected',lines:l,by:'Anna, now',fix:1});return{was,n:l.length}}
function takeBack(id,why){const was=keep(),h=A().hist.find(h=>h.id==id);h.back=why;return{was}}
const DONE=()=>{const a=A(),b=a.born||{};return[a.kind=='cow'&&a.breed=='Bonsmara',b.y==2021&&b.m==9&&!b.d,a.mother=='0009',!!a.hist.find(h=>h.id=='treat').back]};

// ---------- the herd behind it ----------
const herd=()=>`<div class="hd"><span>Herd</span>${ic('find')}</div><div class="scr"><div class="heads"><i style="font-style:normal">Tag</i><i style="font-style:normal">Kind</i><i style="font-style:normal">Group</i><i style="font-style:normal">Weight</i></div>${F().herd.map(a=>`<button class="row" data-do="animal" data-t="${a.tag}">${tag(a.tag,a.colour,50)}<span><b>${up(a.kind)}</b><small>${a.breed||'Breed not known'}</small></span><span><b>Group ${a.group}</b><small>${a.camp}</small></span><span><b>${a.kg}</b>${until(a)?'<small class="warn">Treated</small>':'<small>kg</small>'}</span></button>`).join('')}</div>`;
const top=(a)=>`<div class="top">${tag(a.tag,a.colour,64)}<div><b>${what(a)}</b><small>Group ${a.group}, ${a.camp}</small><small class="warn" style="font-weight:700">0017, not 17</small></div><i class="face"></i>${X}</div>`;
const notice=a=>until(a)?`<p class="note">No slaughter until ${until(a)}</p>`:'';
const JOBS=[['Treat','treat'],['New tag','tag'],['Change group','swap'],['Remind me','flag'],['Birth','plus'],['Sell','sell'],['Missing','q'],['Death','min']];
const jobs=x=>`<div class="grid">${JOBS.map(([n,i])=>`<button data-do="other">${ic(i,22)}${n}</button>`).join('')}${x||''}</div>`;

// ---------- 1, everything stays on the card ----------
function v1(){const a=A();return `<div class="veil"></div><div class="pop">${top(a)}<div class="in" id="in">${notice(a)}${jobs()}
<p class="sec">Details</p>${Object.keys(FIELDS).map(f=>{const o=U.f==f,v=o&&'val'in U?U.val:a[f],ch=o&&'val'in U&&!same(v,a[f]);return `<button class="ln ${o?'open':''}" data-do="field" data-f="${f}" aria-expanded="${o}"><span>${FIELDS[f]}</span><b>${words(f,a[f])}</b><i class="do" style="font-style:normal">${o?'Close':a[f]?'Change':'Add'}</i></button>${o?`<div class="ed">${editor(f,v)}${ch?`<p class="was">Was ${words(f,a[f]).toLowerCase()=='not known'?'not known':words(f,a[f])}, now <b>${words(f,v)}</b></p><button class="p" data-do="save1">${sayNew(f,v)}</button>`:''}</div>`:''}`}).join('')}
<p class="sec">History</p>${a.hist.map(h=>{const o=U.h==h.id;return `<button class="ln ${o?'open':''} ${h.back?'gone':''}" data-do="entry" data-id="${h.id}" aria-expanded="${o}"><span>${h.day}</span><span><b>${h.title}</b>${h.lines.map(l=>`<small class="w">${l}</small>`).join('')}${h.back?`<small>Taken back, ${h.back.toLowerCase()}</small>`:''}</span><span></span></button>${o?`<div class="ed"><p class="was" style="margin-top:0">Recorded by ${h.by}</p>${wrong(h)}</div>`:''}`}).join('')}</div></div>`}
const wrong=h=>h.back||h.fix?'':h.stuck?`<p>${h.stuck}</p>`:h.session?`<p>A weight is changed in its session.</p><button class="t" data-do="other">Open ${h.session}</button>`:!U.wrong?`<button class="p" style="background:#fff;color:var(--main);border:1px solid var(--edge)" data-do="iswrong">This is wrong</button>`:`<p class="was" style="margin-top:0">What is wrong?</p>${chips('why',REASONS.map(r=>[r,r]),U.why)}${h.until?`<p class="was warn">No slaughter until ${h.until} goes too</p>`:'<p class="was"></p>'}<button class="p" data-do="back" ${U.why?'':'disabled'}>${U.why?'Take this back for 0017':'Choose what is wrong'}</button>`;

// ---------- 2, one button that asks what is wrong ----------
function v2(){const a=A(),miss=Object.keys(FIELDS).filter(f=>!a[f]);let body;
if(!U.st)body=`${notice(a)}${jobs(`<button class="cor" data-do="step" data-s="list">${ic('pen',22)}Correct</button>`)}${miss.length?`<p class="ln" style="display:block;line-height:1.35"><span style="color:var(--quiet)">Not known yet: ${miss.map(f=>FIELDS[f].toLowerCase().replace('born','birth date')).join(', ')}</span></p>`:`<p class="ln" style="display:block">Born ${bornW(a.born)}, mother ${a.mother}, father ${a.father}</p>`}${a.born&&miss.length?`<p class="ln" style="display:block">Born ${bornW(a.born)}${a.mother?', mother '+a.mother:''}</p>`:''}${a.hist.map(h=>`<div class="ln ${h.back?'gone':''}"><span>${h.day}</span><span><b>${h.title}</b>${h.lines.map(l=>`<small class="w">${l}</small>`).join('')}${h.back?`<small>Taken back, ${h.back.toLowerCase()}</small>`:''}</span></div>`).join('')}`;
else{const head=t=>`<div style="display:flex;align-items:center;border-bottom:1px solid var(--rule)"><button class="x" data-do="stepback" aria-label="Back">${ic('back')}</button><b style="font-size:18px">${t}</b></div>`,go=(d,b,s)=>`<button class="pickl" ${d}><span><b>${b}</b><small>${s}</small></span>${ic('go',20)}</button>`;
if(U.st=='list')body=head('Correct 0017')+`<div class="ask" style="padding-bottom:6px"><h2 style="margin:0">What is wrong or missing?</h2></div>${Object.keys(FIELDS).map(f=>go(`data-do="step" data-s="field" data-f="${f}"`,FIELDS[f].replace('Born','Birth date'),words(f,a[f]))).join('')}<p class="sec" style="padding-left:16px">Something that was recorded</p>${a.hist.filter(h=>!h.back&&!h.fix).map(h=>go(`data-do="step" data-s="entry" data-id="${h.id}"`,h.title,[h.day,...h.lines].join(', '))).join('')}`;
if(U.st=='field'){const f=U.f,v='val'in U?U.val:a[f],q={kind:'What is 0017?',breed:'Which breed is 0017?',born:'When was 0017 born?',mother:'Who is the mother of 0017?',father:'Who is the father of 0017?',colour:'Which colour is the tag?'}[f],l={kind:KINDS.map(k=>[k,up(k)]),breed:[...BREEDS.map(b=>[b,b]),['mix','A mix of breeds'],['','Not sure']]}[f];
 body=head('Correct 0017')+`<div class="ask"><h2>${q}</h2>${l?`<div class="big">${l.map(([k,w])=>`<button data-do="set" data-f="${f}" data-v="${k}" aria-pressed="${same(a[f]||'',k)}">${w}${same(a[f]||'',k)?'<small style="color:inherit">What the app says now</small>':''}</button>`).join('')}</div>`:editor(f,v)}${f=='born'?`<p class="was">Only the year is fine too.</p><button class="p" data-do="look" ${v?.y&&!same(v,a[f])?'':'disabled'}>${v?.y?'Next':'Choose the year'}</button>`:''}</div>`}
if(U.st=='entry'){const h=a.hist.find(h=>h.id==U.h);body=head('Correct 0017')+`<div class="ask"><h2>${h.title}</h2><p>${[h.day,...h.lines].join(', ')}</p><p class="was">Recorded by ${h.by}</p>${h.stuck?`<p>${h.stuck}</p>`:h.session?`<p>A weight is changed in its session.</p><button class="t" data-do="other">Open ${h.session}</button>`:`<p style="font-weight:500;margin:14px 0 8px">What is wrong with it?</p><div class="big">${REASONS.map(r=>`<button data-do="set" data-f="why" data-v="${r}">${r}</button>`).join('')}</div>`}</div>`}}
return `<div class="veil"></div><div class="pop">${top(a)}<div class="in" id="in">${body}</div></div>${U.look?lastLook(a):''}`}
const lastLook=a=>{const id=`<div style="display:flex;gap:14px;align-items:center">${tag(a.tag,a.colour,72)}<div><b>${what(a)}</b><br><span class="was">Group ${a.group}, ${a.camp}</span><br><b class="warn">0017, not 17</b></div></div>`;if(U.st=='entry'){const h=a.hist.find(h=>h.id==U.h);return `<div class="veil"></div><div class="sheet"><h2>Take back “${h.title}”?</h2>${id}<div class="swap" style="display:block;text-align:left"><s>${[h.day,...h.lines].join(', ')}</s><p style="margin-top:6px">${U.why}</p></div>${h.until?`<p class="warn" style="font-weight:500;margin-bottom:12px">No slaughter until ${h.until} goes too</p>`:''}<button class="p" data-do="back">Yes, take it back for 0017</button><button class="t" data-do="unlook">Not yet</button></div>`}
return `<div class="veil"></div><div class="sheet"><h2>${sayNew(U.f,U.val)}?</h2>${id}<div class="swap"><span><small>Was</small><s>${words(U.f,a[U.f])}</s></span>${ic('go',22)}<span><small>Now</small><b>${words(U.f,U.val)}</b></span></div><button class="p" data-do="save1">Yes, change it for 0017</button><button class="t" data-do="unlook">Not yet</button></div>`};

// ---------- 3, the whole record on one page ----------
const draft=()=>U.d||(U.d={}),outs=()=>U.o||(U.o={});
function v3(){const a=A(),d=draft(),o=outs(),opt=(l,v)=>l.map(([k,w])=>`<option value="${esc(k)}" ${(v||'')==k?'selected':''}>${esc(w)}</option>`).join(''),
 list={kind:KINDS.map(k=>[k,up(k)]),breed:[['','Not known'],...BREEDS.map(b=>[b,b])],mother:[['','Not known'],...parents('mother').map(p=>[p.tag,p.tag])],father:[['','Not known'],...parents('father').map(p=>[p.tag,p.tag])],colour:Object.keys(COLOURS).map(c=>[c,up(c)])},
 fld=f=>{const ch=f in d,v=ch?d[f]:a[f];return `<label class="fld ${ch?'ch':''} ${f=='born'?'w2':''} ${['breed','father'].includes(f)?'r':''}"><span>${FIELDS[f]}</span>${ch?`<s>${words(f,a[f])}</s>`:''}${f=='born'?born(v,1):`<select data-d="${f}">${opt(list[f],v)}</select>`}</label>`},
 n=Object.keys(d).length+Object.keys(o).length,wait=Object.values(o).some(w=>!w);
return `<div class="pg"><div class="in" id="in"><div class="hero"><button class="x" data-do="close" aria-label="Back">${ic('back')}</button>${tag(a.tag,a.colour,82)}<div><b>${what(a)}</b>Group ${a.group}, ${a.camp}. Not 17.</div></div>${until(a)?`<p class="note" style="margin-top:28px;border-top:1px solid var(--rule)">No slaughter until ${until(a)}</p>`:'<p style="height:8px"></p>'}
<div class="acts">${JOBS.map(([n])=>`<button data-do="other">${n}</button>`).join('')}</div>
<div class="pap" style="margin-top:0">${['kind','breed','born','mother','father','colour'].map(fld).join('')}<div class="fld r"><span>Weight</span><b style="font-weight:500;font-size:17px;line-height:34px">${a.kg} kg</b></div></div>
${a.hist.map(h=>{const out=h.id in o;return `<div class="bk ${out||h.back?'out':''}"><span>${h.day}</span><div><b>${h.title}</b>${h.lines.map(l=>`<small class="w">${l}</small>`).join('')}<small>${h.back?`Taken back, ${h.back.toLowerCase()}`:h.by}</small></div>${h.back||h.fix||h.stuck||h.session?'<i></i>':`<button class="cr" data-do="cross" data-id="${h.id}">${out?'Keep':'Wrong'}</button>`}${out?`<div class="why"><select data-o="${h.id}" aria-label="What is wrong"><option value="">What is wrong?</option>${opt(REASONS.map(r=>[r,r]),o[h.id])}</select>${h.until?`<small class="warn" style="font-weight:500;margin-top:4px">No slaughter until ${h.until} goes too</small>`:''}</div>`:''}</div>`}).join('')}</div>
${n?`<div class="foot"><button class="p" data-do="saveall" ${wait?'disabled':''}>${wait?'Choose what is wrong':`Save ${n==1?'1 correction':n+' corrections'} for 0017`}</button><button class="t" data-do="drop">Leave it as it was</button></div>`:''}</div>`}

// ---------- drawing ----------
const ph=document.getElementById('ph'),$=i=>document.getElementById(i);
function draw(to){const at=$('in')?.scrollTop||0;ph.innerHTML=herd()+(U.open?[v1,v2,v3][S.v]():'')+(U.toast?`<div class="toast" role="status"><span>${U.toast.t}</span>${U.toast.undo?'<button data-do="undo">Undo</button>':''}</div>`:'');
 if(U.still)for(const e of ph.querySelectorAll('.pop,.pg,.veil'))e.style.animation='none';U.still=U.open;
 if($('in'))$('in').scrollTop=to??at;around()}
function around(){$('vers').innerHTML=NAMES.map((n,i)=>`<button data-ver="${i}" aria-pressed="${S.v==i}">${i+1} ${n}</button>`).join('');
 $('about').textContent=['Version 1. Everything stays on the card. Tap a line and it opens in place.','Version 2. One button, Correct, asks what is wrong and takes you there one question at a time.','Version 3. The animal gets a page of its own. Every field is open, wrong things are crossed out, and you save once.'][S.v];
 const d=DONE();$('todo').innerHTML=['0017 is a Bonsmara cow. The app says Angus heifer.','She was born in September 2021. You don\'t know the day.','Her mother is 0009.','Yesterday\'s treatment was for 17, not for her.'].map((t,i)=>`<li class="${d[i]?'ok':''}">${t}</li>`).join('');
 const n=d.filter(Boolean).length;$('goj').textContent=n?`${n} of 4 done`:'What to try'}
const open=()=>{U={open:1,toast:U.toast,still:U.still}};
const said=(t,r)=>{const was=r.was;toast(t,()=>{F().herd=JSON.parse(was);open();U.toast=null;toast('Undone');draw()})};
const DO={
 animal(e){if(e.t!='0017'){toast('In this round only 0017 opens');return draw()}U={open:1};draw(0)},
 close(){if(S.v==2&&(Object.keys(U.d||{}).length||Object.keys(U.o||{}).length)){toast('Save or leave it as it was first');return draw()}U={toast:U.toast};draw()},
 other(){toast('This works as it does today');draw()},
 field(e){const s=U.f==e.f;open();if(!s)U.f=e.f;draw();if(!s)see('[data-f="'+e.f+'"].ln')},
 entry(e){const s=U.h==e.id;open();if(!s)U.h=e.id;draw();if(!s)see('[data-id="'+e.id+'"].ln')},
 iswrong(){U.wrong=1;draw();see('.ed')},
 set(e){if(e.v=='mix'){toast('Opens the page with eight parts, as it is today');return draw()}if(e.f=='why')U.why=e.v;else{U.val=e.v||null}if(S.v==1){if(e.f!='why'&&same(U.val,A()[e.f])){return DO.stepback()}U.look=1;U.toast=null}draw();if(!S.v)see('.ed')},
 save1(){const f=U.f,v=U.val,r=correct({[f]:v});open();if(S.v==1)U.st='list';said(sayNew(f,v),r);draw()},
 back(){const h=A().hist.find(h=>h.id==U.h),r=takeBack(U.h,U.why);open();said(`${h.title.split(',')[0]} is taken back`,r);draw(S.v==1?0:undefined)},
 step(e){const k=U.toast;open();U.toast=k;U.st=e.s;U.f=e.f;U.h=e.id;draw(0)},stepback(){const l=U.st=='list';open();if(!l)U.st='list';draw(0)},look(){U.look=1;U.toast=null;draw()},unlook(){U.look=0;draw()},
 cross(e){const o=outs();e.id in o?delete o[e.id]:o[e.id]='';draw()},drop(){open();draw()},
 saveall(){const was=keep(),d=U.d,o=U.o||{},n=Object.keys(d).length+Object.keys(o).length;for(const id in o)takeBack(id,o[id]);if(Object.keys(d).length)correct(d);open();said(`${n==1?'1 correction':n+' corrections'} saved for 0017`,{was});draw(0)},
 undo(){U.toast.undo()}};
const see=q=>{const e=ph.querySelector(q),i=$('in');if(!e||!i)return;const b=(e.nextElementSibling?.classList.contains('ed')?e.nextElementSibling:e).getBoundingClientRect(),r=i.getBoundingClientRect(),t=e.getBoundingClientRect(),room=U.toast?70:8;const by=Math.min(b.bottom-r.bottom+room,t.top-r.top);if(by>0||t.top<r.top)i.scrollBy({top:by>0?by:t.top-r.top,behavior:'smooth'})};
ph.addEventListener('click',e=>{const b=e.target.closest('[data-do]');if(b&&!b.disabled)DO[b.dataset.do](b.dataset)});
ph.addEventListener('input',e=>{if(e.target.id=='find'){U.typed=e.target.value.trim();$('par').innerHTML=parentTags(U.f,U.val??A()[U.f])}});
ph.addEventListener('change',e=>{const t=e.target,a=A();
 if(t.dataset.born){const p=t.dataset.born,b={...((S.v==2?(draft().born??a.born):('val'in U?U.val:a.born))||{})};+t.value?b[p]=+t.value:delete b[p];if(!b.y){delete b.m}if(!b.m)delete b.d;if(b.d>new Date(b.y,b.m,0).getDate())delete b.d;const o=b.y?{y:b.y,...(b.m&&{m:b.m}),...(b.d&&{d:b.d})}:null;if(S.v==2)put('born',o);else U.val=o;draw()}
 if(t.dataset.d){put(t.dataset.d,t.value||null);draw()}
 if(t.dataset.o){outs()[t.dataset.o]=t.value;draw()}});
const put=(f,v)=>{same(v,A()[f])?delete draft()[f]:draft()[f]=v};

// ---------- around the phone ----------
const P=(()=>{try{return JSON.parse(localStorage.stockmanCard1)||{}}catch{return{}}})(),store=()=>{try{localStorage.stockmanCard1=JSON.stringify(P)}catch{}};
const picks=()=>{for(const q of document.querySelectorAll('.q[data-q]'))q.querySelector('div').innerHTML=[...NAMES,'None'].map((n,i)=>`<button data-p="${i}" aria-pressed="${P[q.dataset.q]===i}">${i<3?i+1+' ':''}${n}</button>`).join('')};
$('vers').onclick=e=>{const b=e.target.closest('[data-ver]');if(b){S.v=+b.dataset.ver;U={};draw(0);scrollTo({top:0,behavior:'smooth'})}};
$('goj').onclick=()=>$('side').scrollIntoView({behavior:'smooth'});
$('again').onclick=()=>{S.farm[S.v]=fresh();U={};draw(0);scrollTo({top:0,behavior:'smooth'})};
document.addEventListener('click',e=>{const b=e.target.closest('[data-p]');if(b){const q=b.closest('.q').dataset.q,i=+b.dataset.p;P[q]=P[q]===i?undefined:i;store();picks()}});
$('why').value=P.why||'';$('why').oninput=()=>{P.why=$('why').value;store()};
const text=()=>{const n=i=>i==null?'no pick':[...NAMES,'None'][i];return `StockMan animal card. Work with: ${n(P.work)}. Looks: ${n(P.look)}. For farmers: ${n(P.farm)}.${P.why?' '+P.why:''}`};
$('copy').onclick=()=>navigator.clipboard.writeText(text()).then(()=>$('note').textContent='Copied. Paste it in the chat.',()=>$('note').textContent=text());
picks();toast('Four things about 0017 are wrong. Tap 0017.');draw();
if(window.claude?.use)claude.use('room').then(async room=>{const can=await room?.canSendToClaudeSession?.().catch(()=>'off');$('send').hidden=can!=='available';const deliver='userActivation'in MessageEvent.prototype?'send':'stage';$('send').onclick=()=>{$('note').textContent='';room.sendToClaudeSession({picks:text()},{deliver}).then(()=>{$('note').textContent='Check the channel.'}).catch(()=>{$('note').textContent='This may not have reached Claude. Copy it instead.'})}}).catch(()=>{});
}
