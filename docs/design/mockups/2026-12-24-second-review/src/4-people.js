/* one farm on one phone: the people in it, each with a name and a PIN. No roles, everyone may do everything. */
const FARM={},farm0=()=>Object.assign(FARM,{n:'Sample Farm',ppl:[{n:'Anna',pin:'1111'},{n:'Ben',pin:'2222'}],two:false,role:'',num:false}),CP0=[...CP];farm0();
const ini=n=>esc((n||'?').trim()[0]?.toUpperCase()||'?'),who1=()=>P.A.n,av=(n,c='')=>`<i class="av ${c}">${ini(n)}</i>`;
const top2=x=>`<div class="hd"><h3>${x}</h3><button class="ib" data-do="hfind" aria-label="Find a tag number">${SE}</button>${FARM.two?'':`<button class="ib" data-do="ppl" aria-label="${esc(who1())} is working. People">${av(who1())}</button>`}</div>`;
const hd1=(x,b,r='')=>`<div class="hd bk"><button class="ib" data-do="${b}" aria-label="Back">${BK}</button><h3>${x}</h3>${r}</div>`,TOP='style="border-top:3px double var(--c-main)"';
const pinB=()=>{const p=S.pn;return`<div class="pnt">${av(p.n,'b')}<h4>${{in:esc(p.n),new:`Choose a PIN, ${esc(p.n)}`,again:'Type it once more'}[p.m]}</h4><div class="dots ${p.bad?'bad':''}" role="img" aria-label="${p.s.length} of 4 numbers">${[0,1,2,3].map(i=>`<i class="${i<p.s.length?'on':''}"></i>`).join('')}</div><p class="${p.bad?'sk':'mt'}">${p.bad||(p.m=='new'?'4 numbers':'')||'&nbsp;'}</p></div><div class="kp">${[1,2,3,4,5,6,7,8,9].map(k=>`<button data-do="pk" data-v="${k}">${k}</button>`).join('')}${p.m=='in'?'<button class="w" data-do="fgt">Forgot</button>':'<span></span>'}<button data-do="pk" data-v="0">0</button><button data-do="pk" data-v="del" aria-label="Delete">${DL}</button></div>`};
const ask4=(n,m,ok,back)=>{S.pn={n,m,s:'',bad:'',ok,back};S.sh='';S.un=null;S.tag=null;S.pg='pin'};
Object.assign(view,{
 wel:()=>`<div class="wel" style="background-image:var(--hero)"><h3>StockMan</h3><p>Your herd, on your phone.</p><button class="p" data-do="mk">Set up your farm</button></div>`,
 mk:()=>`<div class="scr"><div class="hero" style="height:220px;background-image:var(--hero)"><div><h4 data-nm>${esc(S.fn||'Your farm')}</h4></div></div><div class="fd"><label>Name of the farm<input data-fs="fn" maxlength="30" autocomplete="off" value="${esc(S.fn||'')}"></label><label>Your name<input data-fs="mn" maxlength="20" autocomplete="off" value="${esc(S.mn||'')}"></label></div></div>`+mkB(),
 pin:()=>`<div class="hd bk">${S.pn.back?`<button class="ib" data-do="pback" aria-label="Back">${BK}</button>`:''}</div><div class="pnb">${pinB()}</div>`,
 lock:()=>`<div class="wel lk" style="background-image:var(--hero)"><h3>${esc(FARM.n)}</h3><p>Who is working?</p>${FARM.ppl.map((x,i)=>`<button class="p ppb" data-do="lkp" data-i="${i}">${av(x.n)}<span>${esc(x.n)}</span></button>`).join('')}${S.lb2?'<button class="s" data-do="lkx">Back</button>':''}</div>`,
 ppl:()=>hd1('People','home')+`<div class="scr" ${TOP}>${FARM.ppl.map((x,i)=>`<button class="gl pr" data-do="per" data-i="${i}">${av(x.n)}<span><b>${esc(x.n)}</b>${x.n==who1()?'<small>Working now</small>':''}</span>${RT}</button>`).join('')}<button class="adr" data-do="padd">${ic('<path d="M12 6v12M6 12h12"/>',20)}Add someone</button></div>`
});
const mkB=()=>{const a=(S.fn||'').trim(),b=(S.mn||'').trim();return`<div class="ft f1"><button class="p" data-do="mkok" ${a&&b?'':'disabled'}>${!a?'Name the farm':!b?'Enter your name':'Next, your PIN'}</button></div>`};
const paB=()=>{const n=(S.an||'').trim(),d=FARM.ppl.some(x=>low(x.n)==low(n));return`<button class="p" style="width:100%;margin-top:12px" data-do="paok" ${n&&!d?'':'disabled'}>${!n?'Enter the name':d?`${esc(n)} is already here`:`Next, a PIN for ${esc(n)}`}</button>`};
Object.assign(SHEET,{
 padd:()=>H4('Add someone')+`<input class="tin" data-fs="an" aria-label="Name" placeholder="Name" maxlength="20" autocomplete="off" value="${esc(S.an||'')}"><div data-pab>${paB()}</div>`+CL('Cancel'),
 per:()=>{const x=FARM.ppl[S.pi];return H4(esc(x.n))+B1('pnew','New PIN')+(FARM.ppl.length>1&&x.n!=who1()?B1('prem',`Remove ${esc(x.n)}`,'s o')+`<p class="mt" style="margin-top:8px">What ${esc(x.n)} recorded stays.</p>`:'')+CL('Close')},
 fgt:()=>H4('Forgot your PIN?')+`<p style="margin-bottom:6px">${FARM.ppl.length>1?`${esc(list(FARM.ppl.filter(x=>x.n!=S.pn.n).map(x=>x.n)))} can give you a new one, under People.`:'Nobody else is on this farm yet. Ask for help from StockMan.'}</p>`+CL('Close')});
const goP=(p,b)=>{S.sh='';S.un=null;S.back=!!b;S.pg=p};
Object.assign(act,{
 mk(){goP('mk')},mkok(){FARM.n=S.fn.trim();const n=S.mn.trim();ask4(n,'new',pin=>{FARM.ppl=[{n,pin}];P.A.n=n;goP('home')},'mk')},
 pback(){const b=S.pn.back;S.pn=null;goP(b,1)},pk(d){const p=S.pn;p.bad='';p.s=d.v=='del'?p.s.slice(0,-1):(p.s+d.v).slice(0,4);if(p.s.length==4){if(p.m=='new'){p.one=p.s;p.s='';p.m='again'}else if(p.m=='again'){if(p.s!=p.one){p.s='';p.m='new';p.bad='Not the same. Choose again.'}else{const s=p.s;S.pn=null;p.ok(s);return}}else if(p.s==FARM.ppl.find(x=>x.n==p.n).pin){S.pn=null;p.ok();return}else{p.s='';p.bad='Not right. Try again.'}}cur.querySelector('.pnb').innerHTML=pinB();lock=0;return 1},
 fgt(){S.sh='fgt'},ppl(){goP('ppl')},per(d){S.pi=+d.i;S.sh='per'},padd(){S.an='';S.sh='padd'},paok(){const n=S.an.trim();ask4(n,'new',pin=>{FARM.ppl.push({n,pin});goP('ppl',1);say(`${n} is added`,1800)},'ppl')},
 pnew(){const x=FARM.ppl[S.pi];ask4(x.n,'new',pin=>{x.pin=pin;goP('ppl',1);say('PIN changed',1600)},'ppl')},prem(){const x=FARM.ppl.splice(S.pi,1)[0];S.sh='';say(`${x.n} is removed`,1800)},
 lockq(){S.lb2=S.pg=='book'?'book':'home';goP('lock')},lkx(){const b=S.lb2;S.lb2='';goP(b,1)},lkp(d){const x=FARM.ppl[d.i];ask4(x.n,'in',()=>{const b=S.lb2||'home';S.lb2='';P.A.n=x.n;goP(b);say(`${x.n} is working now`,1800)},'lock')}
});
el.addEventListener('input',e=>{const k=e.target.dataset.fs;if(!k)return;S[k]=e.target.value;if(S.sh=='padd'){cur.querySelector('[data-pab]').innerHTML=paB();return}const f=cur.querySelector('.ft');if(S.pg=='mk'){f.outerHTML=mkB();cur.querySelector('[data-nm]').textContent=S.fn?.trim()||'Your farm'}});
/* the open session: someone else can carry on, and the card says who recorded what */
const menu1=menu0;SHEET.menu=()=>FARM.two?menu1().replace('<div class="mn">','<div class="mn"><button data-do="handq">Hand over</button>'):menu1();
const byW=(r,f)=>{const w=r.who?.[f];return w&&w.n!=P[me].n?`<span class="nt">${esc(w.n)}, ${w.at}</span>`:''};
