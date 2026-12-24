/* one account for each person, on their own phone. The herd stays on that phone. No roles, everyone may do everything. */
/* what a person does and the email belong to the phone, the rest to the farm */
const FARM=Object.defineProperties({},{role:{get:()=>P[me].role||'',set:v=>{P[me].role=v}},mail:{get:()=>P[me].mail||'',set:v=>{P[me].mail=v}}}),farm0=()=>Object.assign(FARM,{n:'Sample Farm',mail:'anna@example.com',two:false,role:'',num:false,lite:false,sample:false,did:{},own:null,own1:0,sam:null,hide3:0,pic:'',cols:['b','y','g','w'],shr:false,inv:null,jam:''}),CP0=[...CP];farm0();
const ini=n=>esc((n||'?').trim()[0]?.toUpperCase()||'?'),who1=()=>P[me].n,av=(n,c='')=>FARM.pic&&n==P.A.n?`<i class="av ${c}" style="background:${FARM.pic} 50%/cover"></i>`:`<i class="av ${c}">${ini(n)}</i>`;
const top2=x=>`<div class="hd"><h3>${x}</h3><button class="ib" data-do="hfind" aria-label="Find a tag number">${SE}</button>${FARM.two&&!FARM.shr?'':`<button class="ib" data-do="prof" aria-label="Your profile, ${esc(who1())}">${av(who1())}</button>`}</div>`;
const hd1=(x,b,r='')=>`<div class="hd bk"><button class="ib" data-do="${b}" aria-label="Back">${BK}</button><h3>${x}</h3>${r}</div>`,TOP='style="border-top:3px double var(--c-main)"';
const goP=(p,b)=>{S.sh='';S.un=null;S.back=!!b;S.pg=p};
/* what is still missing is the text of the button */
const mailOk=x=>/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test((x||'').trim()),A1=()=>S.ac??={nm:'',fn:'',ml:'',pw:'',see:false,bad:''};
const acMiss=()=>{const a=A1(),nw=S.pg=='reg';return nw&&!a.nm.trim()?'Enter your name':nw&&!FARM.shr&&!a.fn.trim()?'Name your farm':!a.ml.trim()?'Enter your email':!mailOk(a.ml)?'Check the email':!a.pw?'Enter a password':nw&&a.pw.length<8?`${8-a.pw.length} more character${a.pw.length<7?'s':''}`:''};
const acB=()=>{const m=acMiss();return`<button class="p" data-do="${S.pg=='reg'?'regok':'sinok'}" ${m?'disabled':''}>${m||(S.pg=='reg'?'Create account':'Sign in')}</button>`};
const acF=(k,l,x='')=>`<label>${l}<input data-ac="${k}" ${x} value="${esc(A1()[k])}"></label>`;
const pwF=x=>`<label>Password<span class="pwf"><input data-ac="pw" type="${A1().see?'text':'password'}" autocomplete="${x}" maxlength="60" value="${esc(A1().pw)}"><button class="s" data-do="pwsee">${A1().see?'Hide':'Show'}</button></span></label>`;
const acP=(t,b,f,l)=>hd1(t,b)+`<div class="scr" data-keep="ac" ${TOP}><div class="fd">${f}${A1().bad?`<p class="sk" role="alert" style="font-weight:600">${A1().bad}</p>`:''}</div>${l}</div><div class="ft f1">${acB()}</div>`;
Object.assign(view,{
 wel:()=>`<div class="wel" style="background-image:var(--hero)"><h3>StockMan</h3><p>Your herd, on your phone.</p><button class="p" data-do="reg">Create an account</button><button class="s" data-do="sin">Sign in</button></div>`,
 reg:()=>acP('Create an account','wel1',acF('nm','Your name','maxlength="30" autocomplete="name"')+(FARM.shr?'':acF('fn','Name of your farm','maxlength="30" autocomplete="off"'))+acF('ml','Email','type="email" inputmode="email" autocomplete="email" maxlength="60" autocapitalize="none"')+pwF('new-password'),'<button class="s" style="margin:6px 4px" data-do="sin">I already have an account</button>'),
 sin:()=>acP('Sign in','wel1',acF('ml','Email','type="email" inputmode="email" autocomplete="email" maxlength="60" autocapitalize="none"')+pwF('current-password'),'<button class="s" style="margin:6px 4px" data-do="reg">Create an account</button>'),
 first:()=>`<div class="hd"><h3>Welcome, ${esc(who1())}</h3></div><div class="scr" ${TOP}><p class="fh" style="font-size:19px">How do you want to start?</p><div class="fst"><button data-do="fsam"><span class="im" style="background-image:var(--hero)"></span><b>Try a sample farm</b><small>73 made-up cattle to play with. Nothing you do there counts.</small></button><button data-do="fown"><b>Start with my own cattle</b><small>Type the tags. They stay on this phone only, for now.</small></button></div><p class="mt" style="padding:4px 18px 16px">You can change between the two in your profile.</p></div>`,
 prof:()=>{const row=(d,x,s='',r='')=>`<button class="gl" data-do="${d}"><span><b>${x}</b>${s?`<small>${s}</small>`:''}</span><span class="mt">${r}</span>${RT}</button>`;return hd1('Profile','home')+`<div class="scr" data-keep="pr" ${TOP}><div class="pfh"><label class="pfp">${av(who1(),'b')}<span class="cam">${ic('<path d="M4 8h4l1.500-2.500h5L16 8h4v11H4z"/><circle cx="12" cy="13" r="3.200"/>',16)}</span><input type="file" accept="image/*" data-me aria-label="Change your photo"></label><button data-do="pfe" class="pfn"><span><b>${esc(who1())}</b><small>${esc(FARM.mail)}</small></span><u>Change</u></button></div>
 ${gp('Farm')}${row('pff','Name of the farm','',esc(FARM.n))}${row('pfb','Breeds',FARM.breeds.length?esc(FARM.breeds.join(', ')):'None yet')}${row('meds','Medicine',FARM.med.length?`${FARM.med.length} products you used before`:'None yet')}${FARM.lite?row(FARM.sample?'fown':'fsam',FARM.sample?'Go to my own farm':'Go to the sample farm',FARM.sample?'The sample farm stays here':'Your own farm stays here'):''}
 ${gp('StockMan')}${row('fb','Send feedback','Tell us what is wrong or missing')}${row('pfw','Where are my records?','Only on this phone')}<button class="gl" data-do="pfo" style="grid-template-columns:1fr"><span class="sk" style="font-weight:600;font-size:18px">Sign out</span></button><div style="height:20px"></div></div>`}
});
const TXA=(k,l,p,m=300)=>`<textarea data-tx="${k}" aria-label="${l}" placeholder="${p}" maxlength="${m}" rows="4">${esc(S[k]||'')}</textarea>`;
Object.assign(SHEET,{
 pfe:()=>H4('Your name')+`<input class="tin" data-tx="tn" aria-label="Your name" maxlength="30" autocomplete="off" value="${esc(S.tn)}">`+B1('pfeok','Save')+(FARM.pic?B1('pfx','Take the photo away','s'):'')+CL('Cancel'),
 pff:()=>H4('Name of the farm')+`<input class="tin" data-tx="tn" aria-label="Name of the farm" maxlength="30" autocomplete="off" value="${esc(S.tn)}">`+B1('pffok','Save')+CL('Cancel'),
 pfb:()=>H4('Breeds on your farm')+`<p class="mt" style="margin-bottom:10px">These come first when you add cattle.</p><div class="ch c2">${brAll().map(b=>`<button data-do="pfbt" data-v="${esc(b)}" aria-pressed="${FARM.breeds.includes(b)}">${esc(b)}</button>`).join('')}</div><div class="adb" style="margin-top:12px"><input class="tin" data-tx="nb" aria-label="Another breed" placeholder="Another breed" maxlength="24" autocomplete="off" value="${esc(S.nb1||'')}"><button class="s o" data-do="pfba">Add</button></div>`+B1('shx','Done'),
 pfw:()=>H4('Where are my records?')+'<p>On this phone only. They work without signal.</p><p style="margin-top:8px">Another phone starts empty, and removing StockMan from this phone deletes them. Sharing between phones comes later.</p>'+CL('Close'),
 pfo:()=>H4('Sign out?')+'<p>Your records stay on this phone. You need signal to sign in again.</p>'+B1('pfok','Sign out')+CL('Cancel'),
 fb:()=>H4('Send feedback')+`<div class="ch c3" style="margin-bottom:10px">${['Something is wrong','I miss something','I like this'].map(x=>`<button data-do="fbk" data-v="${x}" aria-pressed="${S.fbk==x}">${x}</button>`).join('')}</div>${TXA('fbt','Your feedback','Say it in your own words')}`+B1('fbok','Send')+CL('Cancel')
});
/* three small jobs for the first visit. Each gets its tick when it is done. */
const JOB3=[['a','Find 0017','There is also a 17','j3a'],['b','Weigh and vaccinate Group 2','Type any weights','j3b'],['c','Correct one weight and finish','In the same session','j3c']];
const jobs3=()=>FARM.sample?'<p class="smp">Sample farm, nothing here is real</p>':'';
/* they stand first under Needs attention on the Work page, and go when they are done */
const try3=()=>{if(!FARM.sample||FARM.hide3)return[];const l=JOB3.filter(j=>!FARM.did[j[0]]),r=(d,b,s)=>({k:'set',h:`<button class="at" data-do="${d}"><span class="gi">${TI.new}</span><span><b>${b}</b><small>${s}</small></span>${RT}</button>`});return l.length?l.map(([,b,s,a])=>r(a,b,s)):[r('fb3','Tell us what you think','You tried all three')]};
const did3=()=>{if(!FARM.sample||!S)return;const d=FARM.did;if(S.pg=='herd'&&S.tag=='0017')d.a=1;if(Object.values(S.r||{}).some(r=>typeof r.w=='number'&&r.d=='given'))d.b=1;if(S.pg=='end'&&Object.values(S.r||{}).some(r=>(r.h||[]).some(x=>x.f=='w')))d.c=1};
/* the sample farm and the farmer's own farm are kept apart */
const farmKeep=()=>({H:clone(H),GR:{...GR},GS:{...GS},GN:{...GN},CP:[...CP],log:S.log,n:FARM.n,breeds:[...FARM.breeds],med:clone(FARM.med)}),farmPut=x=>{for(const[o,n]of[[H,x.H],[GR,x.GR],[GS,x.GS],[GN,x.GN]]){for(const k in o)delete o[k];Object.assign(o,clone(n))}CP.length=0;CP.push(...x.CP);campAdd('');initS();S.log=x.log;FARM.n=x.n;FARM.breeds=[...x.breeds];FARM.med=clone(x.med)};
const tidy=()=>{for(const t in H)for(const k of['due','why','hold','miss','fl','ph'])delete H[t][k]};
const sam0=()=>{const n=FARM.n;seed();initS();CP.length=0;CP.push(...CP0);campAdd('');tidy();for(const t in H)if(!GR[H[t].g])delete H[t];for(const t in H)H[t].ev=H[t].ev.filter(e=>!/^(Treated|Missing)/.test(e.x));S.log=S.log.filter(l=>/moved/.test(l.x));FARM.breeds=['Bonsmara','Angus','Nguni'];FARM.med=clone(MED0).filter(m=>m.u=='d');FARM.n='Sample Farm';return n};
const newF=()=>{for(const o of[H,GR,GS,GN])for(const k in o)delete o[k];CP.length=0;campAdd('');initS();S.log=[];FARM.breeds=[];FARM.med=[];FS.hide=false};
/* changing farm starts the phone's own records afresh */
const relink=()=>{const x=shared();V.x=clone(x);V.ses={};for(const k of'AB')Object.assign(P[k],{base:clone(x),out:[],oth:null,hand:null,news:null});P.B.ctx.x=clone(x);mark0()},busy1=()=>S.live&&(say('Finish or discard the open session first',2600),1);
Object.assign(act,{
 wel1(){A1().bad='';goP('wel',1)},reg(){A1().bad='';goP('reg',S.pg=='sin')},sin(){A1().bad='';goP('sin')},pwsee(){A1().see=!A1().see},
 regok(){const a=A1();P.A.n=a.nm.trim();FARM.mail=a.ml.trim();FARM.n=a.fn.trim();S.ac=null;goP('first')},
 sinok(){const a=A1();if(a.pw.length<8){a.bad='The email or the password is not right';a.pw='';return}FARM.mail=a.ml.trim();S.ac=null;goP('first')},
 fsam(){if(busy1())return;if(!FARM.sample){const own=FARM.own1?farmKeep():{H:{},GR:{},GS:{},GN:{},CP:[],log:[],n:FARM.n,breeds:[],med:[]};const s=FARM.sam;if(s)farmPut(s);else sam0();FARM.own=own;relink()}FARM.sample=true;goP('home')},
 fown(){if(busy1())return;if(FARM.sample){FARM.sam=farmKeep();farmPut(FARM.own);FARM.sample=false}else if(!FARM.own1)newF();FARM.own1=1;relink();goP('home')},
 prof(){goP('prof')},pfx(){FARM.pic='';S.sh=''},pfe(){S.tn=who1();S.sh='pfe'},pfeok(){const n=S.tn.trim();if(n)P[me].n=n;S.sh=''},pff(){S.tn=FARM.n;S.sh='pff'},pffok(){const n=S.tn.trim();if(n)FARM.n=n;S.sh=''},
 pfb(){S.nb1='';S.sh='pfb'},pfbt(d){FARM.breeds=FARM.breeds.includes(d.v)?FARM.breeds.filter(x=>x!=d.v):[...FARM.breeds,d.v];return soft()},pfba(){const b=up1(S.nb1);if(b&&!FARM.breeds.includes(b))FARM.breeds.push(b);S.nb1='';return soft()},
 pfw(){S.sh='pfw'},pfo(){S.sh='pfo'},pfok(){goP('wel',1)},
 fb(){S.fbk='';S.fbt='';S.sh='fb'},fbk(d){S.fbk=S.fbk==d.v?'':d.v;return soft()},fbok(){S.sh='';say('The phone asks how to send it, such as WhatsApp or email',2800)},hide3(){FARM.hide3=1},fb3(){FARM.hide3=1;act.fb()},
 j3a(){act.hfind()},j3b(){if(S.live)return void act.open();act.new({g:'Group 2'});S.set.jobs=['w','d']},j3c(){act.j3b()}
});
const up1=x=>{x=(x||'').replace(/[<>&"']/g,'').trim();return x&&x[0].toUpperCase()+x.slice(1)};
el.addEventListener('input',e=>{const D=e.target.dataset;if(D.ac){A1()[D.ac]=e.target.value;A1().bad='';cur.querySelector('.ft').innerHTML=acB()}else if(D.tx)S[D.tx=='nb'?'nb1':D.tx]=e.target.value});
/* the card says who recorded what, when it was someone else */
const menu1=menu0;SHEET.menu=()=>FARM.two?menu1().replace('<div class="mn">','<div class="mn"><button data-do="handq">Hand over</button>'):menu1();
const byW=(r,f)=>{const w=r.who?.[f];return w&&w.n!=P[me].n?`<span class="nt">${esc(w.n)}, ${w.at}</span>`:''};
el.addEventListener('change',e=>{if(!('me'in e.target.dataset)||!e.target.files[0])return;const i=new Image();i.onload=()=>{const c=document.createElement('canvas'),m=Math.min(i.width,i.height);c.width=c.height=180;c.getContext('2d').drawImage(i,(i.width-m)/2,(i.height-m)/2,m,m,0,0,180,180);FARM.pic=`url(${c.toDataURL('image/jpeg',.85)})`;URL.revokeObjectURL(i.src);paint()};i.src=URL.createObjectURL(e.target.files[0])});
