{
// ---------- the farmer's list, invented ----------
const FILE='Beeste 2026.xlsx',MON='January February March April May June July August September October November December'.split(' ');
const TAGS='0011 0014 17 0017 0019 0021 0023 0027 0029 0033 0034 0042 0104 0105 0106 0107 0108 0109 0110 0111 0112 0113 0114 0115'.split(' ');
const HERD=TAGS.map((t,i)=>({t,i,row:i+3,cow:i<14&&t!='17',c:'byg'[i%3],breed:['Bonsmara','Angus','Nguni'][i%3]}));
// Each group is one column of the first sheet, or one day of the second. A day that the list doesn't give is a question.
const GR={c3:{h:'Gewig 20/06/2026',d:'2026-06-20'},mar:{h:'Gewig Mrt 2026',at:'2026-03',says:'Your list only says March 2026.'},c1:{h:'Gewig 12/11/2025',d:'2025-11-12'},d1:{h:'Weeg 2024',d:'2024-12-03',s2:1},d2:{h:'Weeg 2024',d:'2024-08-14',s2:1},spn:{h:'Speengewig',at:'2025-06',says:'Your list gives no day.'}};
const COLS=['spn','c1','mar','c3'],DAYS=['mar','spn'],QS=['mar','spn','o1','o2','two','unk'];
const base=a=>(a.cow?395:285)+a.i*37%60,grow={d2:-62,d1:-40,c1:0,mar:14,c3:31};
const kgOf=(a,g)=>g=='spn'?(a.cow?null:176+a.i*13%34):a.t=='0029'&&g=='mar'?'siek':a.t=='0023'&&g=='c3'?3420:a.t=='0034'&&g=='c3'?43:base(a)+grow[g]+a.i%5;
const W=[];
for(const a of HERD)for(const g of COLS){const kg=kgOf(a,g);if(kg!=null)W.push({t:a.t,g,kg,q:g=='c3'?{'0023':'o1','0034':'o2'}[a.t]:undefined})}
for(const g of ['d2','d1']){for(const a of HERD.slice(0,10))W.push(a.t=='17'&&g=='d2'?{t:'17',g,kg:268,q:'two',n:0}:{t:a.t,g,kg:kgOf(a,g)});if(g=='d2')W.push({t:'17',g,kg:286,q:'two',n:1});W.push({t:'0061',g,kg:g=='d2'?352:371,q:'unk'})}

// ---------- what counts ----------
const fresh=()=>({a:{},page:'start',loaded:0,cattle:0,sheet:0,did:{}});
const S={v:0,f:[fresh(),fresh(),fresh()]};let U={};
const F=()=>S.f[S.v],A=()=>F().a;
const dayOf=g=>{const x=A()[g];return x==='out'||x==='note'?null:x||GR[g].d||null};
const stat=w=>{const g=A()[w.g],q=w.q&&A()[w.q];if(w.kg=='siek'||g==='out')return'out';if(g==='note')return'note';if(!dayOf(w.g))return'wait';if(!w.q)return'in';if(!q)return'wait';return q=='in'||q=='add'||q===w.n?'in':'out'};
const num=(s,f=()=>1)=>W.filter(w=>f(w)&&stat(w)==s).length;
const open=()=>QS.filter(k=>A()[k]==null);
const cattleNew=()=>(F().cattle?0:24)+(A().unk=='add'&&!F().added?1:0);
const inHerd=t=>HERD.some(a=>a.t==t)||A().unk=='add'&&t=='0061';
const weightsOf=(t,all)=>W.filter(w=>w.t==t&&w.kg!='siek'&&(all?dayOf(w.g):stat(w)=='in')).map(w=>({...w,d:dayOf(w.g)})).sort((x,y)=>x.d<y.d?1:-1);

// ---------- words ----------
const IC={back:'M20 12H5m6-7-7 7 7 7',go:'m9 5 7 7-7 7',x:'M6 6l12 12M18 6 6 18',ok:'m5 12.5 4.5 4.5L19 7.5',pre:'m15 5-7 7 7 7'};
const ic=(n,s=24)=>`<svg width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${IC[n]}"/></svg>`;
const B=(d,cls,body,more='')=>`<button class="${cls}" data-do="${d}" ${more}>${body}</button>`;
const esc=s=>String(s).replace(/[<&"]/g,c=>({'<':'&lt;','&':'&amp;','"':'&quot;'})[c]);
const nice=d=>{const[y,m,x]=d.split('-');return`${+x} ${MON[m-1].slice(0,3)} ${y}`},pl=(n,one,many=one+'s')=>`${n} ${n==1?one:many}`,wts=n=>pl(n,'weight');
const CO={b:['#a9cde3','#5b87a3','#173447'],y:['#f4d774','#b08f22','#4a3a05'],g:['#a9d3a0','#5c8f52','#1c3c16']};
const tag=(t,c,w=50)=>{const[f,e,n]=CO[c];return`<svg class="tg" width="${w}" height="${w*55/60}" viewBox="0 0 60 55" aria-hidden="true"><path d="M17 2H43L58 15V49a4 4 0 0 1-4 4H6a4 4 0 0 1-4-4V15z" fill="${f}" stroke="${e}" stroke-width="1.5"/><circle cx="30" cy="10" r="3.2" fill="#fff" stroke="${e}"/><text x="30" y="37" text-anchor="middle" font-family="Roboto,sans-serif" font-weight="700" font-size="${t.length>3?19:22}" fill="${n}">${t}</text></svg>`};
const kind=a=>a.no?'No kind yet':a.cow?'Cow':'Heifer';
const who=t=>HERD.find(a=>a.t==t)||{t,c:'b',no:1,breed:'',row:14};
const some=g=>W.filter(w=>w.g==g&&w.kg!='siek').slice(0,4).map(w=>w.kg).join(', ');

// ---------- the six questions, the same in every version ----------
const Q=k=>{
 if(DAYS.includes(k))return{t:`When was ${GR[k].h} weighed?`,s:`${wts(W.filter(w=>w.g==k&&w.kg!='siek').length)}, such as ${some(k)}. ${GR[k].says}`,b:[['cal','Pick the day'],['note','Keep it as a note'],['out','Leave these out']]};
 if(k=='o1'||k=='o2'){const t=k=='o1'?'0023':'0034',w=W.find(w=>w.q==k);return{t:`Did ${t} weigh ${w.kg} kg?`,s:'This is far from its other weights. StockMan changes no number itself.',tb:t,b:[['out','Leave it out'],['in','Load it as it is']]}}
 if(k=='two')return{t:'17 has two weights on 14 Aug 2024',s:'Rows 4 and 12 of the sheet Weeg 2024. Which one is right?',b:[[0,'268 kg'],[1,'286 kg'],['out','Neither']]};
 return{t:'0061 is not in your herd',s:'The sheet Weeg 2024 has 2 weights for this tag. It is in no other sheet.',b:[['out','Leave its weights out'],['add','Add 0061 as an animal']]}};
const said=k=>{const x=A()[k];return x==null?'':x==='out'?(k=='two'?'Neither':'Left out'):x==='note'?'Kept as a note':x==='in'?'Loads as it is':x==='add'?'Added':k=='two'?`${[268,286][x]} kg`:nice(x)};
const near=t=>`<div class="nb">${weightsOf(t,1).map(w=>`<div class="${w.q?'lit':''}"><span>${nice(w.d)}</span><b>${w.kg} kg</b></div>`).join('')}</div>`;
const qBox=k=>{const q=Q(k);return`<h3>${q.t}</h3><p>${q.s}</p>${q.tb?near(q.tb):''}<div class="an ${q.b.length==3?'a3':''}">${q.b.map(([v,x])=>v=='cal'?B('cal','ab main',A()[k]&&!/out|note/.test(A()[k])?nice(A()[k]):x,`data-k="${k}"`):B('ans','ab',x,`data-k="${k}" data-v="${v}" aria-pressed="${A()[k]===v}"`)).join('')}</div>`};
const qRow=k=>{const q=Q(k),x=said(k);return B('ask','rw',`<span><b>${q.t}</b><small>${k=='mar'||k=='spn'?wts(W.filter(w=>w.g==k&&w.kg!='siek').length)+' wait':q.tb?'Far from its other weights':k=='two'?'268 or 286 kg':'2 weights wait'}</small></span><em class="${x?'':'warn'}">${x||'Answer'}</em>${ic('go',20)}`,`data-k="${k}"`)};
// The day of a column. A day in the future can't be tapped.
const cal=()=>{const k=U.cal,[y,m]=(U.mon||GR[k].at||GR[k].d.slice(0,7)).split('-').map(Number),n=new Date(Date.UTC(y,m,0)).getUTCDate(),f=(new Date(Date.UTC(y,m-1,1)).getUTCDay()+6)%7,mm=String(m).padStart(2,'0'),last=y==2026&&m==12;
 return`<div class="veil" data-do="uncal"></div><div class="sheet"><h2>When was ${GR[k].h} weighed?</h2><div class="cm">${B('mon','',ic('pre'),'data-d="-1" aria-label="The month before"')}<b>${MON[m-1]} ${y}</b>${B('mon','',ic('go'),`data-d="1" aria-label="The next month" ${last?'disabled':''}`)}</div><div class="cg">${['M','T','W','T','F','S','S'].map(x=>`<i>${x}</i>`).join('')}${'<span></span>'.repeat(f)}${Array.from({length:n},(_,i)=>{const d=`${y}-${mm}-${String(i+1).padStart(2,'0')}`;return B('pick','',i+1,`data-v="${d}" aria-pressed="${dayOf(k)==d}" ${d>'2026-12-25'?'disabled':''}`)}).join('')}</div>${B('uncal','t','Cancel')}</div>`};
// A column or a day that is clear can still be changed.
const colSheet=()=>{const g=U.col,G=GR[g],l=W.filter(w=>w.g==g),x=A()[g];return`<div class="veil" data-do="uncol"></div><div class="sheet"><h2>${dayOf(g)?nice(dayOf(g)):G.h}</h2><p class="was">${G.s2?'From the sheet Weeg 2024':`From the column ${G.h}`}, ${wts(l.filter(w=>w.kg!='siek').length)}</p><div class="tw wl"><table>${l.map(w=>`<tr><td>${w.t}</td><td class="n">${w.kg=='siek'?'siek':w.kg+' kg'}</td><td>${{in:'',wait:'Waits for an answer',out:w.kg=='siek'?'Not a weight':'Left out',note:'A note'}[stat(w)]}</td></tr>`).join('')}</table></div><div class="an">${x==='out'||x==='note'?B('colset','ab','Load it after all',`data-v=""`):`${G.s2?'':B('cal','ab','Another day',`data-k="${g}"`)}${G.s2?'':B('colset','ab','Keep it as a note','data-v="note"')}${B('colset','ab','Leave it out','data-v="out"')}`}</div>${B('uncol','t','Close')}</div>`};
const dayRow=g=>{const l=W.filter(w=>w.g==g&&stat(w)=='in'),x=A()[g],off=x==='out'||x==='note',all=W.filter(w=>w.g==g&&w.kg!='siek').length;return B('col','rw',`<span><b>${off?GR[g].h:nice(dayOf(g))}</b><small>${off?`${wts(all)}, ${x=='note'?'kept as a note on the animal':'left out'}`:`${wts(l.length)}, ${GR[g].h}`}</small></span><em>${off?'':Math.round(l.reduce((n,w)=>n+w.kg,0)/l.length)+' kg average'}</em>${ic('go',20)}`,`data-g="${g}"`)};
const loads=()=>Object.keys(GR).filter(g=>dayOf(g)).sort((a,b)=>dayOf(a)<dayOf(b)?1:-1),offs=()=>Object.keys(GR).filter(g=>/^(out|note)$/.test(A()[g]));
const single=()=>['o1','o2','two','unk'].filter(k=>A()[k]==='out').map(k=>`<div class="rw"><span><b>${{o1:'0023, 3420 kg',o2:'0034, 43 kg',two:'17, 268 and 286 kg',unk:'0061, 2 weights'}[k]}</b><small>You left ${k=='two'||k=='unk'?'these':'this'} out</small></span>${B('ask','u','Change',`data-k="${k}"`)}</div>`).join('')+'<div class="rw"><span><b>0029, siek</b><small>Not a weight, in Gewig Mrt 2026</small></span></div>';
const pt=(t,n='')=>`<div class="part"><b>${t}</b><span>${n}</span></div>`;
const hd=(t,b='')=>`<div class="hd">${b?B(b,'back',ic('back'),'aria-label="Back"'):''}<span>${t}</span></div><div class="dl"></div>`;
const what=()=>{const c=cattleNew(),n=num('in');return[c?pl(c,'animal','cattle'):'',n?`${n} old weight${n==1?'':'s'}`:''].filter(Boolean).join(' and ')||'nothing'};
const foot=(more='')=>{const n=open().length;return`<div class="foot">${more||(n?`<p class="ctr">${n} question${n>1?'s':''} can wait until after loading</p>`:'')}${B('load','p',`Load ${what()}`)}</div>`};
const two=()=>`<div class="big2"><div><b>${cattleNew()}</b>${F().cattle?'new cattle':'cattle'}</div><div><b>${num('in')}</b>old weights</div></div>${F().cattle?'<p class="lead sm2">Your 24 cattle are in the herd already, so only their old weights come in.</p>':''}`;

// ---------- 1, on your own sheet ----------
const v1=()=>{const L=open(),k=U.qk&&QS.includes(U.qk)?U.qk:L[0],s2=F().sheet,c=x=>({mar:'mar',spn:'spn'}[k]===x);
 const th=g=>{const x=A()[g],d=dayOf(g);return`<th class="${c(g)?'cu':''}">${B(DAYS.includes(g)&&!x?'jump':'col','hc',`<b>${x==='out'?'Left out':x==='note'?'Note':d?`Weight, ${nice(d)}`:'?'}</b><small>${GR[g].h}</small>`,`data-g="${g}" data-k="${g}"`)}</th>`};
 const td=(w,cls='')=>{if(!w)return'<td></td>';const s=stat(w),lit=k&&w.q==k;return`<td class="n ${lit?'cu':c(w.g)?'cl':''} ${s=='out'?'no':''} ${cls}">${w.q&&A()[w.q]==null?B('jump','cq',w.kg,`data-k="${w.q}"`):w.kg}</td>`};
 const nm=(a,b)=>`<th><div class="hc"><b>${a}</b><small>${b}</small></div></th>`;
 const t=!s2?`<table><tr>${nm('','')}${nm('Tag number','Oormerk nr')}${COLS.map(th).join('')}${nm('Cow, bull or calf','Geslag')}</tr>${HERD.map(a=>`<tr><td class="rn">${a.row}</td><td><b>${a.t}</b></td>${COLS.map(g=>td(W.find(w=>w.t==a.t&&w.g==g))).join('')}<td>${a.cow?'Koei':'Vers'}</td></tr>`).join('')}</table>`
 :`<table><tr>${nm('','')}${nm('Tag number','Nr')}${nm('Weighed on','Datum')}${nm('Weight','Kg')}</tr>${W.filter(w=>GR[w.g].s2).map((w,i)=>`<tr><td class="rn">${i+2}</td><td class="${w.q=='unk'&&k=='unk'?'cu':''}"><b>${w.t}</b></td><td>${nice(dayOf(w.g)||GR[w.g].d)}</td>${td(w)}</tr>`).join('')}</table>`;
 const i=QS.indexOf(k);
 return`<div class="page">${hd('Check the columns','back')}<div class="ask ${k?'':'done'}">${k?`<p class="n1">Question ${i+1} of ${QS.length}${A()[k]!=null?`, ${said(k).toLowerCase()}`:''}</p>${qBox(k)}${A()[k]!=null?B('next','u','Go on'):''}`:`<i>${ic('ok',22)}</i><p><b>Everything has an answer</b>Tap the name above a column to change it.</p>`}</div><div class="tw sh" id="in" tabindex="0">${t}</div><div class="tabs">${['Beeste','Weeg 2024'].map((x,j)=>B('sheet','',x,`data-i="${j}" aria-pressed="${s2==j}"`)).join('')}</div><div class="foot">${B('sum',L.length?'p ol':'p',L.length?`Go on, ${L.length} can wait`:'See what will load')}</div></div>`};
const sum=()=>`<div class="page">${hd('Before you load','tostart')}<div class="in" id="in">${two()}${open().length?pt('To answer',open().length)+open().map(qRow).join(''):''}${pt('Old weights, by day',loads().length)}${loads().map(dayRow).join('')}${pt('Stays out')}${offs().map(dayRow).join('')}${single()}</div>${foot()}</div>`;

// ---------- 2, a list of weighing days ----------
const v2=()=>`<div class="page">${hd('Before you load','back')}<div class="in" id="in">${open().length?pt('Needs an answer',open().length)+open().map(qRow).join(''):''}${pt('Loads',what())}${cattleNew()?`<div class="rw"><span><b>${pl(cattleNew(),'animal','cattle')}</b><small>13 cows and 11 heifers${A().unk=='add'?', and 0061':''}</small></span></div>`:'<div class="rw"><span><b>No new cattle</b><small>All 24 are in the herd already</small></span></div>'}${loads().map(dayRow).join('')}${pt('Stays out')}${offs().map(dayRow).join('')}${single()}</div>${foot()}</div>`;

// ---------- 3, load first and answer later ----------
const v3=()=>U.days?`<div class="page">${hd('What loads','undays')}<div class="in" id="in">${pt('Old weights, by day',loads().length)}${loads().map(dayRow).join('')}${pt('Stays out')}${offs().map(dayRow).join('')}${single()}</div><div class="foot">${B('undays','p','Close')}</div></div>`
:`<div class="page">${hd('Before you load','back')}<div class="in" id="in"><div class="hero">${F().cattle?'':`<b>${cattleNew()}</b><span>cattle</span>`}<b>${num('in')}</b><span>old weights, ${pl(loads().length,'day')}</span></div><p class="lead">${F().cattle?'Your cattle are in the herd already. ':''}These are clear and can load now.</p>${B('days','u lft','See what loads')}${open().length?`<div class="later"><b>${pl(open().length,'question')} for later</b><p>${wts(num('wait'))} wait. The questions stand on the Work page, and on the animal they are about. Nothing is guessed.</p></div>`:''}</div>${foot(' ')}</div>`;

// ---------- after loading, the same for all ----------
const nav=p=>`<div class="tabs nav">${[['work','Work'],['herd','Herd']].map(([k,t])=>B('nav','',`${t}${k=='work'&&open().length&&F().loaded?`<i class="bd">${open().length}</i>`:''}`,`data-p="${k}" aria-pressed="${p==k}"`)).join('')}</div>`;
const work=()=>`<div class="page">${hd('Work')}<div class="in" id="in"><div class="pd">${B('none','p','Start new session')}</div>${pt('Needs attention',F().loaded?open().length||'':'')}${F().loaded&&open().length?open().map(qRow).join(''):'<p class="lead q0">Nothing waits for you</p>'}</div>${nav('work')}</div>`;
const herd=()=>{const f=F(),l=[...HERD,...(A().unk=='add'&&f.loaded?[who('0061')]:[])];return`<div class="page">${hd('Herd')}<div class="fn"><span>${FILE}<small>${f.loaded?`Loaded today, ${wts(num('in'))}`:f.cattle?'The old weights were taken back':'Taken back'}</small></span>${f.loaded?B('tb','u','Take it back'):B('again','u','Load it again')}</div>${f.cattle?`<div class="hr h"><span>Tag</span><span>Kind</span><span>Last weight</span></div><div class="in" id="in">${l.map(a=>{const w=f.loaded&&weightsOf(a.t)[0];return B('an','hr',`${tag(a.t,a.c)}<span>${kind(a)}<small>${a.breed}</small></span><span>${w?`<b>${w.kg}</b><small>${nice(w.d)}</small>`:'<b>–</b>'}</span>`,`data-t="${a.t}" aria-label="${a.t}"`)}).join('')}</div>`:'<div class="in" id="in"><p class="lead q0">No cattle yet</p></div>'}${nav('herd')}</div>`};
const card=()=>{const t=U.an,a=who(t),l=F().loaded?weightsOf(t):[],qk=F().loaded&&open().find(k=>({o1:'0023',o2:'0034',two:'17',unk:'0061'})[k]==t),nt=F().loaded&&A().spn==='note'&&W.find(w=>w.t==t&&w.g=='spn');
 return`<div class="veil" data-do="unan"></div><div class="pop"><div class="top">${tag(t,a.c,58)}<div><b>${inHerd(t)?kind(a):'Not in the herd'}</b><small>${[a.breed,l[0]&&`${l[0].kg} kg`].filter(Boolean).join(', ')}</small></div>${B('unan','x',ic('x'),'aria-label="Close"')}</div><div class="in">${qk?`<div class="ask">${qBox(qk)}</div>`:''}${inHerd(t)?`<div class="sec">History</div>${l.map((w,i)=>`<div class="ln"><span>${nice(w.d)}</span><span><b>Weighed, ${w.kg} kg</b><small>${l[i+1]?`${w.kg>=l[i+1].kg?'+':'−'}${Math.abs(w.kg-l[i+1].kg)} kg since ${nice(l[i+1].d)}<br>`:''}From your list, ${FILE}</small></span></div>`).join('')}${nt?`<div class="ln"><span>No day</span><span><b>Speengewig ${nt.kg}</b><small>A note from your list</small></span></div>`:''}<div class="ln"><span>25 Dec 2026</span><span><b>Joined the herd</b><small>From ${FILE}, ${t=='0061'?'Weeg 2024':`Beeste, row ${a.row}`}</small></span></div>`:''}</div></div>`};
const backSheet=()=>`<div class="veil" data-do="untb"></div><div class="sheet"><h2>Take ${FILE} back?</h2>${B('tbw','pk',`<b>Only the old weights</b><small>${wts(num('in'))} go. The cattle stay in the herd.</small>`)}${B('tba','pk',`<b>The cattle and their weights</b><small>${HERD.length+(A().unk=='add'?1:0)} cattle leave the herd again.</small>`)}<p class="sm">Your file stays as it is, and you can load it again.</p>${B('untb','t','Keep everything')}</div>`;

// ---------- drawing ----------
const NAMES=['Your sheet','By day','Load first'];
const ph=document.getElementById('ph'),$=i=>document.getElementById(i);
const page=()=>({start:[v1,v2,v3][S.v],sum,work,herd})[F().page]();
function draw(keep=1){const o=$('in'),y=o?.scrollTop||0,x=o?.scrollLeft||0;
 ph.innerHTML=page()+(U.an?card():'')+(U.ask?`<div class="veil" data-do="unask"></div><div class="sheet qs">${qBox(U.ask)}${B('unask','t','Close')}</div>`:'')+(U.tb?backSheet():'')+(U.col?colSheet():'')+(U.cal?cal():'')+(U.toast?`<div class="toast" role="status"><span>${U.toast}</span></div>`:'');
 const n=$('in');if(n&&keep){n.scrollTop=y;n.scrollLeft=x}
 const c=ph.querySelector('.sh .cu');if(n&&c&&U.show!==0){U.show=0;const r=c.offsetParent===n||!c.offsetParent?c:c;n.scrollLeft=Math.max(0,r.offsetLeft-130);n.scrollTop=Math.max(0,r.offsetTop-110)}around()}
const ABOUT=['Your own sheet stays in view. The app walks through it, lights up what is not clear, and asks there.','Every weighing day is one line, in a list with parts, as when you wean calves. What needs you stands on top.','What is clear loads with one tap. The questions wait on the Work page and on the animal.'];
const TODO=['March 2026 was weighed on the 14th.','Decide about Speengewig, which has no day.','0023 has an odd weight. Leave it out.','Load the list.','Open 0017 in the herd and find an old weight.','Take only the old weights back, then load the list again.'];
const done=()=>{const a=A(),d=F().did;if(a.mar==='2026-03-14')d.a=1;if(a.spn)d.b=1;if(a.o1)d.c=1;return[d.a,d.b,d.c,d.l,d.o,d.r]};
function around(){$('vers').innerHTML=NAMES.map((n,i)=>`<button data-ver="${i}" aria-pressed="${S.v==i}"><i class="nr">${i+1}</i>${n}</button>`).join('');$('about').textContent=ABOUT[S.v];
 const d=done();$('todo').innerHTML=TODO.map((t,i)=>`<li class="${d[i]?'ok':''}">${t}</li>`).join('');const n=d.filter(Boolean).length;$('goj').textContent=n?`${n} of ${d.length} done`:'What to try'}
const say=t=>{U.toast=t;clearTimeout(say.h);say.h=setTimeout(()=>{U.toast=null;ph.querySelector('.toast')?.remove()},3200)};
const to=p=>{F().page=p;U={};draw(0)};
// After loading, an answer adds its weights at once.
const set=(k,v)=>{const b=num('in');A()[k]=v;const n=num('in')-b;U.ask=U.cal=U.mon=null;if(F().loaded){if(k=='unk'&&v=='add')F().added=1;say(n>0?`${wts(n)} added`:'Left out')}
 if(S.v==0&&F().page=='start'){const nx=open()[0];U.qk=null;U.show=1;if(nx)F().sheet=+(nx=='two'||nx=='unk')}if(U.an&&!inHerd(U.an))U.an=null;draw()};
const val=v=>v==='0'||v==='1'?+v:v;
const DO={
 back(){say('Choosing the file is as it is today');draw()},none(){say('Not in this round');draw()},tostart(){to('start')},sum(){to('sum')},nav(e){to(e.p)},
 sheet(e){F().sheet=+e.i;U.show=0;draw(0)},jump(e){U.qk=e.k;F().sheet=+(e.k=='two'||e.k=='unk');U.show=1;draw()},next(){U.qk=null;const n=open()[0];if(n)F().sheet=+(n=='two'||n=='unk');U.show=1;draw()},
 cal(e){U.cal=e.k;U.mon=null;U.col=null;draw()},uncal(){U.cal=null;draw()},pick(e){set(U.cal,e.v)},
 mon(e){const[y,m]=(U.mon||GR[U.cal].at||GR[U.cal].d.slice(0,7)).split('-').map(Number),d=new Date(Date.UTC(y,m-1+ +e.d,1));U.mon=`${d.getUTCFullYear()}-${String(d.getUTCMonth()+1).padStart(2,'0')}`;draw()},
 ans(e){set(e.k,val(e.v))},unask(){U.ask=null;draw()},
 ask(e){const t={o1:'0023',o2:'0034',two:'17',unk:'0061'}[e.k];if(F().loaded&&t&&A()[e.k]==null)U.an=t;else U.ask=e.k;draw()},
 col(e){U.col=e.g;draw()},uncol(){U.col=null;draw()},colset(e){if(e.v)A()[U.col]=e.v;else delete A()[U.col];U.col=null;draw()},
 days(){U={days:1};draw(0)},undays(){U={};draw(0)},
 load(){const w=what(),f=F();if(w=='nothing'){say('Nothing to load');return draw()}if(f.did.w)f.did.r=1;f.loaded=1;f.cattle=1;if(A().unk=='add')f.added=1;f.did.l=1;U={};f.page=S.v==2&&open().length?'work':'herd';say(`${w} loaded`);draw(0)},
 an(e){U.an=e.t;if(e.t=='0017'&&F().loaded)F().did.o=1;draw()},unan(){U.an=null;draw()},
 tb(){U.tb=1;draw()},untb(){U.tb=0;draw()},tbw(){const f=F();f.loaded=0;f.did.w=1;U={};say('The old weights are taken back');draw()},tba(){const f=F();f.loaded=0;f.cattle=0;f.added=0;U={};say('The cattle and their weights are taken back');draw()},
 again(){to('start')}};
ph.addEventListener('click',e=>{const b=e.target.closest('[data-do]');if(b&&!b.disabled){U.toast=null;DO[b.dataset.do](b.dataset)}});

// ---------- around the phone ----------
const KEY='old-weights',P=(()=>{try{return JSON.parse(localStorage['stockman-'+KEY])||{}}catch{return{}}})();
let doc=null,busy=0,again=0,wait;
const note=t=>{$('note').textContent=t},nameOf=i=>i==null?'no pick':i==3?'none':NAMES[i];
const text=()=>`StockMan old weights. For farmers: ${nameOf(P.pick)}. My own favourite: ${nameOf(P.mine)}.${P.why?' '+P.why:''}`;
async function save(){try{localStorage['stockman-'+KEY]=JSON.stringify(P)}catch{}if(!doc)return note('Copy your pick to the chat when you are done.');if(busy){again=1;return}busy=1;note('Saving');
 try{await doc.set({page:'Old weights, round 27',pick:P.pick??null,mine:P.mine??null,why:P.why||'',text:text(),at:new Date().toISOString()});note('Saved. Claude can read it.')}catch{note('Not saved with the page. Copy it to the chat instead.')}busy=0;if(again){again=0;save()}}
const btns=k=>{$(k).innerHTML=['1','2','3','None'].map((n,i)=>`<button data-k="${k}" data-a="${i}" aria-pressed="${P[k]===i}">${n}</button>`).join('')};
const answers=()=>{btns('pick');btns('mine');$('why').value=P.why||''};
$('side').addEventListener('click',e=>{const b=e.target.closest('[data-a]');if(!b)return;const v=+b.dataset.a,k=b.dataset.k;P[k]=P[k]===v?null:v;answers();save()});
$('why').oninput=()=>{P.why=$('why').value;clearTimeout(wait);wait=setTimeout(save,700)};
const go=v=>{S.v=v;U={};draw(0);scrollTo({top:0,behavior:'smooth'})};
$('vers').onclick=e=>{const b=e.target.closest('[data-ver]');if(b)go(+b.dataset.ver)};
$('goj').onclick=()=>$('side').scrollIntoView({behavior:'smooth'});
$('again').onclick=()=>{S.f[S.v]=fresh();go(S.v)};
$('copy').onclick=()=>navigator.clipboard.writeText(text()).then(()=>note('Copied. Paste it in the chat.'),()=>note(text()));
answers();draw(0);
if(window.claude?.use)claude.use('db').then(async db=>{if(!db)return;const d=db.doc('reviews/'+KEY);const s=await d.get().catch(()=>null);if(!s)return;doc=d;
 if(s.exists&&P.pick==null&&P.mine==null&&!P.why){const v=s.data();P.pick=v.pick;P.mine=v.mine;P.why=v.why;answers()}else if(P.pick!=null||P.mine!=null||P.why)save()}).catch(()=>{});
}
