/* what a person does on the farm. It decides which page comes first and what is on it. */
const RL={farmer:['Farmer','Sees the farm first. May do everything.'],foreman:['Foreman','Sees the work first. May do everything.'],worker:['Worker','Starts sessions and works with the cattle']};
const isW=()=>FARM.role=='worker',go1=()=>goP(TBR()[0][0]),work5=view.work,rlN=k=>RL[P[k].role||'farmer'][0];
view.work=()=>FARM.shr?work5().replace(top1('Work'),top2('Work')):work5();
/* one farm on several phones. The farmer gives each person a code, and the code says what that person does. */
const CODE='48291357',cod=c=>c.slice(0,4)+' '+c.slice(4),tell=(k,x,i)=>(P[k].tell??=[]).push({x,i}),UP=ic('<circle cx="9" cy="8" r="3.500"/><path d="M3 20c0-4 2.500-6 6-6s6 2 6 6M18 8v6M15 11h6"/>',22);
/* news about the farm itself stays under the title until it was tapped */
const tellL=c=>{const l=P[me].tell;if(!l?.length||!['home','work','herd'].includes(S.pg)||S.sel||S.find!=null)return;c.querySelector('.hd')?.insertAdjacentHTML('afterend',l.map((x,i)=>`<button class="nl" data-do="tellx" data-i="${i}">${YS}<span>${x.x}</span><u>OK</u></button>`).join(''))};
const doneQ=q=>H4(q?.done?.by&&q.done.by!=who1()?`${esc(q.done.by)} already answered`:'This is already answered')+(q?.done?.x?`<p style="font-size:18px;margin-bottom:8px"><b>${q.done.x}</b>, ${q.done.at}</p>`:'')+CL('Close');
/* the tag goes to one of the two. The other animal keeps its record and waits for a new tag. */
const tagQ=(q,v)=>{const a=tOf(q.o),b=tOf(q.id);if(v=='same'){H[b].out={x:'Recorded twice',d:TD,why:'Same animal as '+a};return`${q.t} is one animal`}const lose=x=>{x.nt=1;delete x.fl};if(v==q.o)lose(H[b]);else{const x=H[a],y=H[b];H[a]=y;H[b]=x;lose(x)}const n=v==q.o?q.a:q.b;for(const t of[a,b])H[t].ev.unshift({d:TD,x:'Tag checked',v:`${q.t} is ${n.by}'s ${n.x}`});return`${q.t} is ${n.by}'s ${esc(n.x)}`};
/* taking over is asking: the other phone gives the session up at its next contact, when nothing is half typed there */
const reqM=()=>V?.req?.by==me,half5=s=>!!(s.tag&&(s.s||s.ask||Object.values(s.pick||{}).some(Boolean)));
const tovGo=()=>{const r=V?.req;if(!r||!FARM.shr||JAM||Date.now()-r.t<2200)return;const on=me,k=r.by=='A'?'B':'A',flip=on!=r.by;if(!V.ses[k]||(flip?P[r.by].ctx.S:S).live){V.req=null;return paint()}
 if(!P.A.on||!P.B.on||half5(flip?S:P[k].ctx.S))return;V.req=null;const s=clone(V.ses[k]);if(flip){keepCtx();loadCtx(r.by)}
 jEnd(k,'');P[k].ctx.S.toast='';V.hand={from:k,to:me,ses:s,at:hm()};act.take();tell(k,`${esc(who1())} took over ${esc(s.camp)}. What you saved is in it.`);after('take');say(`${esc(s.camp)} is on your phone now`,2600);if(flip){keepCtx();loadCtx(on);S.toast='';mark0()}marks();paint()};
setInterval(tovGo,700);
/* a farm always keeps a farmer */
const last1=k=>P[k].role=='farmer'&&P[k=='A'?'B':'A'].role!='farmer',ONEF='A farm needs a farmer. Make someone else farmer first.';
/* someone who was taken off sees it at the next contact. What was not sent stays behind. */
const offF=k=>{const s=k==me?S:P[k].ctx.S;P[k].kick=0;P[k].out=[];P[k].off=`${esc(P[k=='A'?'B':'A'].n)} took you off ${esc(FARM.n)}`;jEnd(k,'');Object.assign(s,{pg:'which',sh:'',tag:null,un:null,toast:''})};
const seen5=k=>k==me?'':P[k].on&&P[me].on?'Up to date':`Last news ${P[me].seen}`,manage=()=>FARM.role!='worker';
const prof5=view.prof,regok5=act.regok,sinok5=act.sinok,qok5=act.qok,undo5=act.undo1,wel5=view.wel;
const codF=()=>{const n=(S.cd||'').length;return`<button class="p" data-do="cdok" ${n<8?'disabled':''}>${!n?'Type the code':n<8?`${8-n} more digit${n<7?'s':''}`:'Find the farm'}</button>`};
Object.assign(view,{
 which:()=>`<div class="hd"><h3>Welcome, ${esc(who1())}</h3></div>${P[me].off?`<p class="smp">${P[me].off}</p>`:''}<div class="scr" ${TOP}><div class="fst rol"><button data-do="fstart"><b>Start a farm</b><small>For the first person of the farm</small></button><button data-do="fjoin"><b>Join a farm</b><small>With the code someone gave you</small></button></div></div>`,
 fnew:()=>hd1('Name of your farm','which')+`<div class="scr" ${TOP}><div class="fd"><input class="tin" data-tx="tn" aria-label="Name of your farm" maxlength="30" autocomplete="off" value="${esc(S.tn||'')}"></div></div><div class="ft f1"><button class="p" data-do="fnok">Next</button></div>`,
 code:()=>hd1('Join a farm','which')+`<div class="scr" ${TOP}><div class="fd"><label>Code<input data-cd class="cdi" inputmode="numeric" autocomplete="one-time-code" maxlength="9" value="${esc(S.cd?cod(S.cd).trim():'')}"></label>${S.cdb?'<p class="sk" role="alert" style="font-weight:600">This code does not work. Ask for a new one.</p>':''}</div></div><div class="ft f1">${codF()}</div>`,
 ppl:()=>{const i=FARM.inv,r=k=>`<button class="gl pr3" data-do="${k==me||!manage()?'nil':'pers'}" data-v="${k}">${face(k)}<span><b>${esc(P[k].n)}${k==me?', you':''}</b><small>${rlN(k)}</small></span><span class="mt">${seen5(k)}</span>${k==me||!manage()?'<i></i>':RT}</button>`;return hd1('People','prof')+`<div class="scr" data-keep="pp" ${TOP}>${r(me)}${P[him()].in?r(him()):''}${i&&manage()?`<button class="gl pr3" data-do="inv2"><i class="av sm no"></i><span><b>${RL[i.role][0]}</b><small>Not joined yet</small></span><span class="mt">${cod(i.code)}</span>${RT}</button>`:''}</div>${manage()?`<div class="ft f1"><button class="p" data-do="inv">Invite someone</button></div>`:''}`},
 prof:()=>{let h=prof5();if(!FARM.shr)return h;const row=(d,x,r)=>`<button class="gl" data-do="${d}"><span><b>${x}</b></span><span class="mt">${r}</span>${d=='nil'?'<i></i>':RT}</button>`,n=1+(P[him()].in?1:0);
  h=h.replace('data-do="home" aria-label="Back"','data-do="go1" aria-label="Back"').replace(gp('Farm'),gp('Farm')+row('ppl','People',n)+row('nil','What I do',rlN(me))).replace('Only on this phone','On this phone and online');return isW()?h.replace(/<button class="gl" data-do="(pff|pfb|meds|fown|fsam)">.*?<\/button>/gs,''):h}
});
const rolP=(d,cur)=>`<div class="qs" role="radiogroup">${Object.entries(RL).map(([k,[x,s]])=>`<button class="pk" role="radio" data-do="${d}" data-v="${k}" aria-checked="${cur==k}"><b>${x}</b><small>${s}</small></button>`).join('')}</div>`;
const pfw5=SHEET.pfw;
Object.assign(SHEET,{
 inv:()=>H4('What will this person do?')+rolP('invr',S.ir)+B1('invk',S.ir?'Make a code':'Choose one','p',S.ir?'':'disabled')+CL('Cancel'),
 inv2:()=>{const i=FARM.inv;return i?H4(`Code for a ${RL[i.role][0].toLowerCase()}`)+`<p class="cdb">${cod(i.code)}</p><p style="margin-bottom:8px">The other person installs StockMan, creates an account and chooses <b>Join a farm</b>. The code works once, until tomorrow.</p>`+B1('invs','Send the code')+B1('invx','Take the code back','s')+CL('Close'):H4('This code was used')+CL('Close')},
 pers:()=>{const k=him();return H4(esc(P[k].n))+rolP('persr',S.ir)+(last1(k)&&S.ir!='farmer'?`<p style="margin-top:10px">${ONEF}</p>`:'')+B1('persk',S.ir==P[k].role?'Nothing changed':`Make ${esc(P[k].n)} ${S.ir=='worker'?'a':'the'} ${RL[S.ir][0].toLowerCase()}`,'p',S.ir==P[k].role||last1(k)?'disabled':'')+B1('persx',`Take ${esc(P[k].n)} off the farm`,'s')+CL('Close')},
 persx:()=>{const k=him(),b=V.ses[k],n=esc(P[k].n),near=P[k].on&&P[me].on,x=t=>`<p style="margin-bottom:8px">${t}</p>`;return H4(`Take ${n} off ${esc(FARM.n)}?`)+(last1(k)?x(ONEF):!P[me].on?x('This needs signal.'):b&&near?x(`${n} is busy with ${esc(b.camp)}. Take it over first, so nothing is lost.`):b?`<p class="sk" style="font-weight:600;margin-bottom:8px">${n}'s phone can't be reached. ${esc(b.camp)} stops with the ${doneN(b)} of ${b.all.length} that arrived. What is only on that phone won't come in.</p>`:x(`What ${n} recorded stays. The farm goes from that phone.`))+(last1(k)?'':b&&near?B1('tovr',`Take over ${esc(b.camp)}`):B1('persy',b?`Take ${n} off anyway`:`Take ${n} off`,'p',P[me].on?'':'disabled'))+CL('Cancel')},
 cdj:()=>H4(`Join ${esc(FARM.n)}?`)+`<table class="sum"><tr><td>From</td><td>${esc(P[him()].n)}</td></tr><tr><td>You are the</td><td>${RL[FARM.inv.role][0]}</td></tr><tr><td>Cattle</td><td>${herdAll().length}</td></tr></table>`+B1('cdy','Join the farm')+CL('Cancel'),
 pfw:()=>FARM.shr?H4('Where are my records?')+'<p>On this phone first, so everything works without signal.</p><p style="margin-top:8px">With signal they go online by themselves, and the others on the farm see them.</p>'+CL('Close'):pfw5(),
 tovr:()=>{const k=him(),o=P[me].oth;if(!o)return H4('That session is finished')+CL('Close');const no=S.live?`Finish ${esc(S.camp)} first`:!P[me].on?'This needs signal':'';return H4(`Take over ${esc(o.camp)}?`)+`<table class="sum"><tr><td>Done</td><td>${doneN(o)} of ${o.all.length}</td></tr></table><p style="margin-bottom:8px">${esc(P[k].n)}'s phone gives it up once nothing is half typed there. All that ${esc(P[k].n)} saved comes with it.</p>`+B1('tovk',no||'Take over','p',no?'disabled':'')+CL('Not now')}
});
Object.assign(act,{
 nil(){return 1},go1(){go1()},which(){P[me].off='';goP('which',1)},tellx(d){P[me].tell.splice(+d.i,1)},
 regok(){if(!FARM.shr)return regok5();const a=A1();P[me].n=a.nm.trim();FARM.mail=a.ml.trim();S.ac=null;goP('which')},sinok(){if(!FARM.shr)return sinok5();const n=FARM.n;sinok5();FARM.n=n;if(S.pg=='first')goP('which')},
 fstart(){S.tn='';goP('fnew')},fnok(){const n=(S.tn||'').trim();if(!n)return void say('Type the name of your farm',2000);FARM.n=n;FARM.role='farmer';P[me].in=true;goP('first')},
 fjoin(){S.cd='';S.cdb=false;goP('code')},cdok(){if(FARM.inv&&S.cd==FARM.inv.code)S.sh='cdj';else S.cdb=true},
 cdy(){const i=FARM.inv;FARM.role=i.role;P[me].in=true;FARM.inv=null;S.sh='';go1();tell(him(),`${esc(who1())} joined as ${RL[i.role][0].toLowerCase()}`);say(`You are on ${esc(FARM.n)} now`,2600)},
 ppl(){goP('ppl')},inv(){S.ir='';S.sh=FARM.inv?'inv2':'inv'},inv2(){S.sh='inv2'},invr(d){S.ir=d.v;return soft()},invk(){FARM.inv={role:S.ir,code:CODE};S.sh='inv2'},invs(){say('The phone asks how to send it, such as WhatsApp',2600)},invx(){FARM.inv=null;S.sh=''},
 pers(){S.ir=P[him()].role;S.sh='pers'},persr(d){S.ir=d.v;return soft()},persk(){const k=him(),s=P[k].ctx.S;P[k].role=S.ir;S.sh='';if(!s.live){s.pg=S.ir=='farmer'?'home':'work';s.sh='';s.tag=null}tell(k,`${esc(who1())} made you ${RL[S.ir][0].toLowerCase()}`);say(`${esc(P[k].n)} is ${S.ir=='worker'?'a':'the'} ${RL[S.ir][0].toLowerCase()} now`,2200)},
 persx(){S.sh='persx'},persy(){const k=him(),b=V.ses[k]&&clone(V.ses[k]);P[k].in=false;P[k].role='';P[k].tell=[];if(b){V.ses[k]=null;P[me].oth=null;V.hand={from:k,to:me,ses:b,at:hm()};P[me].hand=V.hand}if(P[k].on)offF(k);else P[k].kick=1;S.sh='';say(`${esc(P[k].n)} is off the farm`,2200)},
 tovr(){S.sh='tovr'},tovk(){V.req={by:me,t:Date.now()};S.sh=''},tovx(){V.req=null;S.sh=''},
 qok(){const q=S.q.find(x=>x.id==S.qi);if(!q||q.done){S.sh='q';return}qok5();const x=S.un.msg;q.done.x=x;q.done.at=hm();if(FARM.shr&&P[him()].role!='worker')tell(him(),`${esc(who1())} answered: ${x}`,q.id)},
 undo1(){const was=openQ().map(q=>q.id);undo5();for(const q of openQ())if(!was.includes(q.id))P[him()].tell=(P[him()].tell||[]).filter(t=>t.i!=q.id)}
});
el.addEventListener('input',e=>{if(!('cd'in e.target.dataset))return;S.cd=e.target.value.replace(/\D/g,'').slice(0,8);S.cdb=false;e.target.value=cod(S.cd).trim();cur.querySelector('.ft').innerHTML=codF()});
/* both people did something without signal: moved the same group, moved the same animal and used the same tag */
const clash=()=>{reset();shift.m=-95;for(const k of'AB')Object.assign(P[k],{on:false,heard:hm(),seen:hm()});V.seen={A:hm(),B:hm()};
 const put=(t,g)=>{act.hgo({t});act.hform({v:'group'});S.hf.g=g;act.hsave();after('hsave');S.tag=S.hf=null},add=(t,n,g,c)=>{joins(t,n,g,{d:TD,x:'Added by hand',v:''},{c});logIt(TD,`${t} added`,n,[g]);after('add')};
 shift.m=-70;io1('move',{g:'Group 3',c:'Dam'});run1(['isave']);shift.m=-52;put('0021','Group 2');shift.m=-40;add('0450','Nguni cow','Group 1','b');S.un=S.io=null;act.home();keepCtx();
 loadCtx('B');mark0();shift.m=-61;io1('move',{g:'Group 3',c:'House'});run1(['isave']);shift.m=-44;put('0021','Group 5');shift.m=-31;add('0450','Angus heifer','Group 5','y');S.un=S.io=null;act.home();keepCtx();loadCtx('A');mark0();shift.m=0};
