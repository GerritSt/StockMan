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
const crushFarm=()=>({mark:'',how:'Brand',started:0,herd:[
 {tag:'31',colour:'yellow',kind:'heifer calf',jobs:{}},{tag:'031',colour:'yellow',kind:'heifer calf',jobs:{}},
 {tag:'032',colour:'yellow',kind:'bull calf',jobs:{}},{tag:'036',colour:'green',kind:'bull calf',jobs:{}},
 {tag:'0014',colour:'blue',kind:'cow',old:'KB3',jobs:{}}]});
const NAMES=[['List','One by one','Two pens'],['Columns','All at once','Tap tags']];
const JOBS=[['brand','Brand'],['castrate','Castrate'],['dehorn','Dehorn']],WHY=['No horns','Later','Animal absent'];
const S={p:0,v:[0,0],farm:[[0,1,2].map(weanFarm),[0,1,2].map(crushFarm)]};
let U={};
const F=()=>S.farm[S.p][S.v[S.p]],V=()=>S.v[S.p];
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
const kgSheet=()=>{const c=F().calves.find(c=>c.tag==U.kg),t=U.typed;return `<div class="veil" data-do="shut"></div><div class="pop"><div class="top">${tag(c.tag,c.colour,64)}<div><b>${kindNow(c)}</b><small>${mum(c)}, ${c.age} months</small>${alike(c.tag)?`<small class="warn" style="font-weight:700">${alike(c.tag)}</small>`:''}</div>${B('shut','x',ic('x'),'aria-label="Close"')}</div><div class="in">${V()==2?`<div style="padding:12px 14px 0"><p style="font-weight:500;margin-bottom:6px">Heifer or bull?</p>${c.sex=='steer'?'<p>A steer. Castrating was recorded.</p>':sexChips(c)}</div>`:''}<div style="text-align:center;padding:16px 0 12px">${kgW(t)}${t&&far(t)?'<p class="warn" style="font-weight:500">Far from what we expect. Look again.</p>':''}</div>${pad()}</div><div class="foot">${B('savekg','p',+t?`${c.tag} weighs ${nice(t)} kg`:V()==2?'Done':'Type the weight',+t||V()==2?'':'disabled')}${V()==2?B('stayt','t','Back to its mother'):''}</div></div>`};
const weaned=()=>{const f=F(),l=f.calves.filter(c=>c.weaned),n=k=>l.filter(c=>c.sex==k).length,w=[[n('heifer'),'heifer'],[n('bull'),'bull'],[n('steer'),'steer']].filter(x=>x[0]).map(([a,b])=>`${a} ${b}${a>1?'s':''}`).join(', '),s=f.calves.filter(c=>!c.weaned);
 return `<div class="page">${head('Wean')}<div class="in"><div class="end">${ic('ok',56)}<h2>${l.length} calves are weaned</h2><p>${w}, in ${grp(f.to)}.${s.length?`<br>${s.map(c=>c.tag).join(', ')} stay${s.length>1?'':'s'} with ${s.length>1?'their mothers':'its mother'}.`:''}</p></div>${l.map(c=>`<div class="ln">${tag(c.tag,c.colour,46)}<span><b>${kindNow(c)}</b><small>${mum(c)}</small></span><b>${c.kg?c.kg+' kg':''}</b></div>`).join('')}</div><div class="foot">${B('unwean','t','Undo')}</div></div>`};
// 1, the list
const w1=()=>{const f=F();return `<div class="page">${head('Wean')}<div class="in" id="in"><div class="ln"><span>From</span><b>${grp('1')}</b><i></i></div><div class="ln"><span>To</span><b ${f.to?'':'class="nk"'}>${f.to?grp(f.to):'Not chosen'}</b>${B('toask','act2',f.to?'Change':'Choose')}</div>
<div class="heads w1" style="margin-top:12px"><span>Wean</span><span>Tag</span><span style="text-align:left;padding-left:12px">Mother</span><span>Weight</span></div>${f.calves.map(c=>`<div class="row w1 ${c.stay?'off':''}">${B('tick','tk',`<i>${c.stay?'':ic('ok',20)}</i>`,`role="checkbox" aria-checked="${!c.stay}" aria-label="Wean ${c.tag}" data-t="${c.tag}"`)}${tag(c.tag,c.colour,50)}<span class="txt"><b>${c.mother||'Was sold'}</b><small>${c.stay?'Stays with her':`${c.sex?kindNow(c):'Calf'}, ${c.age} months`}</small></span>${c.stay?'<span></span>':B('kg','wt '+(c.kg?'':'e'),c.kg||'0.0',`data-t="${c.tag}" aria-label="Weight of ${c.tag}"`)}</div>${!c.sex&&!c.stay?`<div class="askr"><p>Heifer or bull?</p>${sexChips(c)}</div>`:''}`).join('')}</div><div class="foot">${weanBtn()}</div></div>${U.to?toSheet():''}${U.kg?kgSheet():''}`};
// 2, one calf at a time
const w2=()=>{const f=F();if(U.at==null)return `<div class="page">${head('Wean')}<div class="in"><div class="start"><h2>8 calves of Group 1</h2><p>They come by one at a time.</p><h3>Where do they go?</h3><div style="display:grid;gap:8px">${GROUPS.map(([n,c])=>B('to','chip',n=='1'?'They stay in Group 1':`Group ${n}, ${c}`,`data-v="${n}" aria-pressed="${f.to==n}"`)).join('')}</div></div></div><div class="foot">${B('go','p',f.to?'Start with 31':'Choose where they go',f.to?'':'disabled')}</div></div>`;
 const c=f.calves[U.at],t=U.typed||'';return `<div class="page">${head('Wean',`<small style="padding-right:12px">${U.at+1} of 8</small>`)}<div class="prog"><i style="width:${U.at/8*100}%"></i></div><div class="in" id="in"><div class="one" ${U.moved?'':'style="animation:none"'}>${tag(c.tag,c.colour,118)}<b class="n">${kindNow(c)}, ${c.age} months</b><p>${mum(c)}${alike(c.tag)?` · <b class="warn">${alike(c.tag)}</b>`:''}</p>${c.sex&&!c.asked?'':`<div style="width:100%;margin-top:8px">${sexChips(c)}</div>`}<div style="margin-top:10px">${kgW(t)}${t&&far(t)?'<p class="warn" style="font-weight:500">Far from what we expect. Look again.</p>':''}</div></div></div>${pad()}<div class="foot" style="border:0">${B('wean1','p',!c.sex?'Heifer or bull?':+t?`Wean ${c.tag} at ${nice(t)} kg`:`Wean ${c.tag} without a weight`,c.sex?'':'disabled')}${B('stay1','u',c.mother?`${c.tag} stays with ${c.mother}`:`${c.tag} stays`,'style="width:100%"')}</div></div>`};
// 3, two pens
const w3=()=>{const f=F(),t=(c,b)=>B(b?'kg':'over','',`${tag(c.tag,c.colour,56)}${b?(c.sex?'':'<i class="qm">?</i>')+`<span>${c.kg?c.kg+' kg':`<small>${c.sex?up(c.sex):'Calf'}</small>`}</span>`:`<small>${c.age} months</small>`}`,`data-t="${c.tag}" aria-label="${c.tag}, ${b?'in the new pen':'with its mother'}"`),a=f.calves.filter(c=>!c.over),b=f.calves.filter(c=>c.over);
return `<div class="page">${head('Wean')}<div class="in" id="in" style="display:flex;flex-direction:column"><div class="pen a"><header><b>With their mothers</b><span>Group 1</span></header><div class="tags">${a.map(c=>t(c)).join('')||'<p style="grid-column:1/-1;color:var(--quiet)">Every calf is through the gate</p>'}</div></div><div class="fence">${a.length?B('all','chip',b.length?'Let the rest through':'Let them all through'):'<span class="chip" style="display:grid;place-content:center">Gate</span>'}</div><div class="pen b"><header><b>Weaned</b>${B('toask','act2',f.to?(f.to=='1'?'Stay in Group 1':grp(f.to)):'Choose the group','style="margin:0"')}</header><div class="tags">${b.map(c=>t(c,1)).join('')||'<p style="grid-column:1/-1;color:#6b6350">Tap a calf and it walks through</p>'}</div></div></div><div class="foot">${weanBtn()}</div></div>${U.to?toSheet():''}${U.kg?kgSheet():''}`};
const DONE0=()=>{const f=F(),g=t=>f.calves.find(c=>c.tag==t);return[f.done&&!g('036').weaned,g('031').kg==214&&!g('31').kg,g('035').sex=='heifer',f.to=='4',!!f.done&&f.calves.filter(c=>c.weaned).length==7]};

// ---------- at the crush ----------
const may=(a,j)=>j=='castrate'?a.kind.startsWith('bull'):j=='brand'?!a.old:a.kind.includes('calf');
const why=(a,j)=>j=='brand'&&a.old?`Has ${a.old}`:'';
const past={brand:'branded',castrate:'castrated',dehorn:'dehorned'};
const left=a=>JOBS.filter(([j])=>may(a,j)&&!a.jobs[j]).map(j=>j[0]);
const hnow=a=>a.jobs.castrate==1?'Steer calf':up(a.kind);
const join=l=>l.length<2?l.join(''):l.slice(0,-1).join(', ')+' and '+l.at(-1);
const brandW=()=>F().how=='Tattoo'?'tattooed':'branded';
const did=j=>j=='brand'?brandW():past[j];
const markField=()=>`<div style="display:flex;gap:14px;align-items:center"><input class="mk mark" id="mk" maxlength="3" autocomplete="off" autocapitalize="characters" aria-label="Mark of the farm, up to three letters" placeholder="ABC" value="${esc(F().mark)}"><div class="two" style="flex:1">${['Brand','Tattoo'].map(h=>B('how','chip',h,`data-v="${h}" aria-pressed="${F().how==h}" style="padding:0 6px"`)).join('')}</div></div>`;
const top=(a)=>`<div class="top">${tag(a.tag,a.colour,64)}<div><b>${hnow(a)}</b><small>Group 3, Hill</small>${a.old?`<small>Has the mark ${a.old}</small>`:''}${alike(a.tag)?`<small class="warn" style="font-weight:700">${alike(a.tag)}</small>`:''}</div>${B('shut','x',ic('x'),'aria-label="Close"')}</div>`;
const allDone=()=>F().herd.every(a=>!left(a).length);
const ended=()=>{const f=F();return `<div class="page">${head('Group 3')}<div class="in"><div class="end">${ic('ok',56)}<h2>All calves are done</h2></div>${f.herd.filter(a=>Object.keys(a.jobs).length).map(a=>`<div class="ln">${tag(a.tag,a.colour,46)}<span><b>${hnow(a)}</b><small>${up(JOBS.filter(([j])=>a.jobs[j]).map(([j])=>a.jobs[j]==1?did(j):a.jobs[j].toLowerCase()).join(', '))}</small></span><i></i></div>`).join('')}</div><div class="foot">${B('undo2','t','Undo the last one')}</div></div>`};
const reasons=()=>`<div class="veil" data-do="shut2"></div><div class="sheet"><h2>Why is ${U.skip.t} not ${did(U.skip.j)}?</h2><div style="display:grid;gap:8px">${WHY.filter(w=>U.skip.j=='dehorn'||w!='No horns').map(w=>B('skipw','chip',w,`data-v="${w}"`)).join('')}</div>${B('shut2','t','Back')}</div>`;
// 1, columns
const c1=()=>{const f=F();if(!f.started)return `<div class="page">${head('New session')}<div class="in"><div class="start"><h3 style="margin-top:0">Group</h3><div class="two">${B('none','chip','Group 1')}${B('none','chip','Group 3','aria-pressed="true"')}</div><h3>Jobs</h3><div class="chs">${['Weigh','Vaccinate','Ear tags'].map(j=>B('none','',j)).join('')}${JOBS.map(j=>B('none','',j[1],'aria-pressed="true"')).join('')}</div><h3>Mark of the farm</h3>${markField()}</div></div><div class="foot">${B('go2','p',f.mark?'Start with Group 3':'Type the mark of the farm',f.mark?'':'disabled')}</div></div>`;
const cell=(a,j)=>{const d=a.jobs[j];return d==1?`<span class="ok" aria-label="${up(did(j))}">${ic('ok',26)}</span>`:d?`<span class="nil">${d}</span>`:may(a,j)?'<span class="todo"><i></i></span>':`<span class="nil">${why(a,j)||'–'}</span>`},a=U.open&&f.herd.find(a=>a.tag==U.open);
return `<div class="page">${head('Group 3',`<small style="padding-right:12px">${f.herd.filter(a=>!left(a).length).length} of 5</small>`)}<div class="in" id="in"><div class="heads c1"><span>Tag</span>${JOBS.map(j=>`<span>${j[1]}</span>`).join('')}</div>${f.herd.map(a=>B('open','row c1',tag(a.tag,a.colour,52)+JOBS.map(([j])=>cell(a,j)).join(''),`data-t="${a.tag}"`)).join('')}</div></div>
${a?`<div class="veil" data-do="shut"></div><div class="pop">${top(a)}<div class="in">${JOBS.map(([j,n])=>{const d=a.jobs[j];return `<div class="jl">${d==1?`<div><b class="done">${ic('ok')}${up(did(j))}${j=='brand'?` <span class="mark" style="font-size:20px">${f.mark}</span>`:''}</b>${B('unjob','u','Change',`data-j="${j}"`)}</div>`:d?`<div><b>Not ${did(j)}: ${d.toLowerCase()}</b>${B('unjob','u','Change',`data-j="${j}"`)}</div>`:may(a,j)?`<div>${B('job','p',j=='brand'?`${a.tag} is ${did(j)} ${f.mark}`:`${a.tag} is ${did(j)}`,`data-j="${j}"`)}${B('skip','u','Skip',`data-j="${j}"`)}</div>`:`<div style="color:var(--quiet)"><span>${n}: ${j=='brand'?`has ${a.old}`:j=='castrate'?'only for bulls':'only for calves'}</span></div>`}</div>`}).join('')}</div>${left(a).length?'':`<div class="foot">${B('nexta','p',f.herd.find(b=>left(b).length)?`Next, ${f.herd.find(b=>left(b).length).tag}`:'Finish')}</div>`}</div>`:''}${U.skip?reasons():''}`};
// 2, all at once
const c2=()=>{const f=F();if(!f.started)return `<div class="page">${head('Calves of Group 3')}<div class="in"><div class="start"><h2>What is the mark of your farm?</h2><p>The app remembers it.</p><div style="margin-top:18px">${markField()}</div><h3>What do you do today?</h3><div style="display:grid;gap:8px">${JOBS.map(([j,n])=>`<div class="tile on"><span class="bx">${ic('ok',18)}</span><span>${n}</span></div>`).join('')}</div></div></div><div class="foot">${B('go2','p',f.mark?'Start with 31':'Type the mark first',f.mark?'':'disabled')}</div></div>`;
const a=f.herd[U.at??=f.herd.findIndex(a=>left(a).length)],o=U.off||(U.off={}),can=JOBS.filter(([j])=>may(a,j)),on=can.filter(([j])=>!o[j]);return `<div class="page">${head('Calves of Group 3',`<small style="padding-right:12px">${U.at+1} of 4</small>`)}<div class="prog"><i style="width:${U.at/4*100}%"></i></div><div class="in" id="in"><div class="one" ${U.moved?'':'style="animation:none"'}><div style="height:8px"></div>${tag(a.tag,a.colour,138)}<b class="n">${hnow(a)}</b><p>${alike(a.tag)?`<b class="warn">${alike(a.tag)}</b>`:'Group 3, Hill'}</p><div class="tiles">${can.map(([j,n])=>`<div class="tile ${o[j]?'':'on'}"><span class="bx">${o[j]?'':ic('ok',18)}</span><span>${n}${o[j]?`<small>${o[j]}</small>`:j=='brand'?` <span class="mark" style="font-size:19px">${f.mark}</span>`:''}</span>${o[j]?B('onj','u','Yes, do it',`data-j="${j}"`):B('skip','u','Not now',`data-j="${j}"`)}</div>`).join('')}</div></div></div><div class="foot">${B('all2','p',on.length?`${a.tag} is ${join(on.map(([j])=>did(j)))}`:`Nothing done to ${a.tag}`)}</div></div>${U.skip?reasons():''}`};
// 3, tap the tags
const c3=()=>{const f=F(),j=U.j||(U.j='brand'),show=f.herd.filter(a=>may(a,j)),n=show.filter(a=>!a.jobs[j]).length;return `<div class="page">${head('Calves of Group 3')}<div class="irons">${JOBS.map(([k,w])=>B('iron','',(k=='brand'?`<span class="mark">${f.mark||'ABC'}</span>`:ic(k=='castrate'?'cut':'horn',28))+w,`data-j="${k}" aria-pressed="${j==k}"`)).join('')}</div><div class="in" id="in">${j=='brand'&&(!f.started||U.edit)?`<div class="start"><h3 style="margin-top:0">Mark of the farm</h3>${markField()}<div class="mt">${B('go2','p',f.mark?`Use ${f.mark}`:'Type the mark',f.mark?'':'disabled')}</div></div>`:`<div style="display:flex;align-items:center;justify-content:space-between;padding:6px 6px 0 14px"><b>${n?`Tap each calf you have ${did(j)}`:`All ${did(j)}`}</b>${j=='brand'?B('edit','u','Change mark'):''}</div><div class="herdt ${U.no?'no':''}">${show.map(a=>{const d=a.jobs[j];return B(d?'unjob3':'stamp',d?'st':'',tag(a.tag,a.colour,84)+`<span>${d==1?up(did(j)):d||hnow(a)}</span>`+(d==1?`<i class="stamp" ${U.last==a.tag+j?'':'style="animation:none"'}>${j=='brand'?f.mark:ic('ok',15)}</i>`:''),`data-t="${a.tag}" aria-label="${a.tag}, ${d==1?did(j):d||'not yet'}"`)}).join('')}</div>${n?`<div style="text-align:center">${B('no','u',U.no?'Cancel':`A calf is not ${did(j)}`)}${U.no?'<p>Tap the calf.</p>':''}</div>`:''}`}</div>${n&&f.started||!f.started?'':`<div class="foot">${B('nextj','p',allDone()?'Finish':`Next: ${JOBS.find(([k])=>show&&f.herd.some(a=>may(a,k)&&!a.jobs[k]))[1].toLowerCase()}`)}</div>`}</div>${U.skip?reasons():''}`};
const DONE1=()=>{const f=F(),g=t=>f.herd.find(a=>a.tag==t).jobs;return[f.started&&f.mark.toUpperCase()=='KB3'&&f.how=='Brand',g('032').brand==1&&g('032').castrate==1&&g('032').dehorn==1,g('036').dehorn=='No horns'&&g('036').brand==1&&g('036').castrate==1,['31','031'].every(t=>g(t).brand==1&&g(t).dehorn==1)]};

// ---------- drawing ----------
const ph=document.getElementById('ph'),$=i=>document.getElementById(i);
const view=()=>S.p==0?(F().done?weaned():[w1,w2,w3][V()]()):(U.end?ended():[c1,c2,c3][V()]());
function draw(to){const at=$('in')?.scrollTop||0,pops=!!ph.querySelector('.pop,.sheet'),pg=()=>ph.querySelector('.page');ph.innerHTML=view();
 // The line stands above the button and covers nothing.
 if(U.toast&&!ph.querySelector('.pop,.sheet')){const t=document.createElement('div');t.className='toast';t.setAttribute('role','status');t.innerHTML=`<span>${U.toast.t}</span>${U.toast.undo?'<button data-do="undo">Undo</button>':''}`;const f=ph.querySelector('.page>.foot');f?f.before(t):pg().append(t)}
 if(pops)for(const e of ph.querySelectorAll('.pop,.veil,.sheet'))e.style.animation='none';if($('in'))$('in').scrollTop=to??at;around()}
const TITLE=['Wean the calves of Group 1','Brand, castrate and dehorn'];
const ABOUT=[['Version 1. A list with everything in it. Untick who stays, tap a weight to type it, and wean them together.','Version 2. One calf at a time, as they come by. Each one is saved when you tap.','Version 3. Two pens with a gate between them. Tap a calf and it walks through. Tap it again in the new pen to weigh it.'],
 ['Version 1. Three more jobs in the session you know. Each job is a column, and a tap on a calf opens it.','Version 2. One calf at a time. Everything is ticked already, so one tap saves all of it.','Version 3. Pick the job, then tap each calf you have done. The mark lands on the tag.']];
const TODO=[['036 is only 3 months old. It stays with its mother.','031 weighs 214 kg.','035 is a heifer.','They go to Group 4, River.','Wean the other seven.'],['The mark of the farm is KB3. It is a brand, not a tattoo.','032 is branded, castrated and dehorned.','036 is branded and castrated. It has no horns.','31 and 031 are branded and dehorned.']];
const PT=['Your picks for weaning','Your picks for the crush'];
function around(){const p=S.p;$('parts').innerHTML=['Weaning','At the crush'].map((n,i)=>`<button data-p="${i}" aria-pressed="${p==i}">${n}</button>`).join('');$('vers').innerHTML=NAMES[p].map((n,i)=>`<button data-ver="${i}" aria-pressed="${V()==i}"><i class="nr">${i+1}</i>${n}</button>`).join('');
 $('ttl').textContent=TITLE[p];$('about').textContent=ABOUT[p][V()];$('pt').textContent=PT[p];$('which').hidden=!p;$('other').textContent=p?'Back to weaning':'Go on to the crush';
 const d=(p?DONE1:DONE0)();$('todo').innerHTML=TODO[p].map((t,i)=>`<li class="${d[i]?'ok':''}">${t}</li>`).join('');const n=d.filter(Boolean).length;$('goj').textContent=n?`${n} of ${d.length} done`:'What to try'}
const say=(t,undo)=>{U.toast={t,undo};clearTimeout(say.h);say.h=setTimeout(()=>{U.toast=null;ph.querySelector('.toast')?.remove()},4500)};
const snap=()=>JSON.stringify(F()),restore=s=>{S.farm[S.p][V()]=JSON.parse(s)};
const C=t=>F().calves.find(c=>c.tag==t),H=t=>F().herd.find(a=>a.tag==t);
let lastSnap=null;
// Moves what changed place, so that the eye can follow a calf through the gate.
const flip=(fn)=>{const was={};ph.querySelectorAll('.tags button').forEach(b=>was[b.dataset.t]=b.getBoundingClientRect());fn();if(matchMedia('(prefers-reduced-motion:reduce)').matches)return;ph.querySelectorAll('.tags button').forEach(b=>{const a=was[b.dataset.t],n=b.getBoundingClientRect();if(a&&(a.top!=n.top||a.left!=n.left))b.animate([{transform:`translate(${a.left-n.left}px,${a.top-n.top}px)`},{transform:'none'}],{duration:260,easing:'ease-out'})})};
const nextCalf=()=>{const f=F();U={at:U.at+1,moved:1,toast:U.toast};if(U.at>7){for(const c of f.calves)c.weaned=!c.stay;f.done=1;U={}}else U.typed=f.calves[U.at].kg||''};
const DO={
 back(){if(S.p==0&&F().done)return DO.unwean();if(S.p==0&&V()==1&&U.at!=null){U=U.at?{at:U.at-1,typed:F().calves[U.at-1].kg||''}:{};return draw(0)}if(S.p==1&&U.end){U={};return draw(0)}say('The Work page is not in this round');draw()},
 none(){say('The rest of this page works as it does today');draw()},shut(){U={at:U.at,j:U.j};draw()},shut2(){U.skip=null;draw()},
 toask(){U={to:1};draw()},to(e){F().to=e.v;if(V()!=1)U={};draw()},
 tick(e){const c=C(e.t);c.stay=!c.stay;draw()},kg(e){U={kg:e.t,typed:C(e.t).kg?String(C(e.t).kg):''};draw()},sex(e){const c=C(e.t);c.sex=e.v;c.asked=1;draw()},
 key(e){let t=U.typed||'';if(e.k=='del')t=t.slice(0,-1);else if(e.k=='.')t=t.includes('.')||!t?t:t+'.';else if(t=='0')t=e.k;else if(!/\.\d/.test(t)&&t.replace(/\..*/,'').length<(t.includes('.')?9:3))t+=e.k;U.typed=t;U.moved=0;draw()},
 savekg(){const c=C(U.kg);if(+U.typed)c.kg=+U.typed;else delete c.kg;U={};draw()},stayt(){const c=C(U.kg);U={};c.over=0;c.stay=1;delete c.kg;flip(draw)},
 over(e){const c=C(e.t);flip(()=>{c.over=1;c.stay=0;draw()})},all(){flip(()=>{for(const c of F().calves){c.over=1;c.stay=0}draw()})},
 wean(){lastSnap=snap();const f=F();for(const c of f.calves)c.weaned=!c.stay;f.done=1;U={};draw(0)},unwean(){const f=F();f.done=0;for(const c of f.calves)c.weaned=0;U={};draw(0)},
 go(){U={at:0,moved:1};draw(0)},wean1(){const c=F().calves[U.at];if(+U.typed)c.kg=+U.typed;else delete c.kg;c.stay=0;nextCalf();draw(0)},stay1(){const c=F().calves[U.at];c.stay=1;delete c.kg;nextCalf();draw(0)},
 how(e){F().how=e.v;draw()},go2(){const f=F();f.mark=f.mark.trim().toUpperCase();f.started=1;U={j:U.j,moved:1};draw(0)},edit(){U.edit=1;draw()},
 open(e){U={open:e.t};draw()},job(e){lastSnap=snap();H(U.open).jobs[e.j]=1;draw()},unjob(e){delete H(U.open).jobs[e.j];draw()},skip(e){U.skip={j:e.j,t:U.open||F().herd[U.at].tag};draw()},
 skipw(e){const{j,t}=U.skip;U.skip=null;U.no=0;if(S.p==1&&V()==1){U.off={...U.off,[j]:e.v}}else{lastSnap=snap();H(t).jobs[j]=e.v}U.moved=0;draw()},onj(e){delete U.off[e.j];U.moved=0;draw()},
 nexta(){const n=F().herd.find(a=>left(a).length);U=n?{open:n.tag}:{end:1};draw()},
 all2(){lastSnap=snap();const a=F().herd[U.at],o=U.off||{};for(const[j]of JOBS)if(may(a,j))a.jobs[j]=o[j]||1;const s=lastSnap,at=U.at,n=F().herd.findIndex(a=>left(a).length);U=n<0?{end:1}:{at:n,moved:1};say(`${a.tag} is saved`,()=>{restore(s);U={at,moved:1};draw(0)});if(n<0)U.toast=null;draw(0)},
 iron(e){U={j:e.j};if(!F().started&&e.j!='brand'){U.j='brand';say('Type the mark first')}draw(0)},stamp(e){if(U.no){U.skip={j:U.j,t:e.t};return draw()}lastSnap=snap();const s=lastSnap,j=U.j;H(e.t).jobs[j]=1;U.last=e.t+j;say(`${e.t} is ${did(j)}`,()=>{restore(s);U={j};draw()});draw();U.last=0},
 unjob3(e){const j=U.j,s=snap();delete H(e.t).jobs[j];say(`${e.t} is not ${did(j)}`,()=>{restore(s);U={j};draw()});draw()},no(){U.no=!U.no;draw()},
 nextj(){const k=JOBS.find(([k])=>F().herd.some(a=>may(a,k)&&!a.jobs[k]));U=k?{j:k[0]}:{end:1};draw(0)},undo2(){if(lastSnap)restore(lastSnap);U={};draw(0)},undo(){U.toast.undo()}};
ph.addEventListener('click',e=>{const b=e.target.closest('[data-do]');if(b&&!b.disabled)DO[b.dataset.do](b.dataset)});
ph.addEventListener('input',e=>{if(e.target.id=='mk'){const m=e.target.value.toUpperCase().slice(0,3);F().mark=m;const at=e.target.selectionStart;draw();const i=$('mk');i.focus();i.setSelectionRange(at,at)}});

// ---------- around the phone ----------
// What you answer stays on this phone and, when the page can, is saved with the page, so Claude can read it.
const KEY='calves',QS=[['work','Work with'],['look','Looks'],['farm','For farmers']],WHICH=['All three','Only branding'];
const P=(()=>{const n={a:[{},{}]};try{const v=JSON.parse(localStorage['stockman-'+KEY]);return v?.a?v:n}catch{return n}})();
let doc=null,busy=0,again=0,wait;
const note=t=>{$('note').textContent=t};
const line=p=>{const a=P.a[p];return `StockMan ${p?'at the crush':'weaning'}. ${QS.map(([k,w])=>`${w}: ${a[k]==null?'no pick':a[k]==3?'none':NAMES[p][a[k]]}`).join('. ')}.${p&&a.jobs!=null?` Jobs: ${WHICH[a.jobs]}.`:''}${a.why?' '+a.why:''}`};
const text=()=>line(0)+'\n'+line(1);
async function save(){try{localStorage['stockman-'+KEY]=JSON.stringify(P)}catch{}if(!doc)return note('Copy your picks to the chat when you are done.');if(busy){again=1;return}busy=1;note('Saving');
 try{await doc.set({page:'Calves, round 22',a:JSON.stringify(P.a),text:text(),at:new Date().toISOString()});note('Saved. Claude can read it.')}catch{note('Not saved with the page. Copy it to the chat instead.')}busy=0;if(again){again=0;save()}}
const answers=()=>{const a=P.a[S.p];for(const q of document.querySelectorAll('.q[data-q]'))q.lastElementChild.innerHTML=['1','2','3','None'].map((n,i)=>`<button data-a="${i}" aria-pressed="${a[q.dataset.q]===i}">${n}</button>`).join('');$('which').lastElementChild.innerHTML=WHICH.map((n,i)=>`<button data-a="${i}" aria-pressed="${a.jobs===i}">${n}</button>`).join('');$('why').value=a.why||''};
$('side').addEventListener('click',e=>{const b=e.target.closest('[data-a]');if(!b)return;const k=b.closest('.q').dataset.q||'jobs',a=P.a[S.p],v=+b.dataset.a;a[k]=a[k]===v?null:v;answers();save()});
$('why').oninput=()=>{P.a[S.p].why=$('why').value;clearTimeout(wait);wait=setTimeout(save,700)};
const part=p=>{S.p=p;U={};answers();draw(0);scrollTo({top:0,behavior:'smooth'})};
$('parts').onclick=e=>{const b=e.target.closest('[data-p]');if(b)part(+b.dataset.p)};$('other').onclick=()=>part(1-S.p);
$('vers').onclick=e=>{const b=e.target.closest('[data-ver]');if(b){S.v[S.p]=+b.dataset.ver;U={};draw(0)}};
$('goj').onclick=()=>$('side').scrollIntoView({behavior:'smooth'});
$('again').onclick=()=>{S.farm[S.p][V()]=(S.p?crushFarm:weanFarm)();U={};draw(0);scrollTo({top:0,behavior:'smooth'})};
$('copy').onclick=()=>navigator.clipboard.writeText(text()).then(()=>note('Copied. Paste it in the chat.'),()=>note(text()));
answers();draw();
if(window.claude?.use)claude.use('db').then(async db=>{if(!db)return;const d=db.doc('reviews/'+KEY);const s=await d.get().catch(()=>null);if(!s)return;doc=d;
 if(s.exists&&P.a.every(a=>!Object.keys(a).length)){try{P.a=JSON.parse(s.data().a);answers()}catch{}}else if(P.a.some(a=>Object.keys(a).length))save()}).catch(()=>{});
}
