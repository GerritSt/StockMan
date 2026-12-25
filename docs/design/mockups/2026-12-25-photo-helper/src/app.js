{
// ---------- invented: the photos, what stands on them, and what the app reads ----------
const PIC=/*PHOTOS*/,POS=/*POS*/;
const ROWS=[['0011',405,392],['0014',448,436],['17',318,305],['0017',431,419],['0019',433,424],['0021',371,362],['0027',391,384],['0034',43,398],['0061',356,null],['0104',302,291],['0105',338,325],['0106',269,262]].map(([t,k,last],i)=>({t,k,last,c:'byg'[i%3]}));
const WRONG=[['0021',377],['0019',438],['0106',296]],OTHERS='0023 0029 0033 0042 0107 0108 0109 0110'.split(' ');
const FIELDS=['name','use','dose','young','days','batch','exp'],FN={name:'Name',use:'Used to',dose:'Dose',young:'Youngest age',days:'Days no slaughter',batch:'Batch',exp:'Expires'};
const MON='January February March April May June July August September October November December'.split(' ');
const KIND={page:'Page with weights',label:'Medicine label'};

// ---------- what is remembered, for each version apart ----------
const fresh=()=>({page:'work',items:[],n:0,did:{}});
const S={v:0,f:[fresh(),fresh(),fresh()]};let U={};
const F=()=>S.f[S.v],item=()=>F().items.find(x=>x.id==U.it);
const row=t=>ROWS.find(r=>r.t==t),readOf=t=>t=='0027'?null:t==WRONG[S.v][0]?WRONG[S.v][1]:row(t).k;
const kg=(x,t)=>x.v[t]!==undefined?x.v[t]:readOf(t);
const far=(v,last)=>last&&(v<last/2||v>last*1.6);
const asks=(x,t)=>x.a[t]=='out'?0:t=='0061'&&!x.a[t]?'unk':kg(x,t)==null?'none':far(kg(x,t),row(t).last)&&x.sure[t]!=kg(x,t)?'far':0;
const stat=(x,t)=>x.a[t]=='out'?'out':asks(x,t)?'ask':'in';
const left=x=>ROWS.filter(r=>stat(x,r.t)=='ask').length,ready=x=>ROWS.filter(r=>stat(x,r.t)=='in'&&!x.s[r.t]);
const daysBad=f=>f.days!==''&&+f.days!=28&&f.sure!=f.days;
const lack=f=>!f.name.trim()?'Enter the name':!f.dose?'Enter the dose':f.days===''?'Type the days no slaughter':daysBad(f)?'Look at the days again':'';

// ---------- words and signs ----------
const IC={back:'M20 12H5m6-7-7 7 7 7',go:'m9 5 7 7-7 7',x:'M6 6l12 12M18 6 6 18',ok:'m5 12.5 4.5 4.5L19 7.5',pre:'m15 5-7 7 7 7',cam:'M4 8h3.5L9 5.5h6L16.5 8H20v11H4zM12 16.5a3.2 3.2 0 1 0 0-6.4 3.2 3.2 0 0 0 0 6.4',mv:'M4 12h15m-6-6 6 6-6 6',dip:'M12 4s6 6.5 6 10.5a6 6 0 0 1-12 0C6 10.500 12 4 12 4z',cnt:'M5 6h2M5 12h2M5 18h2M11 6h8M11 12h8M11 18h8',add:'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18M12 8v8M8 12h8',wean:'M8 5v14M16 5v14M4 9h4M16 15h4',inn:'M12 4v11m-5-5 5 5 5-5M5 20h14',out:'M12 15V4m-5 5 5-5 5 5M5 20h14',vet:'M4 8h16v11H4zM9 8V5h6v3M12 11v5M9.500 13.500h5'};
const ic=(n,s=24)=>`<svg width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${IC[n]}"/></svg>`;
const B=(d,cls,body,more='')=>`<button class="${cls}" data-do="${d}" ${more}>${body}</button>`;
const esc=s=>String(s).replace(/[<&"]/g,c=>({'<':'&lt;','&':'&amp;','"':'&quot;'})[c]);
const nice=d=>{const[y,m,x]=d.split('-');return`${+x} ${MON[m-1].slice(0,3)} ${y}`},pl=(n,one,many=one+'s')=>`${n} ${n==1?one:many}`,wts=n=>pl(n,'weight');
const CO={b:['#a9cde3','#5b87a3','#173447'],y:['#f4d774','#b08f22','#4a3a05'],g:['#a9d3a0','#5c8f52','#1c3c16']};
const tag=(t,c,w=50)=>{const[f,e,n]=CO[c];return`<svg class="tg" width="${w}" height="${w*55/60}" viewBox="0 0 60 55" aria-hidden="true"><path d="M17 2H43L58 15V49a4 4 0 0 1-4 4H6a4 4 0 0 1-4-4V15z" fill="${f}" stroke="${e}" stroke-width="1.5"/><circle cx="30" cy="10" r="3.2" fill="#fff" stroke="${e}"/><text x="30" y="37" text-anchor="middle" font-family="Roboto,sans-serif" font-weight="700" font-size="${t.length>3?19:22}" fill="${n}">${t}</text></svg>`};
const hd=(t,b='',more='')=>`<div class="hd">${b?B(b,'back',ic('back'),'aria-label="Back"'):''}<span>${t}</span>${more}</div><div class="dl"></div>`;
const pt=(t,n='')=>`<div class="part"><b>${t}</b><span>${n}</span></div>`;
const tagOf=(x,t)=>/^\d/.test(x.a[t]||'')?x.a[t]:t;
const why=(x,t)=>{const r=row(t);return{unk:'Not in your herd',none:'Can\'t read it',far:`Far from ${r.last} kg`}[asks(x,t)]};
const pic=(x,cls='img')=>`<img class="${cls} k-${x.real}" src="${PIC[x.real]}" alt="${x.real=='page'?'A notebook page with weights':x.real=='label'?'A medicine label':'A gate'}" draggable="false">`;

// ---------- one weight: the same way to change it in every version ----------
const pad=()=>`<div class="pad">${['1','2','3','4','5','6','7','8','9',',','0','⌫'].map(k=>B('key','',k,`data-k="${k}" ${k=='⌫'?'aria-label="Remove the last"':''}`)).join('')}</div>`;
const mainWords=(x,t)=>{const q=asks(x,t),v=kg(x,t);return U.buf?`Put ${U.buf} kg`:q=='none'?'Type the weight':q=='far'?`Yes, it was ${v} kg`:`Right, ${v} kg`};
const editor=(x,t,close=1)=>{const r=row(t),q=asks(x,t),v=U.buf??kg(x,t),me=tagOf(x,t);
 const top=`<div class="eh">${tag(me,r.c,58)}<div>${q=='unk'?`<b style="font-size:19px">${t} is not in your herd</b><small>The page says ${r.k} kg</small>`:`<div class="v ${v==null||v===''?'none':''}">${v==null||v===''?'0.0':v}<u>kg</u></div><small class="${q=='far'||q=='none'?'warn':''}">${q=='none'?'The app can\'t read this one':q=='far'?`Far from last time, ${r.last} kg`:r.last?`Last time ${r.last} kg`:x.a[t]=='add'?'A new animal':'Put on another tag'}</small>`}</div>${close?B('shut','x',ic('x'),'aria-label="Close"'):''}</div>`;
 if(q=='unk')return`<div class="edt">${top}<div class="un">${U.tags?`<p>Which tag is it?</p><div class="tgs">${OTHERS.map((o,i)=>B('tag','',tag(o,'byg'[i%3],52),`data-t="${o}" aria-label="${o}"`)).join('')}</div>${B('untags','t','Back')}`:`${B('out','ab main','Leave it out')}${B('tags','ab','It is another tag')}${B('addit','ab',`Add ${t} as an animal`)}`}</div></div>`;
 return`<div class="edt">${top}${pad()}<div class="eb">${B('out','u',x.a[t]=='out'?'It is out':'Leave it out')}${B('put','p',mainWords(x,t),q=='none'&&!U.buf?'disabled':'')}</div></div>`};

// ---------- one field of a label: the same in every version ----------
const inp=(k,v,more='')=>`<input id="f-${k}" data-f="${k}" value="${esc(v)}" autocomplete="off" ${more}>`;
const field=(x,k)=>{const f=x.f,num='inputmode="numeric" maxlength="3"';
 if(k=='name')return`<div class="fd"><label class="fl">Name${inp('name',f.name,'maxlength="40"')}</label></div>`;
 if(k=='use')return`<div class="fd"><p>Used to</p><div class="chs">${['Vaccinate','Treat','Deworm','Dip'].map(u=>B('use','',u,`data-u="${u}" aria-pressed="${f.use==u}"`)).join('')}</div></div>`;
 if(k=='dose')return`<div class="fd duo"><label class="fl">Dose, ml${inp('dose',f.dose,'inputmode="decimal" maxlength="5"')}</label><label class="fl">For every, kg${inp('perKg',f.perKg,num)}</label></div>`;
 if(k=='young')return`<div class="fd"><label class="fl">Youngest, months${inp('young',f.young,num)}</label></div>`;
 if(k=='days')return`<div class="fd"><label class="fl">Days no slaughter${inp('days',f.days,`${num} placeholder="0" class="${f.days===''||daysBad(f)?'need':''}"`)}</label><div id="dw">${dayWords(f)}</div></div>`;
 if(k=='batch')return`<div class="fd"><label class="fl">Batch${inp('batch',f.batch,`maxlength="16" class="${f.batch?'':'need'}"`)}</label><div id="bw">${batchWords(f)}</div></div>`;
 const o=(l,v)=>l.map(m=>`<option ${m==v?'selected':''}>${m}</option>`).join('');
 return`<div class="fd"><p>Expires</p><div class="duo"><select data-f="m" id="f-m" aria-label="Month">${o(MON,f.m)}</select><select data-f="y" id="f-y" aria-label="Year">${o(['2026','2027','2028','2029'],f.y)}</select></div></div>`};
const dayWords=f=>daysBad(f)?`<small class="warn">The app read another number. Look at the label again.</small>${B('sure','u l',`It is ${esc(f.days)}`)}`:f.days===''?'<small class="warn">Always type this one yourself, from the label</small>':'';
const batchWords=f=>f.batch?'':'<small class="warn">The app can\'t read the batch</small>';
const fieldSays=(f,k)=>k=='dose'?`${f.dose} ml / ${f.perKg} kg`:k=='young'?pl(+f.young||0,'month'):k=='days'?(f.days===''?'Type it':daysBad(f)?'Look again':f.days):k=='batch'?f.batch||'Can\'t read':k=='exp'?`${f.m.slice(0,3)} ${f.y}`:f[k];
const fieldAsk=(f,k)=>k=='days'?f.days===''||daysBad(f):k=='batch'?!f.batch:0;

// ---------- what stands on top and at the bottom of a check ----------
const looks=x=>`<div class="kd"><span>This looks like a <b>${KIND[x.real].toLowerCase()}</b></span>${B('kind','u','Change')}</div>`;
const dayRow=x=>`<div class="kd" style="background:#fff"><span>Weighed on <b>${nice(x.day)}</b></span>${B('cal','u','Change')}</div>`;
const foot=x=>{if(x.real=='label'){const w=lack(x.f);return(!w&&!x.f.batch?'<p class="ctr">The batch is asked at the next session</p>':'')+B('save','p',w||`Save ${esc(x.f.name)}`,w?'disabled':'')}
 const n=ready(x).length,q=left(x);return(q?`<p class="ctr">${pl(q,'question')} can wait under Needs attention</p>`:'')+B('save','p',n?`Save ${wts(n)}`:'Nothing to save yet',n?'':'disabled')};
const wrow=(x,r)=>{const s=stat(x,r.t),v=kg(x,r.t);return B('ed',`wr ${s=='ask'?'a':s=='out'?'o':''}`,`<b>${tagOf(x,r.t)}</b><i>${v==null?'':v+' kg'}</i><em>${s=='ask'?why(x,r.t):s=='out'?'Left out':x.s[r.t]?'Saved':r.last?`${r.last} last time`:x.a[r.t]=='add'?'New animal':''}</em>`,`data-t="${r.t}"`)};
const pane=x=>{const p=POS[x.real],k=U.t||U.k;return`<div class="pnw"><div class="pn ${U.big?'big':''}" id="pn" tabindex="0"><div class="w" data-do="spot">${pic(x)}${k&&p[k]?`<div class="band" style="top:${p[k][1]}%"></div>`:''}</div></div>${B('big','zoom',U.big?'Smaller':'Larger')}</div>`};

// ---------- 1, the photo above and the form below ----------
const v1=x=>`<div class="page">${hd(KIND[x.real],'later')}${pane(x)}${U.t?editor(x,U.t):`<div class="in" id="in">${looks(x)}${x.real=='page'?dayRow(x)+ROWS.map(r=>wrow(x,r)).join(''):`<div class="fm">${FIELDS.map(k=>field(x,k)).join('')}</div>`}</div><div class="foot" id="foot">${foot(x)}</div>`}</div>`;

// ---------- 2, everything on the photo itself ----------
const LAY={name:[17.6],use:[28.3],dose:[45.6],young:[59],days:[73.6],batch:[83,1],exp:[90.5,1]};
const v2=x=>{const chips=x.real=='page'?ROWS.map(r=>{const s=stat(x,r.t),v=kg(x,r.t);return B('ed',`cp ${s=='ask'?'a':s=='out'?'o':''} ${U.t==r.t?'s':''}`,`<small>${tagOf(x,r.t)}</small><b>${s=='ask'?{unk:'Not in herd',none:'Can\'t read',far:v+' kg?'}[asks(x,r.t)]:v+' kg'}</b>`,`data-t="${r.t}" style="top:${POS.page[r.t][1]}%"`)}).join('')
 :FIELDS.map(k=>B('fk',`cp f ${LAY[k][1]?'l':''} ${fieldAsk(x.f,k)?'a':''} ${U.k==k?'s':''}`,`<small>${FN[k]}</small><b>${esc(fieldSays(x.f,k))}</b>`,`data-k="${k}" style="top:${LAY[k][0]}%"`)).join('');
 return`<div class="page">${hd(KIND[x.real],'later')}<div class="in" id="in">${looks(x)}${x.real=='page'?dayRow(x):''}<div class="ov">${pic(x)}${chips}</div>${U.t||U.k?'<div style="height:330px;background:#2b2a26"></div>':''}</div><div class="foot" id="foot">${foot(x)}</div></div>${U.t?`<div class="sheet">${editor(x,U.t)}</div>`:U.k?`<div class="sheet"><h2>${FN[U.k]}</h2>${field(x,U.k)}${B('shut','p mt','Done')}</div>`:''}`};

// ---------- 3, one at a time ----------
const steps=x=>x.real=='page'?['day',...ROWS.map(r=>r.t)]:FIELDS;
const v3=x=>{const L=steps(x),i=x.i,k=L[i],end=i>=L.length,crop=(y,w='')=>`<div class="crop ${w}"><img src="${PIC[x.real]}" alt="This piece of your photo" style="transform:translateY(-${y}%)"></div>`;
 const head=hd(KIND[x.real],'later',`<span class="cnt">${end?'All seen':`${i+1} of ${L.length}`}</span>`)+`<div class="stp"><i style="width:${i/L.length*100}%"></i></div>`;
 if(end)return`<div class="page">${head}<div class="in" id="in">${looks(x)}${x.real=='page'?dayRow(x)+ROWS.map(r=>wrow(x,r)).join(''):FIELDS.map((k,j)=>B('goto',`wr ${fieldAsk(x.f,k)?'a':''}`,`<b style="grid-column:1/3;font-size:16px;font-weight:400">${FN[k]}</b><em style="font-size:16px;color:var(--text)">${esc(fieldSays(x.f,k))}</em>`,`data-i="${j}"`)).join('')}</div><div class="foot" id="foot">${foot(x)}</div></div>`;
 if(x.real=='label'){const w=k=='days'?(x.f.days===''?'Type the days':daysBad(x.f)?'Look at the label again':''):'';return`<div class="page">${head}<div class="v3b">${crop(Math.min(89,POS.label[k][1]),'wide')}<div class="fm">${field(x,k)}</div></div><div class="foot" id="foot">${v3foot(x,k)}</div></div>`}
 if(k=='day')return`<div class="page">${head}<div class="v3b">${looks(x)}${crop(11,'wide')}<div class="hero"><span style="margin:0">Weighed on</span><b style="font-size:42px;margin:4px 0 14px">${nice(x.day)}</b></div></div><div class="foot">${B('cal','t','Another day')}${B('nx','p','Right, go on')}</div></div>`;
 return`<div class="page">${head}${crop(POS.page[k][1])}<div class="v3b">${editor(x,k,0)}</div><div class="foot" style="padding:0">${B('pv','t','The one before')}</div></div>`};
const v3foot=(x,k)=>{const w=k=='days'?(x.f.days===''?'Type the days':daysBad(x.f)?'Look at the label again':''):'';return`<div class="duo">${B('pv','t','The one before',x.i?'':'disabled style="opacity:.3"')}${B('nx','p',w||(k=='batch'&&!x.f.batch?'Leave it for later':'Right, go on'),w?'disabled':'')}</div>`};

// ---------- around it, the same in every version ----------
const TILES=[['Move a group','mv'],['Dip','dip'],['Count','cnt'],['Birth','add'],['Wean','wean'],['Buy cattle','inn'],['Sell cattle','out'],['Vet\'s visit','vet']];
const waits=()=>F().items.filter(x=>x.st!='done'&&x.st!='reading'||x.st=='reading'&&U.it!=x.id);
const arow=x=>{const[t,s]=x.st=='wait'?['Photo of today','Waits for signal']:x.st=='reading'?['Photo of today','Being read']:!x.kind?['Photo of today','What is it?']:x.st=='part'?[KIND[x.real],pl(left(x),'question')+' left']:[KIND[x.real],'Ready to check'];return B('item','rw',`${ic('cam')}<span><b>${t}</b><small>${s}</small></span>${ic('go',20)}`,`data-i="${x.id}"`)};
const saved=()=>F().items.filter(x=>x.st=='done'||x.st=='part');
const drow=x=>{const n=ROWS.filter(r=>x.s[r.t]).length;return B('did','rw',`<span><b>${x.real=='page'?`Weighed ${n} cattle`:`${esc(x.f.name)} added`}</b><small>${x.real=='page'?`${nice(x.day)}, from a photo`:'To Medicine, from a photo'}</small></span><em>Today</em>${ic('go',20)}`,`data-i="${x.id}"`)};
const work=()=>{const w=waits(),d=saved();return`<div class="page work">${hd('Work')}<div class="in" id="in"><div class="pd" style="padding-bottom:2px">${B('none','p','Start new session')}</div><div class="grid">${TILES.map(([t,i])=>B('none','',ic(i)+t)).join('')}${B('photo','',ic('cam')+'Take a photo')}</div>${pt('Needs attention',w.length||'')}${w.length?w.map(arow).join(''):'<p class="lead q0">Nothing needs attention</p>'}${d.length?pt('Done')+d.map(drow).join(''):''}</div><div class="tabs nav">${['Farm','Work','Herd'].map(t=>B(t=='Work'?'stay':'none','',`${t}${t=='Work'&&w.length?`<i class="bd">${w.length}</i>`:''}`,`aria-pressed="${t=='Work'}"`)).join('')}</div></div>`};
const reading=x=>`<div class="page">${hd('Reading your photo','leave')}<div class="rd">${pic(x,'')}<i></i></div><div class="foot">${B('leave','p ol','Go on with other work')}</div></div>`;
const sheet=(h,b)=>`<div class="veil" data-do="shut"></div><div class="sheet"><h2>${h}</h2>${b}</div>`;
const SHEETS={
 ask:()=>sheet('May StockMan read your photos?',`<p class="say">StockMan sends your photos to an AI service outside South Africa, to read them. Its name stands here once it is chosen. It may keep them for up to 30 days.</p><p class="say">Leave out people, ID numbers and phone numbers. You can always type it yourself.</p>${B('yes','p','Yes, for this farm')}${B('no','t','No, I type it myself')}`),
 take:()=>sheet('Take a photo',`<p class="was" style="margin-top:0">Your camera opens here in the app, or you choose a photo that is on the phone. Pick one to try:</p><div class="th3">${[['page','Page with weights'],['label','Medicine label'],['gate','Something else']].map(([k,t])=>B('shoot','',`<img src="${PIC[k]}" alt="">${t}`,`data-k="${k}"`)).join('')}</div>${B('sig','tryo',U.off?'No signal now':'Try it without signal',`aria-pressed="${!!U.off}"`)}${B('shut','t','Cancel')}`),
 what:()=>sheet('What is this?',`${pic(item(),'pre')}<div class="an" style="grid-template-columns:1fr">${Object.entries(KIND).map(([k,t])=>B('is','ab',t,`data-k="${k}"`)).join('')}${B('is','ab','Something else','data-k="else"')}</div>${B('shut','t','Later')}`),
 wait:()=>sheet('This photo waits for signal',`${pic(item(),'pre')}<p class="say">It is read by itself when there is signal. You can go on working, or type it yourself.</p>${B('sigback','tryo','To try: signal is back')}${B('drop','t','Remove the photo')}${B('shut','t','Close')}`),
 did:()=>{const x=item();return sheet(x.real=='page'?'Weights from a photo':esc(x.f.name),`${pic(x,'pre')}<p class="say">${x.real=='page'?`${wts(ROWS.filter(r=>x.s[r.t]).length)} of ${nice(x.day)}. The photo stays here, so you can look again.`:`In Medicine, with ${+x.f.days?`no slaughter for ${esc(x.f.days)} days`:'no days without slaughter'}. ${x.f.batch?`Batch ${esc(x.f.batch)} is ready for the next session.`:'The batch is asked at the next session.'}`}</p>${B('undo','t','Take all of it back','style="color:var(--warn)"')}${B('shut','t','Close')}`)},
 cal:()=>{const x=item(),[y,m]=(U.mon||x.day.slice(0,7)).split('-').map(Number),n=new Date(Date.UTC(y,m,0)).getUTCDate(),f=(new Date(Date.UTC(y,m-1,1)).getUTCDay()+6)%7,mm=String(m).padStart(2,'0');return sheet('When were they weighed?',`<div class="cm">${B('mon','',ic('pre'),'data-d="-1" aria-label="The month before"')}<b>${MON[m-1]} ${y}</b>${B('mon','',ic('go'),`data-d="1" aria-label="The next month" ${y==2026&&m==12?'disabled':''}`)}</div><div class="cg">${['M','T','W','T','F','S','S'].map(d=>`<i>${d}</i>`).join('')}${'<span></span>'.repeat(f)}${Array.from({length:n},(_,i)=>{const d=`${y}-${mm}-${String(i+1).padStart(2,'0')}`;return B('day','',i+1,`data-v="${d}" aria-pressed="${x.day==d}" ${d>'2026-12-25'?'disabled':''}`)}).join('')}</div>${B('shut','t','Cancel')}`)}};

// ---------- drawing ----------
const NAMES=['Beside','On the photo','One by one'];
const ph=document.getElementById('ph'),$=i=>document.getElementById(i);
let sawPos='';
function draw(keep=1){const o=$('in'),y=o?.scrollTop||0,py=$('pn')?.scrollTop||0,px=$('pn')?.scrollLeft||0,x=item();
 ph.innerHTML=(F().page=='check'?[v1,v2,v3][S.v](x):F().page=='read'?reading(x):work())+(U.sh?SHEETS[U.sh]():'')+(U.toast?`<div class="toast" role="status"><span>${U.toast}</span></div>`:'');
 const n=$('in');if(n&&keep)n.scrollTop=y;const p=$('pn');if(p){p.scrollTop=py;p.scrollLeft=px}
 aim();around()}
// The line that is being looked at comes into view on the photo.
function aim(){const x=item(),k=U.t||U.k;if(!k||F().page!='check'){sawPos='';return}if(sawPos==k+U.big)return;sawPos=k+U.big;const at=POS[x.real][k];if(!at)return;
 if(S.v==0){const p=$('pn'),w=p.firstElementChild;p.scrollTop=w.offsetHeight*at[1]/100-p.clientHeight/2;if(U.big)p.scrollLeft=0}
 if(S.v==1){const n=$('in'),w=n.querySelector('.ov');const s=ph.querySelector('.sheet'),room=ph.clientHeight-n.offsetTop-(s?s.offsetHeight:0);n.scrollTop=w.offsetTop+w.offsetHeight*at[1]/100-Math.max(24,room/2)}}
const ABOUT=['The photo stays on top, and what was read stands below it, in the forms you know.','What was read stands on your own page or label. A tap on it changes it.','One weight or one field at a time, in large letters, under that piece of the photo.'];
const TODO=['Take a photo of the page with weights.','The app can\'t read 0027. Put its weight in.','0034 and 0061 have a question. Answer both.','One weight was read wrong, and nothing marks it. Find it and repair it.','Save the weights.','Take a photo of the medicine label and save it.','Take a photo without signal.'];
const did=()=>{const d=F().did;for(const x of F().items)if(x.real=='page'&&x.kind){if(x.v['0027']||x.a['0027'])d.b=1;if(x.a['0061']&&!asks(x,'0034'))d.c=1;if(x.v[WRONG[S.v][0]]===row(WRONG[S.v][0]).k)d.d=1}return[d.a,d.b,d.c,d.d,d.e,d.f,d.g]};
function around(){$('vers').innerHTML=NAMES.map((n,i)=>`<button data-ver="${i}" aria-pressed="${S.v==i}"><i class="nr">${i+1}</i>${n}</button>`).join('');$('about').textContent=ABOUT[S.v];
 const d=did();$('todo').innerHTML=TODO.map((t,i)=>`<li class="${d[i]?'ok':''}">${t}</li>`).join('');const n=d.filter(Boolean).length;$('goj').textContent=n?`${n} of ${d.length} done`:'What to try'}
const say=t=>{U.toast=t;clearTimeout(say.h);say.h=setTimeout(()=>{U.toast=null;ph.querySelector('.toast')?.remove()},3200)};
const toWork=t=>{F().page='work';U={};if(t)say(t);draw(0)};
const openIt=x=>{U={it:x.id};if(x.st=='wait')U.sh='wait';else if(!x.kind)U.sh='what';else{F().page='check';if(x.real=='page')F().did.a=1;x.i=S.v==2?(x.st=='part'?Math.max(0,steps(x).findIndex(t=>t!='day'&&asks(x,t))):x.i):0}draw(0)};
const read=x=>{x.st='reading';setTimeout(()=>{if(x.st!='reading')return;x.st='ready';x.kind=x.real=='gate'?null:x.real;if(x.off)S.f.forEach(f=>{if(f.items.includes(x))f.did.g=1});if(!F().items.includes(x))return;if(F().page=='read'&&U.it==x.id){F().page='work';openIt(x)}else if(F().page=='work'&&!U.sh)draw()},1500)};
const next=x=>{U.t=U.k=U.buf=U.tags=null;if(S.v==2){const L=steps(x),n=L.length;if(x.seen){const q=L.findIndex(t=>x.real=='page'&&t!='day'&&asks(x,t));x.i=q<0?n:q}else if(x.i<n)x.i++;if(x.i>=n)x.seen=1}draw()};
const cur=x=>S.v==2&&F().page=='check'&&!U.t?steps(x)[x.i]:U.t;
const DO={
 none(){say('Not in this round');draw()},stay(){},shut(){const h=U.sh;U.sh=U.t=U.k=U.buf=U.tags=U.mon=null;if(h&&F().page=='work')U={toast:U.toast};draw()},
 photo(){U={sh:F().yes?'take':'ask'};draw()},yes(){F().yes=1;U.sh='take';draw()},no(){U={};say('Nothing is sent. You type as always.');draw()},sig(){U.off=!U.off;draw()},
 shoot(e){const x={id:++F().n,real:e.k,st:'wait',v:{},a:{},s:{},sure:{},day:'2026-12-20',i:0,off:!!U.off,f:{name:'Voorbeeld LA',use:'Treat',dose:'1',perKg:'10',young:'1',days:'',batch:'',m:'August',y:'2027'}};F().items.unshift(x);if(x.off)return toWork('No signal. The photo waits.');read(x);U={it:x.id};F().page='read';draw(0)},
 leave(){toWork()},item(e){const x=F().items.find(i=>i.id==e.i);if(x.st=='reading'){U={it:x.id};F().page='read';return draw(0)}openIt(x)},
 sigback(){F().items.filter(x=>x.st=='wait').forEach(read);toWork('Signal is back. Your photo is being read.')},drop(){F().items=F().items.filter(x=>x.id!=U.it);toWork('The photo is removed')},
 is(e){const x=item();if(e.k=='else'){F().items=F().items.filter(i=>i!=x);return toWork('StockMan can\'t read this kind yet. Nothing is saved.')}if(e.k!=x.real){say(e.k=='page'?'No weights were found on this photo':'No label was found on this photo');return draw()}x.kind=e.k;openIt(x)},
 kind(){U.sh='what';U.t=U.k=null;draw()},later(){const x=item();toWork(x.st=='part'?'':'The photo waits under Needs attention')},
 ed(e){const x=item();if(x.s[e.t]){say('Saved already. Change it on the animal\'s card.');return draw()}U.buf=U.tags=U.k=null;if(S.v==2){x.i=steps(x).indexOf(e.t);return draw(0)}U.t=e.t;draw()},goto(e){item().i=+e.i;draw(0)},
 spot(e,ev){const x=item();const b=ev.target.closest('.w').getBoundingClientRect(),y=(ev.clientY-b.top)/b.height*100,p=POS[x.real],k=Object.keys(p).filter(k=>k!='day').sort((a,c)=>Math.abs(p[a][1]-y)-Math.abs(p[c][1]-y))[0];if(!k||Math.abs(p[k][1]-y)>6)return;if(x.real=='page')DO.ed({t:k});else{U.k=k;draw();$('f-'+(k=='exp'?'m':k))?.focus()}},
 big(){U.big=!U.big;draw()},fk(e){U.k=e.k;U.t=null;draw()},
 key(e){let b=U.buf||'';if(e.k=='⌫')b=U.buf==null?'':b.slice(0,-1);else if(e.k==','){if(b&&!b.includes(','))b+=','}else if(b.replace(',','').length<5)b+=e.k;U.buf=b;draw()},
 put(){const x=item(),t=cur(x);if(U.buf){const v=parseFloat(U.buf.replace(',','.'));if(!v)return;x.v[t]=v;if(x.a[t]=='out')delete x.a[t];U.buf=null;if(asks(x,t)=='far')return draw()}else{if(asks(x,t)=='far')x.sure[t]=kg(x,t);if(x.a[t]=='out')delete x.a[t]}next(x)},
 out(){const x=item();x.a[cur(x)]='out';next(x)},addit(){const x=item();x.a[cur(x)]='add';next(x)},tags(){U.tags=1;draw()},untags(){U.tags=0;draw()},tag(e){const x=item();x.a[cur(x)]=e.t;next(x)},
 nx(){next(item())},pv(){const x=item();U.buf=null;if(x.i)x.i--;draw()},
 use(e){item().f.use=e.u;draw()},sure(){const f=item().f;f.sure=f.days;draw()},
 cal(){U.sh='cal';draw()},mon(e){const[y,m]=(U.mon||item().day.slice(0,7)).split('-').map(Number),d=new Date(Date.UTC(y,m-1+ +e.d,1));U.mon=`${d.getUTCFullYear()}-${String(d.getUTCMonth()+1).padStart(2,'0')}`;draw()},day(e){item().day=e.v;U.sh=U.mon=null;draw()},
 save(){const x=item();if(x.real=='label'){x.st='done';F().did.f=1;return toWork(`${esc(x.f.name)} is in Medicine`)}const l=ready(x);l.forEach(r=>x.s[r.t]=1);const q=left(x);x.st=q?'part':'done';F().did.e=1;toWork(`${wts(l.length)} saved${q?`, ${pl(q,'question')} left`:''}`)},
 did(e){U={it:+e.i,sh:'did'};draw()},undo(){const x=item();x.s={};x.st='ready';x.i=0;toWork('Taken back. The photo waits to be checked again.')}};
ph.addEventListener('click',e=>{const b=e.target.closest('[data-do]');if(b&&!b.disabled){U.toast=null;ph.querySelector('.toast')?.remove();DO[b.dataset.do](b.dataset,e)}});
// Typing never redraws the field that is being typed in.
ph.addEventListener('input',e=>{const k=e.target.dataset.f;if(!k)return;const x=item(),f=x.f;f[k]=/perKg|young|days/.test(k)?e.target.value.replace(/\D/g,''):e.target.value;if(f[k]!==e.target.value)e.target.value=f[k];
 if(k=='days'){$('dw').innerHTML=daysBad(f)&&f.days.length<2?'':dayWords(f);e.target.classList.toggle('need',f.days==='')}if(k=='batch'){$('bw').innerHTML=batchWords(f);e.target.classList.toggle('need',!f.batch)}
 const o=$('foot');if(o)o.innerHTML=S.v==2&&x.i<FIELDS.length?v3foot(x,FIELDS[x.i]):foot(x)});
ph.addEventListener('focusin',e=>{const k=e.target.dataset?.f;if(!k||S.v||F().page!='check')return;U.k={perKg:'dose',m:'exp',y:'exp'}[k]||k;const w=ph.querySelector('.pn .w');let b=w.querySelector('.band');if(!b){b=document.createElement('div');b.className='band';w.append(b)}b.style.top=POS.label[U.k][1]+'%';aim()});

// ---------- around the phone ----------
const KEY='photo-helper',P=(()=>{try{return JSON.parse(localStorage['stockman-'+KEY])||{}}catch{return{}}})();
let doc=null,busy=0,again=0,wait;
const note=t=>{$('note').textContent=t},nameOf=i=>i==null?'no pick':i==3?'none':NAMES[i];
const text=()=>`StockMan photo helper. For farmers: ${nameOf(P.pick)}. My own favourite: ${nameOf(P.mine)}.${P.why?' '+P.why:''}`;
const tried=()=>{const v=S.v,o=NAMES.map((n,i)=>{S.v=i;return`${n}: ${did().map((d,j)=>d?j+1:'').filter(Boolean).join(' ')||'-'}`});S.v=v;return o.join('; ')};
async function save(){try{localStorage['stockman-'+KEY]=JSON.stringify(P)}catch{}if(!doc)return note('Copy your pick to the chat when you are done.');if(busy){again=1;return}busy=1;note('Saving');
 try{await doc.set({page:'Photo helper, round 28',pick:P.pick??null,mine:P.mine??null,why:P.why||'',text:text(),tried:tried(),at:new Date().toISOString()});note('Saved. Claude can read it.')}catch{note('Not saved with the page. Copy it to the chat instead.')}busy=0;if(again){again=0;save()}}
const btns=k=>{$(k).innerHTML=['1','2','3','None'].map((n,i)=>`<button data-k="${k}" data-a="${i}" aria-pressed="${P[k]===i}">${n}</button>`).join('')};
const answers=()=>{btns('pick');btns('mine');$('why').value=P.why||''};
$('side').addEventListener('click',e=>{const b=e.target.closest('[data-a]');if(!b)return;const v=+b.dataset.a,k=b.dataset.k;P[k]=P[k]===v?null:v;answers();save()});
$('why').oninput=()=>{P.why=$('why').value;clearTimeout(wait);wait=setTimeout(save,700)};
const go=v=>{if(F().page!='work')F().page='work';S.v=v;U={};draw(0);scrollTo({top:0,behavior:'smooth'})};
$('vers').onclick=e=>{const b=e.target.closest('[data-ver]');if(b)go(+b.dataset.ver)};
$('goj').onclick=()=>$('side').scrollIntoView({behavior:'smooth'});
$('again').onclick=()=>{S.f[S.v]=fresh();go(S.v)};
$('copy').onclick=()=>navigator.clipboard.writeText(text()).then(()=>note('Copied. Paste it in the chat.'),()=>note(text()));
answers();draw(0);
if(window.claude?.use)claude.use('db').then(async db=>{if(!db)return;const d=db.doc('reviews/'+KEY);const s=await d.get().catch(()=>null);if(!s)return;doc=d;
 if(s.exists&&P.pick==null&&P.mine==null&&!P.why){const v=s.data();P.pick=v.pick;P.mine=v.mine;P.why=v.why;answers()}else if(P.pick!=null||P.mine!=null||P.why)save()}).catch(()=>{});
}
