{
const IC={back:'M20 12H5m6-7-7 7 7 7',next:'m9 5 7 7-7 7',x:'M6 6l12 12M18 6 6 18',down:'m6 9 6 6 6-6',name:'M4 20h4L19 9l-4-4L4 16zM13 7l4 4',key:'M14 10a4 4 0 1 0-1.2 2.8L20 20v-3h-3v-2h-2',out:'M14 4H5v16h9M10 12h11m-4-4 4 4-4 4',bin:'M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13',file:'M6 3h8l4 4v14H6zM14 3v4h4M9 12h6M9 16h6'};
const ic=(n,s=24)=>`<svg width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${IC[n]}"/></svg>`;
const B=(d,cls,body,more='')=>`<button class="${cls}" data-do="${d}" ${more}>${body}</button>`;
const esc=s=>s.replace(/[<&"]/g,c=>({'<':'&lt;','&':'&amp;','"':'&quot;'})[c]);
const NAMES=[['Own page','Folds open','One sheet'],['Look first','The file','One tap']];
const fresh=()=>({name:'Anna',pw:0,del:0,out:0,seen:0,saved:0,sent:0});
const S={p:0,v:[0,0],farm:[[fresh(),fresh(),fresh()],[fresh(),fresh(),fresh()]]};
let U={};
const V=()=>S.v[S.p],F=()=>S.farm[S.p][V()];
const head=(t,back=1)=>`<div class="hd">${back?B('back','back',ic('back'),'aria-label="Back"'):''}<span>${t}</span></div><div class="dl"></div>`;
const me=s=>`<i class="me" style="--s:${s}px">${esc(F().name[0]||'?').toUpperCase()}</i>`;
const row=(t,below,val,d)=>`<${d?`button data-do="${d}"`:'div'} class="rw"><span><b>${t}</b>${below?`<small>${below}</small>`:''}</span>${val?`<em>${val}</em>`:''}${d?ic('next',20):'<u></u>'}</${d?'button':'div'}>`;

// ---------- the profile as it is in the app ----------
const profile=(open='')=>`<div class="page">${head('Profile')}<div class="in" id="in">
<button class="who" data-do="acct" ${open?'aria-expanded="true"':''}>${me(60)}<span><b>${esc(F().name)}</b><small>anna@example.com</small></span><i class="wd">${open?'Close':S.p?'Change':'Your account'}</i></button>${open}
<div class="ph">Farm</div><div class="dl"></div>${row('People','','3','none')}${row('What I do','','Farmer')}${row('Name of the farm','','Sample Farm','none')}${row('Medicine','4 products you used before','','none')}${row('Go to my own farm','The sample farm stays here','','none')}${row('Join a farm','With the code someone gave you','','none')}
<div class="ph" id="sm">StockMan</div><div class="dl"></div>${row('Send feedback','Tell us what is wrong or missing','','none')}${row('Where are my records?','On this phone and online','','none')}${row('Take my records out','All of them in one Excel file','',S.p?'rec':'none')}${S.p?row('Sign out','','','none'):''}</div></div>`;

// ---------- your account ----------
const nameEd=()=>`<label class="fl">Your name<input id="nm" maxlength="40" autocomplete="off" value="${esc(U.typed??F().name)}"></label>${B('savename','p mt',(U.typed??F().name).trim()&&U.typed!=null&&U.typed.trim()!=F().name?`Call me ${esc(U.typed.trim())}`:'Type another name',(U.typed??'').trim()&&U.typed.trim()!=F().name?'':'disabled')}`;
const pf=(k,t)=>`<button class="pf" data-do="fill" data-k="${k}"><small>${t}</small><b>${U[k]?(U.show?(k=='old'?'kraal2024':'windpomp7'):'•••••••••'):'<i>Tap to fill in</i>'}</b></button>`;
const pwEd=()=>`${pf('old','The password you have now')}${pf('neu','New password, at least 8 letters or numbers')}<div class="rgt">${B('show','u',U.show?'Hide':'Show the passwords')}</div>${B('savepw','p',U.old&&U.neu?'Change the password':'Fill in both',U.old&&U.neu?'':'disabled')}<p class="sm">Needs signal. This phone stays signed in, and your farm stays open.</p>`;
const del=()=>`<div class="gs"><b>Goes for good</b><p>Your name, your email and your sign-in.</p><b>Stays</b><p>The work you recorded on Sample Farm, as “Someone who left”. Ben and Carl go on with it.</p></div>${B('keep','p mt','Keep my account')}${B('delnow','t w','Delete my account')}`;
const LN=[['name','Name',()=>esc(F().name),'Change'],['mail','Email',()=>'anna@example.com'],['with','Sign in with',()=>'Email and password'],['pw','Password',()=>'•••••••••','Change']];
const small=()=>`<div class="ln2"><span>Version</span><b>1.0.0</b></div><div class="ln2"><span>Farm photo</span><b>U.S. Department of Agriculture, CC BY 2.0</b></div>`;
const lines=inl=>LN.map(([k,t,v,w])=>`<div class="ln2 ${inl&&U.ed==k?'op':''}"><span>${t}</span><b>${v()}</b>${w?B('ed','u',inl&&U.ed==k?'Close':w,`data-k="${k}" aria-label="${w} ${t.toLowerCase()}"`):''}</div>${inl&&U.ed==k?`<div class="ed">${k=='name'?nameEd():pwEd()}</div>`:''}`).join('');
const TT={name:'Your name',pw:'Change your password',del:'Delete your account?',out:'Sign out?',priv:'Privacy policy'};
const inside=k=>({name:nameEd,pw:pwEd,del,out:()=>`<p>Your records stay on this phone. You need signal to sign in again.</p>${B('outnow','p mt','Sign out')}`,priv:()=>`<p>What StockMan keeps, where, and for how long, in plain words. The text itself comes before the app goes to the stores.</p>`})[k]();
const sheet=(k,back)=>`<div class="veil" data-do="shut"></div><div class="sheet"><h2>${TT[k]}</h2>${inside(k)}${k=='del'?'':B(back||'shut','t',back?'Back':'Cancel')}</div>`;
const a1=()=>U.page!='acct'?profile():`<div class="page">${head('Your account')}<div class="in" id="in"><div class="who no">${me(60)}<span><b>${esc(F().name)}</b><small>anna@example.com</small></span></div><div class="dl"></div>${lines()}${row('Privacy policy','What StockMan keeps, and for how long','','priv')}${row('Sign out','Your records stay on this phone','','out')}<div class="ph">StockMan</div><div class="dl"></div>${small()}<div class="apart">${B('del','u w','Delete my account')}</div></div></div>`;
const a2=()=>profile(U.page!='acct'?'':`<div class="fold">${lines(1)}${small()}<div class="wds">${B('priv','u','Privacy policy')}${B('out','u','Sign out')}${B('del','u w','Delete my account')}</div></div>`);
const tile=(d,i,t)=>B(d,'tl',`${ic(i)}<span>${t}</span>`);
const a3=()=>profile()+(U.page!='acct'?'':U.ed||U.sh?sheet(U.ed||U.sh,'tiles'):`<div class="veil" data-do="shut"></div><div class="sheet ct">${me(72)}<h2>${esc(F().name)}</h2><p class="sm">anna@example.com<br>Email and password</p><div class="tls">${tile('edname','name','Change my name')}${tile('edpw','key','Change my password')}${tile('out','out','Sign out')}${tile('del','bin','Delete my account')}</div><p class="sm">Version 1.0.0. Farm photo: U.S. Department of Agriculture, CC BY 2.0.</p>${B('priv','u','Privacy policy')}${B('shut','t','Close')}</div>`);
const signedOut=()=>`<div class="page"><div class="end"><h2>You are signed out</h2><p>Your records are still on this phone.</p>${B('in','p mt','Sign in again')}</div></div>`;

// ---------- taking your records out ----------
const SH=[['Cattle','103 cattle, 3 of them sold or died',['Tag','Colour','Kind','Breed','Born','Mother','Group','Now'],[['0017','Blue','Cow','Bonsmara','2021-09-03','0004','Group 2','In the herd'],['17','Yellow','Heifer','Angus','2025-02-11','','Group 2','In the herd'],['031','Yellow','Heifer','Bonsmara','2026-05-18','0014','Group 4','In the herd'],['204','Green','Bull','Bonsmara × Angus','2020-08-30','','Group 1','Sold 12 Dec']]],
['Weights','412 weights',['Tag','Day','kg','Since last','By'],[['0017','2026-12-21','351','+12','Anna'],['0017','2026-11-09','339','+9','Ben'],['17','2026-12-21','312.5','+18.5','Anna'],['031','2026-12-25','214','','Anna']]],
['Medicine','188 doses and treatments, with the slaughter date',['Tag','Day','Medicine','Batch','Dose','No slaughter until','By'],[['0017','2026-12-21','Sample Vaccine','007','2 ml','2027-01-11','Anna'],['17','2026-12-21','Sample LA','L22','9 ml','2027-01-04','Ben'],['204','2026-11-30','Sample Dip','','','2026-12-07','Anna']]],
['Everything else','96 other things, such as births, moves and sales',['Tag','Day','What','More','By'],[['031','2026-12-25','Weaned','Group 1 to Group 4','Anna'],['0017','2026-12-20','Inspected','Lame, check again','Ben'],['204','2026-12-12','Sold','To Sample Buyer','Anna'],['0017','2026-05-18','Calf born','031, heifer calf','Anna']]]];
const FILE='Sample Farm, 25 December 2026.xlsx';
const table=(i,n)=>{const [,,h,r]=SH[i];return `<div class="tw" tabindex="0"><table><tr>${h.map(x=>`<th>${x}</th>`).join('')}</tr>${r.slice(0,n).map(x=>`<tr class="${x[0]=='0017'?'hi':''}">${x.map((c,j)=>`<td class="${/^[+1-9][\d.]*$/.test(c)&&j?'n':''}">${c}</td>`).join('')}</tr>`).join('')}</table></div>`};
const acts=()=>`${B('save','p',F().saved?'Save it again':'Save the Excel file')}${B('send','t','Send it to someone')}`;
const parts=()=>SH.map(([n,c],i)=>`<button class="rw ${U.peek==i?'op':''}" data-do="peek" data-i="${i}" aria-expanded="${U.peek==i}"><span><b>${n}</b><small>${c}</small></span><i class="wd">${U.peek==i?'Close':'See'}</i></button>${U.peek==i?table(i,3):''}`).join('');
const r1=()=>U.page!='rec'?profile():`<div class="page">${head('Take my records out')}<div class="in" id="in"><p class="lead">One Excel file with everything on Sample Farm. It has four sheets.</p><div class="dl"></div>${parts()}<p class="lead sm">Your records stay in StockMan too.</p></div><div class="foot">${acts()}</div></div>`;
const r2=()=>U.page!='rec'?profile():`<div class="page">${head('Take my records out')}<div class="fn">${ic('file',20)}<span>${FILE}</span></div><div class="in xl" id="in">${table(U.tab||0,9)}<p class="sm">${SH[U.tab||0][1]}. The first ones stand here.</p></div><div class="tabs">${SH.map(([n],i)=>B('tab','',n,`data-i="${i}" aria-pressed="${(U.tab||0)==i}"`)).join('')}</div><div class="foot">${acts()}</div></div>`;
const r3=()=>profile()+(U.page!='rec'?'':`<div class="veil" data-do="shut"></div><div class="sheet"><h2>Take my records out</h2><p>One Excel file with everything on Sample Farm. Your records stay in StockMan too.</p>${B('what','u l',U.what?'Close the list':'What is in it?')}${U.what?`<div class="inl">${parts()}</div>`:''}<div class="mt">${acts()}</div>${B('shut','t','Cancel')}</div>`);
const sending=()=>`<div class="veil" data-do="unsend"></div><div class="sheet"><h2>Send it with</h2><p class="sm">${FILE}</p><div class="tls">${B('sent','tl','<span>WhatsApp</span>')}${B('sent','tl','<span>Email</span>')}</div>${B('unsend','t','Cancel')}</div>`;

// ---------- drawing ----------
const ph=document.getElementById('ph'),$=i=>document.getElementById(i);
const view=()=>F().out?signedOut():[[a1,a2,a3],[r1,r2,r3]][S.p][V()]()+(S.p==0&&V()<2&&U.sh?sheet(U.sh):'')+(U.sending?sending():'');
function draw(keep=1){const at=$('in')?.scrollTop||0,x=ph.querySelector('.tw')?.scrollLeft||0,cur=document.activeElement?.id=='nm'?document.activeElement.selectionStart:null;ph.innerHTML=view()+(U.toast?`<div class="toast" role="status"><span>${U.toast}</span></div>`:'');
 if($('in'))$('in').scrollTop=keep?at:S.p&&!U.page?9999:0;const t=ph.querySelector('.tw');if(t&&keep)t.scrollLeft=x;if(cur!=null&&$('nm')){$('nm').focus({preventScroll:true});$('nm').setSelectionRange(cur,cur)}around()}
const ABOUT=[['A page of its own behind your name. What you change opens in a sheet, as everywhere in StockMan.','No new page. Your account folds open below your name, and each line opens where it stands, as on the card of an animal.','One sheet from below, with the four things you can do as large buttons.'],
['A page that shows what is in the file. Tap See and the first lines of that sheet open.','You look at the file itself, as Excel will show it. Tap a sheet at the bottom, and slide the table sideways.','One sheet over the profile. Save it or send it at once, and look inside only if you want.']];
const TITLE=['Your account','Take your records out'];
const TODO=[['Change the name to Anna Botha.','Change the password. A tap fills in an example.','See what happens when you delete your account, and keep it.','Sign out, and in again.'],['See what the file says of 0017.','Save the file on the phone.','Send it to someone.']];
const DONE=[()=>{const f=F();return[/^anna botha$/i.test(f.name),f.pw,f.del,f.seen]},()=>{const f=F();return[f.seen,f.saved,f.sent]}];
function around(){const p=S.p;$('parts').innerHTML=['Your account','Records out'].map((n,i)=>`<button data-p="${i}" aria-pressed="${p==i}">${n}</button>`).join('');$('vers').innerHTML=NAMES[p].map((n,i)=>`<button data-ver="${i}" aria-pressed="${V()==i}"><i class="nr">${i+1}</i>${n}</button>`).join('');
 $('ttl').textContent=TITLE[p];$('about').textContent=ABOUT[p][V()];$('which').hidden=!p;$('other').textContent=p?'Back to your account':'Go on to taking records out';
 const d=DONE[p]();$('todo').innerHTML=TODO[p].map((t,i)=>`<li class="${d[i]?'ok':''}">${t}</li>`).join('');const n=d.filter(Boolean).length;$('goj').textContent=n?`${n} of ${d.length} done`:'What to try'}
const say=t=>{U.toast=t;clearTimeout(say.h);say.h=setTimeout(()=>{U.toast=null;ph.querySelector('.toast')?.remove()},3600)};
const close=t=>{const page=V()==2&&S.p==0?null:U.page;U={page};if(t)say(t);draw()};
const DO={
 none(){say('This works as it does today');draw()},
 acct(){if(S.p)return DO.none();if(V()==1&&U.page){U={};return draw()}U={page:'acct'};draw(V()?1:0)},
 rec(){U={page:'rec'};draw(V()==2?1:0)},
 back(){if(!U.page){say('Work and Herd are not in this round');return draw()}U={};draw(0)},
 shut(){if(V()==2)U={};else U={page:U.page,peek:U.peek};draw()},tiles(){U={page:'acct'};draw()},
 ed(e){const k=e.k;if(V()==1)U={page:'acct',ed:U.ed==k?null:k};else U={page:'acct',sh:k};draw();if(k=='name')$('nm')?.focus({preventScroll:true})},
 edname(){U={page:'acct',ed:'name'};draw();$('nm')?.focus({preventScroll:true})},edpw(){U={page:'acct',ed:'pw'};draw()},
 out(){U={page:'acct',sh:'out'};draw()},priv(){U={page:'acct',sh:'priv'};draw()},del(){U={page:'acct',sh:'del'};draw()},
 fill(e){U[e.k]=1;draw()},show(){U.show=!U.show;draw()},
 savename(){F().name=U.typed.trim();close(`You are ${esc(F().name)} now`)},savepw(){F().pw=1;close('The password is changed')},
 keep(){F().del=1;close('Your account stays')},delnow(){F().del=1;close('Nothing is deleted here. This is only a drawing')},
 outnow(){F().out=1;U={};draw(0)},in(){F().out=0;F().seen=1;U={};say('Signed in again');draw(0)},
 peek(e){const i=+e.i;U.peek=U.peek===i?null:i;if(U.peek!=null)F().seen=1;draw()},tab(e){U.tab=+e.i;F().seen=1;draw(0)},what(){U.what=!U.what;draw()},
 save(){F().saved=1;say('Saved in Downloads');draw()},send(){U.sending=1;draw()},unsend(){U.sending=0;draw()},sent(){F().sent=1;U.sending=0;say('Sent. Nothing really left this page');draw()}};
ph.addEventListener('click',e=>{const b=e.target.closest('[data-do]');if(b&&!b.disabled){U.toast=null;DO[b.dataset.do](b.dataset)}});
ph.addEventListener('input',e=>{if(e.target.id=='nm'){U.typed=e.target.value;draw()}});

// ---------- around the phone ----------
const KEY='account-and-records',QS=[['work','Work with'],['look','Looks'],['farm','For farmers']],WHICH=['Farmer and foreman','Only a farmer'];
const P=(()=>{const n={a:[{},{}]};try{const v=JSON.parse(localStorage['stockman-'+KEY]);return v?.a?v:n}catch{return n}})();
let doc=null,busy=0,again=0,wait;
const note=t=>{$('note').textContent=t};
const line=p=>{const a=P.a[p];return `StockMan ${p?'records out':'account'}. ${QS.map(([k,w])=>`${w}: ${a[k]==null?'no pick':a[k]==3?'none':NAMES[p][a[k]]}`).join('. ')}.${p&&a.jobs!=null?` Who: ${WHICH[a.jobs]}.`:''}${a.why?' '+a.why:''}`};
const text=()=>line(0)+'\n'+line(1);
async function save(){try{localStorage['stockman-'+KEY]=JSON.stringify(P)}catch{}if(!doc)return note('Copy your picks to the chat when you are done.');if(busy){again=1;return}busy=1;note('Saving');
 try{await doc.set({page:'Account and records, round 24',a:JSON.stringify(P.a),text:text(),at:new Date().toISOString()});note('Saved. Claude can read it.')}catch{note('Not saved with the page. Copy it to the chat instead.')}busy=0;if(again){again=0;save()}}
const answers=()=>{const a=P.a[S.p];for(const q of document.querySelectorAll('.q[data-q]'))q.lastElementChild.innerHTML=['1','2','3','None'].map((n,i)=>`<button data-a="${i}" aria-pressed="${a[q.dataset.q]===i}">${n}</button>`).join('');$('which').lastElementChild.innerHTML=WHICH.map((n,i)=>`<button data-a="${i}" aria-pressed="${a.jobs===i}">${n}</button>`).join('');$('why').value=a.why||''};
$('side').addEventListener('click',e=>{const b=e.target.closest('[data-a]');if(!b)return;const k=b.closest('.q').dataset.q||'jobs',a=P.a[S.p],v=+b.dataset.a;a[k]=a[k]===v?null:v;answers();save()});
$('why').oninput=()=>{P.a[S.p].why=$('why').value;clearTimeout(wait);wait=setTimeout(save,700)};
const part=p=>{S.p=p;U={};answers();draw(0);scrollTo({top:0,behavior:'smooth'})};
$('parts').onclick=e=>{const b=e.target.closest('[data-p]');if(b)part(+b.dataset.p)};$('other').onclick=()=>part(1-S.p);
$('vers').onclick=e=>{const b=e.target.closest('[data-ver]');if(b){S.v[S.p]=+b.dataset.ver;U={};draw(0)}};
$('goj').onclick=()=>$('side').scrollIntoView({behavior:'smooth'});
$('again').onclick=()=>{S.farm[S.p][V()]=fresh();U={};draw(0);scrollTo({top:0,behavior:'smooth'})};
$('copy').onclick=()=>navigator.clipboard.writeText(text()).then(()=>note('Copied. Paste it in the chat.'),()=>note(text()));
answers();draw(0);
if(window.claude?.use)claude.use('db').then(async db=>{if(!db)return;const d=db.doc('reviews/'+KEY);const s=await d.get().catch(()=>null);if(!s)return;doc=d;
 if(s.exists&&P.a.every(a=>!Object.keys(a).length)){try{P.a=JSON.parse(s.data().a);answers()}catch{}}else if(P.a.some(a=>Object.keys(a).length))save()}).catch(()=>{});
}
