/* a visit of the vet: who came, which cattle, what was done, and the report as a photo now or later. It shows on each animal and under Done. */
TI.vet=ic('<path d="M7 3v5a4 4 0 0 0 8 0V3M11 12v3a4.500 4.500 0 0 0 9 0v-2"/><circle cx="20" cy="11" r="2"/>');
const VW=['Pregnancy check','Sick animal','Blood test','Vaccination','Bull test','Advice'],VETS=()=>[...new Set((S.did.vet||[]).map(v=>v.who))].slice(0,3);
IO.vet={k:'vet',who:'',nw:'',wt:[],ids:[],med:'None',prod:'',days:'',note:'',rep:'',pic:'',when:'Today',date:''};
const vWho=()=>(S.io.who=='Another'||!VETS().length?S.io.nw:S.io.who).trim(),vMed=()=>S.io.med=='None'||!S.io.ids.length?'':S.io.med=='Other'?S.io.prod.trim():S.io.med,vetBy=id=>(S.did.vet||[]).find(v=>v.id==id);
const RW={later:'Report still to come',no:'No report'},vetB=id=>{const v=vetBy(id);return!v?'':v.pic?`<button class="vth" data-do="vsee" data-v="${id}" aria-label="Open the report"><i style="background-image:url(${v.pic})"></i>Report</button>`:v.rep=='later'?`<label class="vth"><i>${ic('<path d="M12 6v12M6 12h12"/>',18)}</i>Add the report<input type="file" accept="image/*" data-vr="${id}" hidden></label>`:''};
const vetAt=()=>(S.did.vet||[]).filter(v=>v.rep=='later'&&!v.pic).map(v=>({k:'set',h:`<label class="at"><span class="gi">${TI.vet}</span><span><b>Report from ${esc(v.who)}</b><small>Visit of ${rel(v.d)}, take a photo of it</small></span>${RT}<input type="file" accept="image/*" data-vr="${v.id}" hidden></label>`}));
PAGE.vet=()=>{const f=S.io,l=VETS(),own=f.who=='Another'||!l.length;return iln('Vet',(l.length?ich('who',two([...l,'Another']),'c2'):'')+(own?`<div style="height:${l.length?6:0}px"></div>${iin('nw','Name of the vet',30,'placeholder="Name of the vet"')}`:''))
 +iln('What was done',`<div class="ch c2">${VW.map(x=>`<button data-do="vwt" data-v="${x}" aria-pressed="${f.wt.includes(x)}">${x}</button>`).join('')}</div>`)
 +iln('Cattle',(f.ids.length?tagL(f.ids):'')+`<button class="gv" data-do="vpick">${f.ids.length?'Change the cattle':'Choose the cattle'}</button>`)
 +iln('The vet said',iin('note','What the vet said',120,'placeholder="In a few words"'))
 +(f.ids.length?iln('Medicine given',ich('med',two([...medU('t').map(m=>m.n),'Other','None']),'c2')+(f.med=='Other'?`<div style="height:6px"></div>${iin('prod','Name of the medicine',40,'placeholder="Name on the bottle"')}`:''))+(f.med!='None'?iln('No slaughter',`<div class="un1">${iin('days','Days without slaughter',3,'inputmode="numeric"')}<span>days, ask the vet</span></div>`):''):'')
 +iln('Report',f.pic?`<div class="vpc"><i style="background-image:url(${f.pic})"></i><button class="s" data-do="vpx">Take it away</button></div>`:`<label class="gv" style="border-style:dashed">${ic('<path d="M4 8h4l1.500-2.500h5L16 8h4v11H4z"/><circle cx="12" cy="13" r="3.200"/>',22)}Take a photo<input type="file" accept="image/*" data-vr="" hidden></label><div style="height:6px"></div>${ich('rep',[['later','Comes later'],['no','No report']],'c2')}`)
 +iWhen('When')};
ioMiss0.vet=()=>{const f=S.io;return!vWho()?'Who was the vet?':!f.wt.length?'Choose what was done':f.med!='None'&&f.ids.length&&!vMed()?'Type the medicine':vMed()&&n0(f.days)==null?'Enter the days no slaughter':!f.pic&&!f.rep?'Add the report, or say when':dNow()};
ioBtn0.vet=()=>`Save the visit${S.io.ids.length?` for ${S.io.ids.length==1?S.io.ids[0]:many(S.io.ids.length)}`:''}`;
/* medicine the vet gave keeps the animal from slaughter, the same as the farmer's own */
const vetDo=()=>{const f=S.io,b=snap(),d=ioWhen(),m=vMed(),who=vWho(),id='v'+ ++uid,v=[who,up(f.wt.join(', ').toLowerCase()),f.note.trim(),m&&`${m} given`].filter(Boolean).join('. ');(S.did.vet??=[]).unshift({id,who,d,wt:f.wt,note:f.note.trim(),m,n:f.ids.length,rep:f.rep,pic:f.pic});
 for(const t of f.ids){const a=H[t];a.ev.unshift({d,x:'Vet\'s visit',v,vi:id});if(m&&n0(f.days)){const h=day(n0(f.days),d);if(!(a.hold>h))a.hold=h}}
 logIt(d,`Vet's visit, ${who}`,[f.wt.join(', '),f.ids.length?many(f.ids.length):''].filter(Boolean).join(', '),[...new Set(f.ids.map(t=>H[t].g))].filter(g=>GR[g]));S.log.find(l=>l.x==`Vet's visit, ${who}`&&!l.vi).vi=id;S.sh='';S.io=null;S.un={t:'',msg:`Visit of ${esc(who)} saved`,b};S.back=true;S.pg='work';S.y=0};
const isaveV=act.isave,isetV=act.iset,ipickV=act.ipick;
Object.assign(act,{
 isave(){if(S.io.k!='vet')return isaveV();if(vMed()){S.sh='vetq';return}vetDo()},vyes(){vetDo()},
 iset(d){const f=S.io;if(f.k=='vet'&&d.j=='med')f.days=f.med==d.v?'':medN(d.v)?.s??'';return isetV(d)},
 vwt(d){const l=S.io.wt;S.io.wt=l.includes(d.v)?l.filter(x=>x!=d.v):[...l,d.v];return softI()},vpx(){S.io.pic='';return softI()},
 vpick(){const f=S.io;pickC({ttl:'Which cattle?',back:'io',min:0,btn:n=>n?`Use ${many(n)}`:'No cattle, only a visit',ok:a=>{f.ids=a;toBack()}},f.ids)},
 vsee(d){S.vs=d.v;S.sh='vsee'}
});
Object.assign(SHEET,{
 vetq:()=>{const f=S.io,h=n0(f.days);return H4(`Medicine given to ${f.ids.length==1?f.ids[0]:many(f.ids.length)}?`)+tagsOf(f.ids)+`<table class="sum"><tr><td>Medicine</td><td>${esc(vMed())}</td></tr><tr><td>Given by</td><td>${esc(vWho())}</td></tr><tr><td>No slaughter</td><td>${h?'until '+nice(day(h,ioWhen())):'0 days'}</td></tr></table>`+B1('vyes','Yes, save the visit')+CL('Not yet')},
 vsee:()=>{const v=vetBy(S.vs);return H4(`Report from ${esc(v.who)}`)+`<p class="mt" style="margin-bottom:10px">${up(rel(v.d))}, ${esc(v.wt.join(', ').toLowerCase())}${v.n?`, ${many(v.n)}`:''}</p>${v.note?`<p style="margin-bottom:10px">${esc(v.note)}</p>`:''}<img class="vim" alt="Photo of the report" src="${v.pic}">`+CL('Close')}
});
el.addEventListener('change',e=>{const D=e.target.dataset;if(!('vr'in D)||!e.target.files[0])return;const i=new Image();i.onload=()=>{const c=document.createElement('canvas'),k=Math.min(1,900/Math.max(i.width,i.height));c.width=i.width*k;c.height=i.height*k;c.getContext('2d').drawImage(i,0,0,c.width,c.height);const x=c.toDataURL('image/jpeg',.8),v=D.vr&&vetBy(D.vr);if(v){v.pic=x;S.un=null;say('The report is saved',1800)}else if(S.io)S.io.pic=x;URL.revokeObjectURL(i.src);paint()};i.src=URL.createObjectURL(e.target.files[0])});
