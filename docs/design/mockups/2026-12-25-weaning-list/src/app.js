{
// ---------- the farm ----------
const COLOURS={blue:['#BFD6E4','#7FA6BC','#17303F'],yellow:['#F6DA7C','#CFA93A','#40300A'],green:['#C2D9A4','#8DAF66','#23360F'],white:['#FFFFFF','#8C9A78','#1D2414']};
const GROUPS=[['2','Hill'],['4','River'],['1','Ridge']];
const weanFarm=()=>({to:null,done:0,calves:[
 {tag:'31',colour:'yellow',mother:'0009',sex:'heifer',age:7},
 {tag:'031',colour:'yellow',mother:'0014',sex:'heifer',age:8},
 {tag:'032',colour:'yellow',mother:'0021',sex:'bull',age:7},
 {tag:'033',colour:'green',mother:'0026',sex:'heifer',age:7},
 {tag:'035',colour:'green',mother:'0033',sex:null,age:7},
 {tag:'036',colour:'green',mother:'0038',sex:'bull',age:3},
 {tag:'037',colour:'yellow',mother:null,sex:'steer',age:8},
 {tag:'038',colour:'yellow',mother:'0041',sex:'heifer',age:7}]});
const NAMES=['List','Two pens'];
const S={v:0,farm:[weanFarm(),weanFarm()]};
let U={};
const F=()=>S.farm[S.v],V=()=>S.v;
const esc=s=>String(s).replace(/[&<>"']/g,c=>'&#'+c.charCodeAt()+';'),up=s=>s[0].toUpperCase()+s.slice(1);
const tag=(t,c,w=46)=>{const[f,e,n]=COLOURS[c];return `<svg class="tg" width="${w}" height="${w*55/60}" viewBox="0 0 60 55" aria-hidden="true"><path d="M17 2H43L58 15V49a4 4 0 0 1-4 4H6a4 4 0 0 1-4-4V15z" fill="${f}" stroke="${e}" stroke-width="1.5"/><circle cx="30" cy="10" r="3.2" fill="#fff" stroke="${e}"/><text x="30" y="37" text-anchor="middle" font-family="Roboto,sans-serif" font-weight="700" font-size="${t.length>3?19:22}" fill="${n}">${esc(t)}</text></svg>`};
const IC={x:'M6 6l12 12M18 6L6 18',back:'M20 12H5M11 5l-7 7 7 7',ok:'M5 12.500l4.500 4.500L19 7',del:'M9 6h11v12H9l-6-6zM12 10l4 4M16 10l-4 4',cut:'M6 7a2 2 0 1 0 .1 0M6 17a2 2 0 1 0 .1 0M8 9l12 8M8 15l12-8',horn:'M4 5c0 7 3 10 8 10s8-3 8-10M9 15v4h6v-4'};
const ic=(n,s=24)=>`<svg width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${IC[n]}"/></svg>`;
const B=(d,cls,body,more='')=>`<button class="${cls}" data-do="${d}" ${more}>${body}</button>`;
const alike=t=>({'31':'31, not 031','031':'031, not 31'})[t];
const head=(t,r='')=>`<div class="hd">${B('back','back',ic('back'),'aria-label="Back"')}<span>${t}</span>${r}</div>`;
const pad=()=>`<div class="pad">${[1,2,3,4,5,6,7,8,9,'.',0].map(k=>B('key','',k,`data-k="${k}"`)).join('')}${B('key','',ic('del',26),'data-k="del" aria-label="Delete"')}</div>`;
const kgW=t=>`<p class="kg ${t?'':'e'}">${t||'0.0'} <small>kg</small></p>`;
const nice=t=>t?String(+t):'';

// ---------- weaning ----------
const kindNow=c=>c.sex?(c.weaned?{heifer:'Heifer',bull:'Bull',steer:'Steer'}:{heifer:'Heifer calf',bull:'Bull calf',steer:'Steer calf'})[c.sex]:'Calf';
const leaving=()=>F().calves.filter(c=>!c.stay),unsure=()=>leaving().find(c=>!c.sex);
const grp=n=>`Group ${n}, ${GROUPS.find(g=>g[0]==n)[1]}`;
const mum=c=>c.mother?`Mother ${c.mother}`:'Mother was sold';
const weanBtn=()=>{const f=F(),n=leaving().length,u=unsure();return B('wean','p',!n?'No calf is chosen':u?`Is ${u.tag} a heifer or a bull?`:!f.to?'Choose where they go':`Wean ${n} calves`,!n||u||!f.to?'disabled':'')};
const sexChips=c=>`<div class="two">${[['heifer','Heifer'],['bull','Bull']].map(([k,w])=>B('sex','chip',w,`data-t="${c.tag}" data-v="${k}" aria-pressed="${c.sex==k}"`)).join('')}</div>`;
const toSheet=()=>`<div class="veil" data-do="shut"></div><div class="sheet"><h2>Where do they go?</h2><div style="display:grid;gap:8px">${GROUPS.map(([n,c])=>B('to','chip',n=='1'?'They stay in Group 1':`Group ${n}, ${c}`,`data-v="${n}" aria-pressed="${F().to==n}"`)).join('')}</div>${B('shut','t','Back')}</div>`;
const far=t=>+t>330||+t<60;
const kgSheet=()=>{const c=F().calves.find(c=>c.tag==U.kg),t=U.typed;return `<div class="veil" data-do="shut"></div><div class="pop"><div class="top">${tag(c.tag,c.colour,64)}<div><b>${kindNow(c)}</b><small>${mum(c)}, ${c.age} months</small>${alike(c.tag)?`<small class="warn" style="font-weight:700">${alike(c.tag)}</small>`:''}</div>${B('shut','x',ic('x'),'aria-label="Close"')}</div><div class="in">${V()==1?`<div style="padding:12px 14px 0"><p style="font-weight:500;margin-bottom:6px">Heifer or bull?</p>${c.sex=='steer'?'<p>A steer. Castrating was recorded.</p>':sexChips(c)}</div>`:''}<div style="text-align:center;padding:16px 0 12px">${kgW(t)}${t&&far(t)?'<p class="warn" style="font-weight:500">Far from what we expect. Look again.</p>':''}</div>${pad()}</div><div class="foot">${B('savekg','p',+t?`${c.tag} weighs ${nice(t)} kg`:V()==1?'Done':'Type the weight',+t||V()==1?'':'disabled')}${V()==1?B('stayt','t','Back to its mother'):''}</div></div>`};
const weaned=()=>{const f=F(),l=f.calves.filter(c=>c.weaned),n=k=>l.filter(c=>c.sex==k).length,w=[[n('heifer'),'heifer'],[n('bull'),'bull'],[n('steer'),'steer']].filter(x=>x[0]).map(([a,b])=>`${a} ${b}${a>1?'s':''}`).join(', '),s=f.calves.filter(c=>!c.weaned);
 return `<div class="page">${head('Wean')}<div class="in"><div class="end">${ic('ok',56)}<h2>${l.length} calves are weaned</h2><p>${w}, in ${grp(f.to)}.${s.length?`<br>${s.map(c=>c.tag).join(', ')} stay${s.length>1?'':'s'} with ${s.length>1?'their mothers':'its mother'}.`:''}</p></div>${l.map(c=>`<div class="ln">${tag(c.tag,c.colour,46)}<span><b>${kindNow(c)}</b><small>${mum(c)}</small></span><b>${c.kg?c.kg+' kg':''}</b></div>`).join('')}</div><div class="foot">${B('unwean','t','Undo')}</div></div>`};
// 1, the list in two parts. Both headings stay in view, so the counts do too.
const row1=c=>`<div class="row w4" data-t="${c.tag}">${tag(c.tag,c.colour,50)}<button class="txt" data-do="tick" data-t="${c.tag}" tabindex="-1" aria-hidden="true"><b>${c.sex?kindNow(c):'Calf'}</b><small>${c.mother?`Mother ${c.mother}`:'Mother was sold'}</small><small>${c.age} months</small>${alike(c.tag)?`<small class="warn">${alike(c.tag)}</small>`:''}</button>${c.stay?'<i></i>':B('kg','wt '+(c.kg?'':'e'),c.kg||'0.0',`data-t="${c.tag}" aria-label="Weight of ${c.tag}"`)}${B('tick','u mv',c.stay?'Goes':'Stays',`data-t="${c.tag}" aria-label="${c.tag} ${c.stay?'goes':'stays'}"`)}</div>${!c.sex&&!c.stay?`<div class="askr" data-t="q${c.tag}"><p>Is ${c.tag} a heifer or a bull?</p>${sexChips(c)}</div>`:''}`;
const w1=()=>{const f=F(),go=f.calves.filter(c=>!c.stay),st=f.calves.filter(c=>c.stay);return `<div class="page">${head('Wean')}<div class="in" id="in"><div class="ln"><span>From</span><b>${grp('1')}</b><i></i></div><div class="ln"><span>To</span><b ${f.to?'':'class="nk"'}>${f.to?grp(f.to):'Not chosen'}</b>${B('toask','act2',f.to?'Change':'Choose')}</div>
<div class="part g"><b>Going</b><span>${go.length}</span><small>Mother</small><small>Weight, kg</small></div>${go.map(row1).join('')||'<p class="none">No calf goes</p>'}<div class="part s"><b>Staying</b><span>${st.length}</span><small></small><small></small></div>${st.map(row1).join('')||'<p class="none">No calf stays with its mother</p>'}</div><div class="foot">${weanBtn()}</div></div>${U.to?toSheet():''}${U.kg?kgSheet():''}`};
// 2, two pens
const w2=()=>{const f=F(),t=(c,b)=>B(b?'kg':'over','',`${tag(c.tag,c.colour,56)}${b?(c.sex?'':'<i class="qm">?</i>')+`<span>${c.kg?c.kg+' kg':`<small>${c.sex?up(c.sex):'Calf'}</small>`}</span>`:`<small>${c.age} months</small>`}`,`data-t="${c.tag}" aria-label="${c.tag}, ${b?'in the new pen':'with its mother'}"`),a=f.calves.filter(c=>!c.over),b=f.calves.filter(c=>c.over);
return `<div class="page">${head('Wean')}<div class="in" id="in" style="display:flex;flex-direction:column"><div class="pen a"><header><b>With their mothers</b><span>Group 1</span></header><div class="tags">${a.map(c=>t(c)).join('')||'<p style="grid-column:1/-1;color:var(--quiet)">Every calf is through the gate</p>'}</div></div><div class="fence">${a.length?B('all','chip',b.length?'Let the rest through':'Let them all through'):'<span class="chip" style="display:grid;place-content:center">Gate</span>'}</div><div class="pen b"><header><b>Weaned</b>${B('toask','act2',f.to?(f.to=='1'?'Stay in Group 1':grp(f.to)):'Choose the group','style="margin:0"')}</header><div class="tags">${b.map(c=>t(c,1)).join('')||'<p style="grid-column:1/-1;color:#6b6350">Tap a calf and it walks through</p>'}</div></div></div><div class="foot">${weanBtn()}</div></div>${U.to?toSheet():''}${U.kg?kgSheet():''}`};
const DONE0=()=>{const f=F(),g=t=>f.calves.find(c=>c.tag==t);return[f.done?!g('036').weaned:!!g('036').stay,g('031').kg==214&&!g('31').kg,g('035').sex=='heifer',f.to=='4',!!f.done&&f.calves.filter(c=>c.weaned).length==7]};

// ---------- drawing ----------
const ph=document.getElementById('ph'),$=i=>document.getElementById(i);
const view=()=>F().done?weaned():[w1,w2][V()]();
function draw(to){const at=$('in')?.scrollTop||0,pops=!!ph.querySelector('.pop,.sheet'),pg=()=>ph.querySelector('.page');ph.innerHTML=view();
 // The line stands above the button and covers nothing.
 if(U.toast&&!ph.querySelector('.pop,.sheet')){const t=document.createElement('div');t.className='toast';t.setAttribute('role','status');t.innerHTML=`<span>${U.toast.t}</span>${U.toast.undo?'<button data-do="undo">Undo</button>':''}`;const f=ph.querySelector('.page>.foot');f?f.before(t):pg().append(t)}
 if(pops)for(const e of ph.querySelectorAll('.pop,.veil,.sheet'))e.style.animation='none';if($('in'))$('in').scrollTop=to??at;around()}
const ABOUT=['The list, in two parts. Going and Staying stay in view with their counts. Tap Stays or Goes, or the words of a calf, and it moves to the other part. Tap its weight to type it.','Two pens, as you tried it. Tap a calf and it walks through. Tap it again in the new pen to weigh it.'];
const TODO=['036 is only 3 months old. It stays with its mother.','031 weighs 214 kg.','035 is a heifer.','They go to Group 4, River.','Wean the other seven.'];
function around(){$('vers').innerHTML=NAMES.map((n,i)=>`<button data-ver="${i}" aria-pressed="${V()==i}">${n}</button>`).join('');$('about').textContent=ABOUT[V()];
 const d=DONE0();$('todo').innerHTML=TODO.map((t,i)=>`<li class="${d[i]?'ok':''}">${t}</li>`).join('');const n=d.filter(Boolean).length;$('goj').textContent=n?`${n} of 5 done`:'What to try'}
const say=(t,undo)=>{U.toast={t,undo};clearTimeout(say.h);say.h=setTimeout(()=>{U.toast=null;ph.querySelector('.toast')?.remove()},4500)};
const snap=()=>JSON.stringify(F()),restore=s=>{S.farm[V()]=JSON.parse(s)};
const C=t=>F().calves.find(c=>c.tag==t);
let lastSnap=null;
// Moves what changed place, so that the eye can follow a calf through the gate.
const MV='.tags button,.w4';
const flip=(fn)=>{const was={};ph.querySelectorAll(MV).forEach(b=>was[b.dataset.t]=b.getBoundingClientRect());fn();if(matchMedia('(prefers-reduced-motion:reduce)').matches)return;ph.querySelectorAll(MV).forEach(b=>{const a=was[b.dataset.t],n=b.getBoundingClientRect();if(a&&(a.top!=n.top||a.left!=n.left))b.animate([{transform:`translate(${a.left-n.left}px,${a.top-n.top}px)`},{transform:'none'}],{duration:260,easing:'ease-out'})})};
const DO={
 back(){if(F().done)return DO.unwean();say('The Work page is not in this round');draw()},
 shut(){U={};draw()},
 toask(){U={to:1};draw()},to(e){F().to=e.v;U={};draw()},
 tick(e){const c=C(e.t);flip(()=>{c.stay=!c.stay;if(c.stay)delete c.kg;say(`${c.tag} ${c.stay?'stays':'goes'}`);U.toast=null;draw()})},kg(e){U={kg:e.t,typed:C(e.t).kg?String(C(e.t).kg):''};draw()},sex(e){const c=C(e.t);c.sex=e.v;c.asked=1;draw()},
 key(e){let t=U.typed||'';if(e.k=='del')t=t.slice(0,-1);else if(e.k=='.')t=t.includes('.')||!t?t:t+'.';else if(t=='0')t=e.k;else if(!/\.\d/.test(t)&&t.replace(/\..*/,'').length<(t.includes('.')?9:3))t+=e.k;U.typed=t;U.moved=0;draw()},
 savekg(){const c=C(U.kg);if(+U.typed)c.kg=+U.typed;else delete c.kg;U={};draw()},stayt(){const c=C(U.kg);U={};c.over=0;c.stay=1;delete c.kg;flip(draw)},
 over(e){const c=C(e.t);flip(()=>{c.over=1;c.stay=0;draw()})},all(){flip(()=>{for(const c of F().calves){c.over=1;c.stay=0}draw()})},
 wean(){lastSnap=snap();const f=F();for(const c of f.calves)c.weaned=!c.stay;f.done=1;U={};draw(0)},unwean(){const f=F();f.done=0;for(const c of f.calves)c.weaned=0;U={};draw(0)},
 undo(){U.toast.undo()}};
ph.addEventListener('click',e=>{const b=e.target.closest('[data-do]');if(b&&!b.disabled)DO[b.dataset.do](b.dataset)});

// ---------- around the phone ----------
// What you answer stays on this phone and, when the page can, is saved with the page, so Claude can read it.
const KEY='weaning',WHICH=['The list','Two pens'];
const P=(()=>{try{return JSON.parse(localStorage['stockman-'+KEY])||{}}catch{return{}}})();
let doc=null,busy=0,again=0,wait;
const note=t=>{$('note').textContent=t};
const text=()=>`StockMan weaning. Build: ${P.pick==null?'no pick':WHICH[P.pick]}.${P.why?' '+P.why:''}`;
async function save(){try{localStorage['stockman-'+KEY]=JSON.stringify(P)}catch{}if(!doc)return note('Copy your pick to the chat when you are done.');if(busy){again=1;return}busy=1;note('Saving');
 try{await doc.set({page:'Weaning, round 23',pick:P.pick??null,why:P.why||'',text:text(),at:new Date().toISOString()});note('Saved. Claude can read it.')}catch{note('Not saved with the page. Copy it to the chat instead.')}busy=0;if(again){again=0;save()}}
const answers=()=>{$('pick').innerHTML=WHICH.map((n,i)=>`<button data-a="${i}" aria-pressed="${P.pick===i}">${n}</button>`).join('');$('why').value=P.why||''};
$('pick').onclick=e=>{const b=e.target.closest('[data-a]');if(b){const v=+b.dataset.a;P.pick=P.pick===v?null:v;answers();save()}};
$('why').oninput=()=>{P.why=$('why').value;clearTimeout(wait);wait=setTimeout(save,700)};
const go=v=>{S.v=v;U={};draw(0);scrollTo({top:0,behavior:'smooth'})};
$('vers').onclick=e=>{const b=e.target.closest('[data-ver]');if(b)go(+b.dataset.ver)};$('other').onclick=()=>go(1-S.v);
$('goj').onclick=()=>$('side').scrollIntoView({behavior:'smooth'});
$('again').onclick=()=>{S.farm[V()]=weanFarm();go(S.v)};
$('copy').onclick=()=>navigator.clipboard.writeText(text()).then(()=>note('Copied. Paste it in the chat.'),()=>note(text()));
answers();draw();
if(window.claude?.use)claude.use('db').then(async db=>{if(!db)return;const d=db.doc('reviews/'+KEY);const s=await d.get().catch(()=>null);if(!s)return;doc=d;
 if(s.exists&&P.pick==null&&!P.why){const v=s.data();P.pick=v.pick;P.why=v.why;answers()}else if(P.pick!=null||P.why)save()}).catch(()=>{});
}
