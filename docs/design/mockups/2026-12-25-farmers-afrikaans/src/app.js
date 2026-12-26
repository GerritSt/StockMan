const $=i=>document.getElementById(i),D=JSON.parse($('data').textContent);
const esc=s=>String(s).replace(/[&<>"']/g,c=>'&#'+c.charCodeAt()+';');
const KEY='stockman-plaaswoorde-1';
// A: what this person answered. Each answer has v (the word) and t (when), so two devices can be joined.
let A={};try{A=JSON.parse(localStorage[KEY])||{}}catch{}
const ALL={};for(const p of D.parts)for(const w of p.words)ALL[w.id]=w;for(const w of D.sure)ALL[w.id]=w;const LINES=D.med.flatMap(p=>p.lines);for(const l of LINES)ALL['m-'+l.id]=l;
const val=i=>A[i]?.v,W=i=>val(i)||ALL[i].word;
const set=(i,v)=>{A[i]={v,t:Date.now()};count();save()};

// ---------- the list ----------
const chip=(id,v,cls='')=>`<button data-id="${id}" data-v="${esc(v)}" class="${cls}" aria-pressed="${val(id)===v}">${esc(v)}</button>`;
const isOwn=w=>val(w.id)!=null&&![w.word,...w.other||[]].includes(val(w.id));
const open={};
const row=w=>{const own=isOwn(w)||open[w.id];return `<div class="w" id="w-${w.id}"><div class="en"><span lang="en">${esc(w.en)}</span>${w.sure===0?'<i>Nog onseker</i>':''}</div><div class="ch" role="group" aria-label="${esc(w.en)}">${[w.word,...w.other||[]].map(v=>chip(w.id,v)).join('')}<button class="own" data-own="${w.id}" aria-pressed="${!!own}">Ons sê iets anders</button></div>${own?`<input id="i-${w.id}" data-in="${w.id}" maxlength="60" autocomplete="off" aria-label="Ons sê, vir ${esc(w.en)}" placeholder="Ons sê …" value="${esc(isOwn(w)?val(w.id):'')}">`:''}${w.note?`<p class="no">${esc(w.note)}</p>`:''}${w.src?`<p class="src">Gesien by: ${esc(w.src)}</p>`:''}</div>`};
const line=l=>{const id='m-'+l.id,own=open[id]||val(id)!=null&&val(id)!==l.word;return `<div class="w m" id="w-${id}"><div><span class="en" lang="en">${esc(l.en)}</span><p class="big">${esc(l.word)}</p>${l.note?`<p class="no">${esc(l.note)}</p>`:''}</div><button class="u" data-own="${id}" aria-expanded="${!!own}" aria-label="Sê dit anders: ${esc(l.word)}">Sê anders</button>${own?`<textarea id="i-${id}" data-in="${id}" rows="2" maxlength="300" aria-label="Sê dit so">${esc(own&&val(id)&&val(id)!==l.word?val(id):l.word)}</textarea>`:''}</div>`};
const rest=k=>`<button class="u" data-rest="${k}">Die ander in hierdie deel is reg</button>`;
function list(){$('list').innerHTML=D.parts.map((p,k)=>`<section id="p-${k}"><h2>${esc(p.name)}</h2>${p.words.map(row).join('')}${rest(k)}</section>`).join('')
 +`<section><h2>Hierdie is seker reg</h2><details id="sure"><summary>Kyk na ${D.sure.length} woorde soos koei, kamp en speen</summary>${D.sure.map(row).join('')}</details></section>`;
 $('med').innerHTML=D.med.map((p,k)=>`<section><h2>${esc(p.name)}</h2>${k?'':'<p class="no">Hierdie sê iets wat nie in die 8 sinne gestaan het nie.</p>'}${p.lines.map(line).join('')}</section>`).join('')}
const redo=id=>{const el=$('w-'+id),l=id.startsWith('m-');el.outerHTML=l?line(ALL[id]):row(ALL[id])};
const need=D.parts.flatMap(p=>p.words.map(w=>w.id));
const count=()=>{const n=need.filter(i=>val(i)).length;$('count').textContent=n==need.length?'Alles beantwoord':`${n} van ${need.length}`};
const tapped=e=>{const b=e.target.closest('button');if(!b)return;const d=b.dataset;
 if(d.rest){for(const w of D.parts[d.rest].words)if(!val(w.id)&&!open[w.id]){A[w.id]={v:w.word,t:Date.now()};redo(w.id)}count();return save()}
 if(d.own){if(d.own.startsWith('m-')&&$('i-'+d.own)){delete open[d.own];set(d.own,null);redo(d.own);return}open[d.own]=1;redo(d.own);$('i-'+d.own).focus();return}
 if(d.id){delete open[d.id];set(d.id,val(d.id)===d.v?null:d.v);redo(d.id);$('w-'+d.id).querySelector(`[data-v]`)?.focus({preventScroll:true})}};
const typed=e=>{const id=e.target.dataset.in;if(!id)return;const v=e.target.value.trim();set(id,v||null);for(const b of $('w-'+id).querySelectorAll('[data-v]'))b.setAttribute('aria-pressed',b.dataset.v===v)};
for(const i of ['list','med']){$(i).addEventListener('click',tapped);$(i).addEventListener('input',typed)}

// ---------- the screens ----------
const TAG={blue:['#BFD6E4','#7FA6BC','#17303F'],yellow:['#F6DA7C','#CFA93A','#40300A']};
const tag=(t,c,w=52)=>{const[f,e,n]=TAG[c];return `<svg width="${w}" height="${w*55/60}" viewBox="0 0 60 55" style="flex:none" role="img" aria-label="${t}"><path d="M17 2H43L58 15V49a4 4 0 0 1-4 4H6a4 4 0 0 1-4-4V15z" fill="${f}" stroke="${e}" stroke-width="1.5"/><circle cx="30" cy="10" r="3.2" fill="#fff" stroke="${e}"/><text x="30" y="37" text-anchor="middle" font-family="Roboto,sans-serif" font-weight="700" font-size="20" fill="${n}">${t}</text></svg>`};
const low=s=>s?s[0].toLowerCase()+s.slice(1):s;
function shots(){
 const S=(id,t=W(id))=>`<span data-w="${id}">${esc(t)}</span>`,s=id=>S(id,low(W(id))),L=id=>S('m-'+id);
 const kg=n=>/,/.test(W('comma'))?String(n).replace('.',','):String(n);
 const trop=W('group').replace(/\s*\d+$/,''),T=n=>S('group',`${trop} ${n}`),t1=S('group',low(trop));
 const list=[
 {name:'Die werkblad',q:'work',af:{h:'Werk',go:`Gaan aan met ${T(2)}, 3 van 14 klaar`,ti:[`${S('move')} ’n ${t1}`,S('dip'),S('count'),S('birth'),S('wean'),'Koop beeste','Verkoop beeste','Veearts se besoek'],at:S('attention'),a:[[S('missing'),'Sedert vandag'],[S('lame'),'Kyk vandag weer']],dn:'Klaar',d:['Vandag',`0011 ${s('sold')}`,'Aan Sample Auction','Anna, 12:02'],n:[S('farm'),'Werk',S('herd')]},
  en:{h:'Work',go:'Continue Group 2, 3 of 14 done',ti:['Move a group','Dip','Count','Birth','Wean','Buy cattle','Sell cattle','Vet’s visit'],at:'Needs attention',a:[['Missing','Since today'],['Lame','Check today']],dn:'Done',d:['Today','0011 sold','To Sample Auction','Anna, 12:02'],n:['Farm','Work','Herd']},
  draw:x=>`<div class="hd">${x.h}<em>A</em></div><div class="p">${x.go}</div><div class="ti">${x.ti.map(t=>`<div><span>${t}</span></div>`).join('')}</div><div class="sec">${x.at}<b>2</b></div>${x.a.map((a,i)=>`<div class="r">${tag(['0023','0031'][i],['blue','yellow'][i])}<div><b>${a[0]}</b><small>${a[1]}</small></div></div>`).join('')}<div class="sec">${x.dn}</div><div class="r"><span>${x.d[0]}</span><div><b>${x.d[1]}</b><small>${x.d[2]}</small><small>${x.d[3]}</small></div></div><div class="nv"><span>${x.n[0]}</span><span class="o">${x.n[1]}</span><span>${x.n[2]}</span></div>`},
 {name:'Een dier by die drukgang',q:'crush',af:{k:'Bonsmara-koei',al:`17 is ook in die ${s('herd')}`,j:'3 take om te doen',w:S('weight'),kg:S('comma',kg(348.5)),b:'312 kg op 12 Nov',sk:S('skip'),pr:S('pregcheck'),c:[S('pregnant'),S('empty'),'Onseker'],v:S('vaccine'),g:'Gee vir 0017',sv:`${S('save')} ${kg(348.5)} kg vir 0017`,su:s('pregnant')},
  en:{k:'Bonsmara cow',al:'17 is also in the herd',j:'3 jobs to do',w:'Weight',kg:'348.5',b:'312 kg on 12 Nov',sk:'Skip',pr:'Pregnancy',c:['Pregnant','Not pregnant','Unsure'],v:'Vaccine',g:'Give to 0017',sv:'Save 348.5 kg for 0017',su:'pregnant'},
  draw:x=>`<div class="tp">${tag('0017','blue',66)}<div><b>${x.k}</b><small class="wn">${x.al}</small><small>${x.j}</small></div></div><div class="jb" style="background:#f0f5e6"><div>${x.w}<u>${x.sk}</u></div><div><p class="kg">${x.kg} <small>kg</small></p><small style="color:var(--q)">${x.b}</small></div></div><div class="jb"><div>${x.pr}<u>${x.sk}</u></div><div class="cs"><span class="o">${x.c[0]}</span><span>${x.c[1]}</span><span>${x.c[2]}</span></div></div><div class="jb"><div>${x.v}<u>${x.sk}</u></div><div class="bx"><i></i><span>${x.g}</span></div></div><div class="p">${x.sv}<small>${x.su}</small></div>`},
 {name:'Die laaste kyk voor ’n dosis',q:'dose',af:{h:`${S('vaccine')} vir 0017 gegee?`,k:'Bonsmara-koei',al:`17 is ook in die ${s('herd')}`,l:[[S('vaccine'),'Sample Vaccine'],[S('dose'),'1 ml vir elke 50 kg'],[S('batch'),'007'],[S('expires'),'Mei 2027'],['Mag nie geslag word nie',`tot en met 7 Jan`],['Gegee','7 ml']],g:`7 ml vir ${kg(348.5)} kg, vandag geweeg`,y:L('yes-vaccine-given'),n:'Nog nie'},
  en:{h:'Vaccine given to 0017?',k:'Bonsmara cow',al:'17 is also in the herd',l:[['Vaccine','Sample Vaccine'],['Dose','1 ml for every 50 kg'],['Batch','007'],['Expires','May 2027'],['No slaughter','up to and including 7 Jan'],['Dose given','7 ml']],g:'7 ml for 348.5 kg, weighed today',y:'Yes, vaccine given',n:'Not yet'},
  draw:x=>`<h3>${x.h}</h3><div class="tp" style="padding:8px 16px">${tag('0017','blue',66)}<div><b>${x.k}</b><small class="wn">${x.al}</small></div></div>${x.l.map(r=>`<div class="li"><span>${r[0]}</span><b>${r[1]}</b></div>`).join('')}<p style="color:var(--q);font-size:14.5px;padding:10px 16px 0">${x.g}</p><div class="p">${x.y}</div><div class="t">${x.n}</div>`}];
 const HEAR=['Ja','Amper','Nee'];
 $('shots').innerHTML=list.map(o=>`<section><h2>${o.name}</h2><div class="sw ${lang}"><div class="lang"><button data-lang="af" aria-pressed="${lang=='af'}">Afrikaans</button><button data-lang="en" aria-pressed="${lang=='en'}">Engels</button></div><div class="pair" style="margin-top:14px"><figure class="af-s"><figcaption>Afrikaans</figcaption><div class="ph">${o.draw(o.af)}</div></figure><figure class="en-s" lang="en"><figcaption>Engels</figcaption><div class="ph">${o.draw(o.en)}</div></figure></div></div>
 <label id="q-${o.q}">Klink dit soos julle praat?</label><div class="ch" role="group" aria-labelledby="q-${o.q}">${HEAR.map(v=>`<button data-hear="${o.q}" data-v="${v}" aria-pressed="${val('s-'+o.q)===v}">${v}</button>`).join('')}</div><label for="t-${o.q}">Wat klink verkeerd?</label><textarea id="t-${o.q}" data-say="${o.q}" rows="2" maxlength="600">${esc(val('st-'+o.q)||'')}</textarea></section>`).join('')}
let lang='af';
$('shots').addEventListener('click',e=>{const w=e.target.closest('[data-w]'),b=e.target.closest('button');
 if(w)return jump(w.dataset.w);
 if(b?.dataset.lang){lang=b.dataset.lang;for(const s of document.querySelectorAll('.sw')){s.className='sw '+lang;for(const x of s.querySelectorAll('[data-lang]'))x.setAttribute('aria-pressed',x.dataset.lang==lang)}}
 if(b?.dataset.hear){const i='s-'+b.dataset.hear,v=b.dataset.v;set(i,val(i)===v?null:v);for(const x of b.parentNode.children)x.setAttribute('aria-pressed',val(i)===x.dataset.v)}});
$('shots').addEventListener('input',e=>{const i=e.target.dataset.say;if(i)set('st-'+i,e.target.value.trim()||null)});
let at={words:0,medicine:0,screens:0},now='words';
function tab(to){at[now]=scrollY;now=to;if(to=='screens')shots();$('count').hidden=to!='words';for(const m of ['words','medicine','screens'])$(m).hidden=m!=to;for(const b of document.querySelectorAll('.bar [data-tab]'))b.setAttribute('aria-pressed',b.dataset.tab==to);scrollTo(0,at[to])}
addEventListener('click',e=>{const b=e.target.closest('[data-tab]');if(b&&b.dataset.tab!=now)tab(b.dataset.tab)});
function jump(id){tab(id.startsWith('m-')?'medicine':'words');if(D.sure.some(w=>w.id==id))$('sure').open=true;const el=$('w-'+id);el.scrollIntoView({block:'center'});el.classList.add('hit');setTimeout(()=>el.classList.remove('hit'),1700)}

// ---------- saving and sending ----------
const say=t=>{$('note').textContent=t;$('note2').textContent=t;$('note3').textContent=t};
function text(){const out=['StockMan se plaaswoorde'];if(val('where'))out.push('Naby '+val('where'));let same=0;
 for(const i of Object.keys(ALL)){const v=val(i);if(!v)continue;v===ALL[i].word?same++:out.push(`${ALL[i].en}: ${v}`)}
 out.push(`${same} van die voorstelle is reg`);for(const [q,n] of [['work','Werkblad'],['crush','Drukgang'],['dose','Dosis']]){const a=[val('s-'+q),val('st-'+q)].filter(Boolean);if(a.length)out.push(`${n} klink reg? ${a.join('. ')}`)}
 const left=need.filter(i=>!val(i)).length;if(left)out.push(`${left} nog nie beantwoord nie`);if(val('more'))out.push('Nog iets: '+val('more'));return out.join('\n')}
let doc=null,busy=0,again=0,wait;
const here=()=>{try{localStorage[KEY]=JSON.stringify(A);return true}catch{return false}};
function save(){const kept=here();clearTimeout(wait);if(!doc)return say(kept?'Jou antwoorde bly op hierdie foon. Kopieer hulle en plak dit in WhatsApp.':'Kopieer jou antwoorde voor jy die bladsy toemaak.');wait=setTimeout(send,700)}
async function send(){if(busy){again=1;return}busy=1;say('Stoor nou');try{await doc.set({page:'plaaswoorde-1',a:A,text:text(),at:new Date().toISOString()});say('Gestoor.')}catch{say('Nie gestoor nie. Kopieer jou antwoorde hieronder.')}busy=0;if(again){again=0;send()}}
const join=B=>{let n=0;for(const i in B)if(B[i]&&(!A[i]||(B[i].t||0)>(A[i].t||0))){A[i]={v:B[i].v,t:B[i].t};n++}return n};
const fields=()=>{for(const i of ['more','where'])if(document.activeElement!==$(i))$(i).value=val(i)||''};
for(const i of ['more','where'])$(i).addEventListener('input',()=>set(i,$(i).value.trim()||null));
$('copy').onclick=()=>{const t=text(),show=()=>{$('out').hidden=false;$('out').value=t;$('out').focus();$('out').select();say('Hou jou vinger op die teks en kies kopieer.')};if(!navigator.clipboard)return show();navigator.clipboard.writeText(t).then(()=>say('Gekopieer. Plak dit nou in WhatsApp.'),show)};
const all=()=>{list();fields();count();if(now=='screens')shots()};
all();
if(location.hash=='#medisyne')tab('medicine');
self.claude?.hot?.snapshot?.(()=>({A,now}));self.claude?.hot?.ready?.(d=>{if(d?.A&&join(d.A))all();if(d?.now&&d.now!='words')tab(d.now)});
if(self.claude?.use)(async()=>{const db=await claude.use('db'),user=db&&await claude.use('user');if(!db||!user)return;const me=await user.id();if(!me)return;const d=db.doc('woorde/'+me),s=await d.get();if(s.exists&&join(s.data().a||{}))all();doc=d;here();if(Object.keys(A).length)send()})().catch(()=>{});
