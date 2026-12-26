const IC={back:'M20 12H5m6-7-7 7 7 7',next:'m9 5 7 7-7 7',find:'M11 4a7 7 0 1 0 0 14 7 7 0 0 0 0-14zM16 16l5 5',talk:'M4 5h16v11H10l-5 4v-4H4z',lang:'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM3 12h18M12 3c-5 5-5 13 0 18M12 3c5 5 5 13 0 18',book:'M5 4h12a2 2 0 0 1 2 2v14H7a2 2 0 0 1-2-2zM5 18a2 2 0 0 1 2-2h12M9 8h6M9 11.500h6',gate:'M4 5v15M20 5v15M4 8h16M4 12.500h16M4 17h16M4 17 20 8',
gear:'M12 9a3 3 0 1 0 0 6 3 3 0 0 0 0-6zM19.400 15a1.650 1.650 0 0 0 .33 1.820l.06.06a2 2 0 0 1-2.830 2.830l-.06-.06a1.650 1.650 0 0 0-2.820 1.180V21a2 2 0 0 1-4 0v-.09A1.650 1.650 0 0 0 7.180 19.730l-.06.06a2 2 0 0 1-2.830-2.830l.06-.06A1.650 1.650 0 0 0 3.090 14H3a2 2 0 0 1 0-4h.09A1.650 1.650 0 0 0 4.270 7.180l-.06-.06a2 2 0 0 1 2.830-2.830l.06.06A1.650 1.650 0 0 0 10 3.090V3a2 2 0 0 1 4 0v.09a1.650 1.650 0 0 0 2.820 1.180l.06-.06a2 2 0 0 1 2.830 2.830l-.06.06A1.650 1.650 0 0 0 20.910 10H21a2 2 0 0 1 0 4h-.09a1.650 1.650 0 0 0-1.510 1z'};
const ic=(n,s=24)=>`<svg width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${IC[n]}"/></svg>`;
const B=(d,cls,body,more='')=>`<button class="${cls}" data-do="${d}" ${more}>${body}</button>`;
const esc=s=>String(s).replace(/[<&">]/g,c=>({'<':'&lt;','&':'&amp;','"':'&quot;','>':'&gt;'})[c]);
const NAMES=['New look','As you saw it'],VERSION='1.0.0';
const fresh=()=>({name:{farmer:'Anna',worker:'Carl'},farm:'Sample Farm',face:0,land:0,out:0,did:{}});
const S={v:0,lang:'en',role:'farmer',farm:[fresh(),fresh()]};
let U={at:'home'};
const F=()=>S.farm[S.v],farmer=()=>S.role=='farmer',myName=()=>F().name[S.role],mail=()=>farmer()?'anna@example.com':'carl@example.com';
const put=(s,w={})=>s.replace(/\{(\w+)\}/g,(_,k)=>esc(w[k]));
const missing=new Set();
const t=(s,w)=>{if(!(s in AF))missing.add(s);return put(S.lang=='af'?AF[s]??s:s,w)};

// ---------- small parts, as they look in the app ----------
const head=(title,signs='',back=1)=>`<div class="hd">${back?B('back','back',ic('back'),`aria-label="${t('Back')}"`):''}<span>${title}</span>${signs}</div>`;
const me=s=>F().face?`<i class="me own" style="--s:${s}px"></i>`:`<i class="me" style="--s:${s}px">${esc(myName()[0]||'?').toUpperCase()}</i>`;
const row=(title,below,val,d)=>`<${d?`button data-do="open" data-k="${d}"`:'div'} class="rw"><span><b>${title}</b>${below?`<small>${below}</small>`:''}</span>${val?`<em>${val}</em>`:''}${d?ic('next',20):'<u></u>'}</${d?'button':'div'}>`;
const part=s=>`<div class="ph">${s}</div><div class="dl"></div>`;

// ---------- the first page, with the gear ----------
const home=()=>`<div class="page">${head('StockMan',`<span class="sg" style="flex:none">${ic('find',25)}</span>${B('gear','sg',ic('gear',25),`aria-label="${t('Settings')}"`)}`,0)}<div class="in" id="in"><div class="land" style="${F().land?'background-size:auto,190%;background-position:0 0,20% 80%':''}"><b>${esc(F().farm)}</b><span>${t('100 cattle, 4 groups')}</span></div><div class="strip">${t('Sample farm, nothing here is real')}</div>
<div class="kinds">${[['41','Cows'],['17','Heifers'],['2','Bulls'],['12','Steers'],['28','Calves']].map(([n,k])=>`<div><b>${n}</b><span>${t(k)}</span></div>`).join('')}</div>${part(t('Groups and camps'))}<div class="gr"><div><b>${t('Group 1')}</b><span>${t('42 cattle')}</span><span>${t('In Ridge')}</span></div><div><b>${t('Group 2')}</b><span>${t('31 cattle')}</span><span>${t('In River')}</span></div></div></div><div class="nav"><span>${t('Farm')}</span><span>${t('Work')}</span><span>${t('Herd')}</span></div></div>`;

// ---------- what opens. The same in every design, only the place differs ----------
const nameForm=(k,label,now,say)=>{const to=(U.typed??now).trim(),ok=to&&to!=now;return `<label class="fl">${label}<input id="nm" maxlength="40" autocomplete="off" value="${esc(U.typed??now)}"></label>${B('save','p mt',ok?t(say,{to}):t('Type another name'),`data-k="${k}" ${ok?'':'disabled'}`)}`};
const pf=(k,label)=>`<button class="pf" data-do="fill" data-k="${k}"><small>${label}</small><b>${U[k]?'•••••••••':`<i>${t('Tap to fill in')}</i>`}</b></button>`;
const pwForm=()=>`${pf('old',t('Old password'))}${pf('neu',t('New password, at least 8 characters'))}${B('save','p',t(!U.old?'Enter the old password':!U.neu?'Enter a new password':'Change the password'),`data-k="pw" ${U.old&&U.neu?'':'disabled'}`)}<p class="sm">${t('Needs signal. You stay signed in on this phone.')}</p>`;
const ME=()=>[['face','Photo',F().face?t('On this farm'):t('Not yet'),F().face?'Change':'Add'],['name','Name',esc(myName()),'Change'],['','Email',mail()],['','Sign in with',t('Email and password')],['pw','Password','•••••••••','Change']];
const details=()=>`${ME().map(([k,label,val,w])=>{const op=U.ed==k&&k;return `<div class="ln2 ${op?'op':''}"><span>${t(label)}</span><b>${val}</b>${w?B('ed','u',t(op?'Close':w),`data-k="${k}" aria-label="${t(op?'Close':w)} ${t(label).toLowerCase()}"`):''}</div>${op?`<div class="ed" style="background:var(--pick)">${k=='name'?nameForm('name',t('Your name'),myName(),'Call me {to}'):pwForm()}</div>`:''}`}).join('')}<div class="wds">${B('open','u',t('Sign out'),'data-k="out"')}</div>`;
const pic=(k,own)=>own?`${B('photo','p',t('Change photo'),`data-k="${k}"`)}${B('unphoto','t',t('Remove photo'),`data-k="${k}" style="color:var(--warn)"`)}`:B('photo','p',t('Add photo'),`data-k="${k}"`);
const list=(rows,more)=>`<div class="lst">${rows.map(([b,s])=>row(b,s)).join('')}</div>${more?`<div class="mt">${B('today','p',more)}</div>`:''}`;
const people=()=>[[esc(F().name.farmer),'Farmer','farmer'],['Ben','Foreman'],[esc(F().name.worker),'Worker','worker']].sort((a,b)=>(b[2]==S.role)-(a[2]==S.role)).map(([n,p,r])=>[r==S.role?t('{name}, you',{name:F().name[S.role]}):n,t(p)]);
const KINDS={
 me:['Your details',details],lang:['Language (Taal)',()=>`${[['en','English'],['af','Afrikaans']].map(([k,n])=>B('lang','ch',n,`data-k="${k}" aria-pressed="${S.lang==k}"`)).join('')}<p class="sm">${t('Only this phone changes. The others on the farm keep their own.')}</p>`],
 farm:['Name of the farm',()=>nameForm('farm',t('Name of the farm'),F().farm,'Call it {to}')],fpic:['Photo of the farm',()=>`<div class="pic ${F().land?'own':''}"></div>${pic('land',F().land)}`],
 face:['Photo of you',()=>`<div style="display:grid;place-items:center;margin-bottom:14px">${me(120)}</div>${pic('face',F().face)}`],
 people:['People on the farm',()=>list(people(),farmer()&&t('Invite someone'))],med:['Medicine we use',()=>list([['Sample Vaccine',t('Vaccinate')],['Sample Dewormer',t('Deworm')],['Sample LA',t('Treat')],['Sample Dip',t('Dip')]],t('Add a product'))],
 where:['Where are my records?',()=>`<p>${t('On this phone first, so everything works without signal.')}</p><p>${t('With signal they go online by themselves, and the others on the farm see them.')}</p>`],
 talk:['Talk to us',()=>['Something is wrong','I miss something','I like this','We say it differently'].map(s=>B('today','ch',t(s))).join('')],
 about:['About StockMan',()=>`<p>${t('Version {v}',{v:VERSION})}</p><p>${t('StockMan’s own farm photo')}: U.S. Department of Agriculture, CC BY 2.0</p>`],
 out:['Sign out?',()=>`<p>${t('Your records stay on this phone. You need signal to sign in again.')}</p>${B('outnow','p mt',t('Sign out'))}`],
 // the whole part at once, so that most things are one tap away
 recs:['My records',()=>`<p>${t('On this phone first, so everything works without signal.')}</p><p>${t('With signal they go online by themselves, and the others on the farm see them.')}</p>${farmer()?`<div class="mt">${B('today','p',t('Get my records in Excel'))}</div>`:''}`],
 oth:['Another farm',()=>[['own','Go to my own farm','The sample farm stays here'],['join','Join a farm','With the code someone gave you']].map(([k,a,b])=>B('open','ch two',`${t(a)}<small>${t(b)}</small>`,`data-k="${k}"`)).join('')],
 // parts that are a page of their own
 P_farm:['The farm',()=>farmRows()],P_rec:['My records',()=>recRows()],P_other:['Another farm',()=>otherRows()]};
const FULL=['me','P_farm','P_rec','P_other','people','med'];
const sheet=k=>`<div class="veil" data-do="shut"></div><div class="sheet" id="sheet" role="dialog" aria-label="${t(KINDS[k][0])}"><h2>${t(KINDS[k][0])}</h2>${k=='me'?`<div class="lst">${details()}</div>`:KINDS[k][1]()}${B('shut','t',t(['out','farm','fpic','face'].includes(k)?'Cancel':'Close'))}</div>`;

// ---------- the lines of each part ----------
const farmRows=()=>`${farmer()?row(t('Name of the farm'),'',esc(F().farm),'farm')+row(t('Photo of the farm'),F().land?t('Your own photo'):t('Add your own'),'','fpic'):''}${row(t('People on the farm'),t(farmer()?'You are the farmer':'You are a worker'),'3','people')}${row(t('Medicine we use'),t('4 products you used before'),'','med')}`;
const recRows=()=>row(t('Where are my records?'),t('On this phone and online'),'','where')+(farmer()?row(t('Get my records in Excel'),t('Everything in one file'),'','excel'):'');
const otherRows=()=>row(t('Go to my own farm'),t('The sample farm stays here'),'','own')+row(t('Join a farm'),t('With the code someone gave you'),'','join');

// ---------- the three designs ----------
const tile=(k,icon,title,below)=>B('open','tile',`${ic(icon,28)}<span><b>${title}</b><small>${below}</small></span>`,`data-k="${k}"`);
const finer=()=>U.page?blocks():`<div class="page">${head(t('Settings'))}<div class="dl"></div><div class="in" id="in"><button class="mine" data-do="fold" aria-expanded="${!!U.fold}">${me(60)}<span><b>${esc(myName())}</b><small>${t('Your details')}</small></span><i class="chev ${U.fold?'up':''}">${ic('next',22)}</i></button>${U.fold?`<div class="fold">${details()}</div>`:''}
<div class="tiles">${B('open',`land2 ${F().land?'own':''}`,`<span><b>${esc(F().farm)}</b><small>${t(farmer()?'Photo, people and medicine':'People and medicine')}</small></span>${ic('next',22)}`,'data-k="P_farm"')}${tile('lang','lang',t('Language'),S.lang=='af'?'Afrikaans':'English')}${tile('recs','book',t('My records'),t('On this phone and online'))}${tile('oth','gate',t('Another farm'),t('Your own, or join one'))}${tile('talk','talk',t('Talk to us'),t('Something wrong or missing?'))}</div>${B('open','u abt','StockMan '+VERSION,`data-k="about" aria-label="${t('About StockMan')}"`)}</div></div>`;
const block=(k,icon,title,below)=>B('open','bk',`${ic(icon,28)}<b>${title}</b><small>${below}</small>`,`data-k="${k}"`);
const blocks=()=>U.page?`<div class="page">${head(U.page=='P_farm'?esc(F().farm):t(KINDS[U.page][0]))}<div class="dl"></div><div class="in" id="in">${U.page=='me'?`<div class="who">${me(60)}<span><b>${esc(myName())}</b><small>${t(farmer()?'You are the farmer':'You are a worker')}</small></span></div>`:''}${KINDS[U.page][1]().replace('<div class="mt">','<div class="pad">')}</div></div>`
:`<div class="page">${head(t('Settings'))}<div class="dl"></div><div class="in" id="in"><div class="bl">${B('open','bk w',`${me(56)}<span><b>${esc(myName())}</b><small>${t('Your details')}</small></span>${ic('next',20)}`,'data-k="me"')}${B('open','bk w',`<i class="tp ${F().land?'own':''}"></i><span><b>${esc(F().farm)}</b><small>${t(farmer()?'Photo, people and medicine':'People and medicine')}</small></span>${ic('next',20)}`,'data-k="P_farm"')}${block('lang','lang',t('Language'),S.lang=='af'?'Afrikaans':'English')}${block('P_rec','book',t('My records'),t('On this phone and online'))}${block('P_other','gate',t('Another farm'),t('Your own, or join one'))}${block('talk','talk',t('Talk to us'),t('Something wrong or missing?'))}</div>${B('open','u abt',t('About StockMan'),'data-k="about"')}</div></div>`;
const signedOut=()=>`<div class="page"><div class="end"><h2>${t('You are signed out')}</h2>${B('in','p mt',t('Sign in again'))}</div></div>`;

// ---------- drawing ----------
const ph=document.getElementById('ph'),$=i=>document.getElementById(i);
const view=()=>(F().out?signedOut():U.at=='home'?home():[finer,blocks][S.v]())+(U.sheet?sheet(U.sheet):'')+(U.toast?`<div class="toast" role="status"><span>${U.toast}</span></div>`:'');
function draw(keep=1){const at=$('in')?.scrollTop||0,a2=$('sheet')?.scrollTop||0,cur=document.activeElement?.id=='nm'?document.activeElement.selectionStart:null,k=document.activeElement?.dataset?.do&&ph.contains(document.activeElement)?[document.activeElement.dataset.do,document.activeElement.dataset.k]:null,seen=ph.dataset.sheet==(U.sheet||'');
 ph.innerHTML=view();ph.lang=S.lang;ph.dataset.sheet=U.sheet||'';if(seen)ph.querySelectorAll('.sheet,.veil').forEach(e=>e.style.animation='none');
 if($('in'))$('in').scrollTop=keep?at:0;if($('sheet')&&seen)$('sheet').scrollTop=a2;
 if(cur!=null&&$('nm')){$('nm').focus({preventScroll:true});$('nm').setSelectionRange(cur,cur)}else if(k)[...ph.querySelectorAll(`[data-do="${k[0]}"]`)].find(e=>e.dataset.k==k[1])?.focus({preventScroll:true});around()}
const ABOUT=['The blocks have no line around them now. Your details fold open in place, the farm has its own photo, and records and another farm open at once.','Large blocks, as you tried them in the last round.'];
const TODO=[['gear','Open Settings with the gear.'],['me','Open your details, and find where you would sign out.'],['where','Find out where your records are.'],['oth','See how you would join another farm.'],['lang','Change the language.'],['worker','See the page as a worker.']];
function around(){const d=F().did;$('vers').innerHTML=NAMES.map((n,i)=>`<button data-ver="${i}" aria-pressed="${S.v==i}">${n}</button>`).join('');
 $('ttl').textContent=NAMES[S.v];$('about').textContent=ABOUT[S.v];$('todo').innerHTML=TODO.map(([k,w])=>`<li class="${d[k]?'ok':''}">${w}</li>`).join('');
 const n=TODO.filter(([k])=>d[k]).length;$('goj').textContent=n?`${n} of ${TODO.length} done`:'What to try';
 $('aslang').innerHTML=[['en','English'],['af','Afrikaans']].map(([k,w])=>`<button data-l="${k}" aria-pressed="${S.lang==k}">${w}</button>`).join('');$('asrole').innerHTML=[['farmer','Anna, the farmer'],['worker','Carl, a worker']].map(([k,w])=>`<button data-r="${k}" aria-pressed="${S.role==k}">${w}</button>`).join('')}
let gone;const toast=s=>{U.toast=s;clearTimeout(gone);gone=setTimeout(()=>{U.toast=null;ph.querySelector('.toast')?.remove()},3600)};
const did=k=>{F().did[k]=1};
const settle=()=>{if(S.role=='worker'&&U.at=='set')did('worker')};
const DO={
 gear(){U={at:'set'};did('gear');settle();draw(0)},
 back(){if(U.page&&['people','med'].includes(U.page))U={at:'set',page:'P_farm'};else if(U.page)U={at:'set'};else U={at:'home'};draw(0)},
 fold(){U={at:'set',fold:!U.fold};if(U.fold)did('me');draw()},
 open({k}){if(['excel','own','join'].includes(k)){return DO.today()}if(k=='where'||k=='recs')did('where');if(k=='me')did(k);if(k=='oth'||k=='P_other')did('oth');if(FULL.includes(k)){U={at:'set',page:k};return draw(0)}U={at:'set',page:U.page,fold:U.fold,sheet:k,from:k=='out'&&U.sheet=='me'?'me':null};draw();if(k=='farm')$('nm')?.select()},
 shut(){U={at:'set',page:U.page,fold:U.fold,sheet:U.from};draw()},
 ed({k}){if(k=='face'){U={at:'set',page:U.page,fold:U.fold,sheet:'face',from:U.sheet};return draw()}U={...U,typed:null,old:0,neu:0,toast:null,ed:U.ed==k?null:k};draw();if(U.ed=='name')$('nm')?.select()},
 fill({k}){U[k]=1;draw()},
 save({k}){const to=U.typed?.trim();if(k=='pw')toast(t('Your password is changed'));else if(k=='name'){F().name[S.role]=to;toast(t('Your name is {to}',{to}))}else{toast(t('{was} is now {to}',{was:F().farm,to}));F().farm=to;did('farm');U.sheet=null}U.ed=U.typed=null;draw()},
 lang({k}){if(S.lang!=k)did('lang');S.lang=k;draw()},
 photo({k}){F()[k]=1;U.sheet=U.from;toast(t('The photo is saved'));draw()},unphoto({k}){F()[k]=0;U.sheet=U.from;toast(t('Photo removed'));draw()},
 today(){toast(t('This works as it does today'));draw()},
 outnow(){F().out=1;U={at:'home'};draw(0)},in(){F().out=0;U={at:'home'};draw(0)}};
ph.addEventListener('click',e=>{const b=e.target.closest('[data-do]');if(b&&!b.disabled){U.toast=null;DO[b.dataset.do]({...b.dataset})}});
ph.addEventListener('input',e=>{if(e.target.id=='nm'){U.typed=e.target.value;draw()}});
// The words in a sentence are spans, because a real button never runs on to the next line.
ph.addEventListener('keydown',e=>{if(e.key=='Escape'&&U.sheet)DO.shut();else if(['Enter',' '].includes(e.key)&&e.target.getAttribute('role')=='button'){e.preventDefault();e.target.click()}});

// ---------- around the phone ----------
const KEY='settings-round-33',YES=['Yes','Nearly','No'];
let P=(()=>{try{return JSON.parse(localStorage['stockman-'+KEY])||{}}catch{return {}}})(),doc=null,busy=0,again=0,wait;
const note=s=>{$('note').textContent=s};
const text=()=>`StockMan settings, the new look. Build it: ${P.ok==null?'no answer':YES[P.ok]}.${P.why?' '+P.why:''}`;
async function save(){try{localStorage['stockman-'+KEY]=JSON.stringify(P)}catch{}if(!doc)return note('Copy your answer to the chat when you are done.');if(busy){again=1;return}busy=1;note('Saving');
 try{await doc.set({page:'Settings, round 33',a:JSON.stringify(P),text:text(),at:new Date().toISOString()});note('Saved. Tell Claude in the chat that you are done.')}catch{note('Not saved with the page. Copy it to the chat instead.')}busy=0;if(again){again=0;save()}}
const answers=()=>{for(const q of document.querySelectorAll('.q[data-q]'))q.lastElementChild.innerHTML=YES.map((n,i)=>`<button data-a="${i}" aria-pressed="${P[q.dataset.q]===i}">${n}</button>`).join('');if(document.activeElement!=$('why'))$('why').value=P.why||''};
$('side').addEventListener('click',e=>{const b=e.target.closest('[data-a]');if(!b)return;const k=b.closest('.q').dataset.q,v=+b.dataset.a;P[k]=P[k]===v?null:v;answers();save()});
$('why').oninput=()=>{P.why=$('why').value;clearTimeout(wait);wait=setTimeout(save,700)};
$('vers').onclick=e=>{const b=e.target.closest('[data-ver]');if(b){const at=U.at;S.v=+b.dataset.ver;U={at};if(at=='set'){did('gear');settle()}draw(0)}};
$('aslang').onclick=e=>{const b=e.target.closest('[data-l]');if(b){S.lang=b.dataset.l;draw()}};
$('asrole').onclick=e=>{const b=e.target.closest('[data-r]');if(b){S.role=b.dataset.r;U={at:U.at};settle();draw()}};
$('goj').onclick=()=>$('side').scrollIntoView({behavior:'smooth'});
$('again').onclick=()=>{S.farm[S.v]=fresh();U={at:'home'};draw(0);scrollTo({top:0,behavior:'smooth'})};
$('copy').onclick=()=>navigator.clipboard.writeText(text()).then(()=>note('Copied. Paste it in the chat.'),()=>note(text()));
answers();draw(0);
if(window.claude?.use)claude.use('db').then(async db=>{if(!db)return;const d=db.doc('reviews/'+KEY),s=await d.get().catch(()=>null);if(!s)return;doc=d;
 if(s.exists&&!Object.keys(P).length){try{P=JSON.parse(s.data().a);answers()}catch{}}else if(Object.keys(P).length)save()}).catch(()=>{});
