{
const IC={back:'M20 12H5m6-7-7 7 7 7',file:'M6 3h8l4 4v14H6zM14 3v4h4M9 12h6M9 16h6',up:'m6 15 6-6 6 6',down:'m6 9 6 6 6-6'};
const ic=(n,s=24)=>`<svg width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${IC[n]}"/></svg>`;
const B=(d,cls,body,more='')=>`<button class="${cls}" data-do="${d}" ${more}>${body}</button>`;
const esc=s=>String(s).replace(/[<&"]/g,c=>({'<':'&lt;','&':'&amp;','"':'&quot;'})[c]);
const NAMES=['Headings','Two parts','Chips'];
// Every sheet: its name, what is in it, its columns and its first lines. The last one is everything on one sheet.
const SH=[['Cattle','103 cattle, 3 of them sold or died',['Tag','Colour','Kind','Breed','Born','Mother','Group','Now'],[['0017','Blue','Cow','Bonsmara','2021-09-03','0004','Group 2','In the herd'],['17','Yellow','Heifer','Angus','2025-02-11','','Group 2','In the herd'],['031','Yellow','Heifer','Bonsmara','2026-05-18','0014','Group 4','In the herd'],['204','Green','Bull','Bonsmara','2020-08-30','','Group 1','Sold 12 Dec']]],
['Weights','412 weights',['Tag','Day','kg','Since last','By'],[['0017','2026-12-21','351','+12','Anna'],['0017','2026-11-09','339','+9','Ben'],['17','2026-12-21','312.5','+18.5','Anna'],['031','2026-12-25','214','','Anna']]],
['Medicine','188 doses and treatments',['Tag','Day','Medicine','Batch','Dose','No slaughter until','By'],[['0017','2026-12-21','Sample Vaccine','007','2 ml','2027-01-11','Anna'],['17','2026-12-21','Sample LA','L22','9 ml','2027-01-04','Ben'],['204','2026-11-30','Sample Dip','','','2026-12-07','Anna']]],
['Everything else','96 births, moves, sales and more',['Tag','Day','What','More','By'],[['031','2026-12-25','Weaned','Group 1 to Group 4','Anna'],['0017','2026-12-20','Inspected','Lame, check again','Ben'],['204','2026-12-12','Sold','To Sample Buyer','Anna']]],
['One sheet','696 lines, one for each thing that happened',['Tag','Colour','Kind','Breed','Group','Day','What','kg','Medicine','Batch','Dose','No slaughter until','More','By'],[]]];
const who=t=>SH[0][3].find(r=>r[0]==t),ALL=[];
for(const s of [1,2,3])for(const r of SH[s][3]){const g=n=>{const i=SH[s][2].indexOf(n);return i<0?'':r[i]},c=who(r[0]);ALL.push([s,[r[0],c[1],c[2],c[3],c[6],g('Day'),s==1?'Weighed':s==2?'Medicine':g('What'),g('kg'),g('Medicine'),g('Batch'),g('Dose'),g('No slaughter until'),g('More'),g('By')]])}
ALL.sort((a,b)=>a[1][5]<b[1][5]?1:-1);
const fresh=()=>({cols:SH.map(s=>s[2].map((n,i)=>({i,n,on:1}))),on:[1,1,1,1],one:0,tab:0,did:{}});
const S={v:0,f:[fresh(),fresh(),fresh()]};let U={};
const F=()=>S.f[S.v],T=()=>F().one?4:F().tab,cols=()=>F().cols[T()],was=c=>SH[T()][2][c.i];
const same=()=>{const a=F(),b=fresh();return JSON.stringify([a.cols,a.on,a.one])==JSON.stringify([b.cols,b.on,b.one])};
const rowsOf=t=>t<4?SH[t][3]:ALL.filter(([s])=>F().on[s]).map(x=>x[1]);
const sum=()=>{const f=F(),L=f.one?[4]:[0,1,2,3].filter(i=>f.on[i]),out=L.reduce((n,i)=>n+f.cols[i].filter(c=>!c.on).length,0),gone=[0,1,2,3].filter(i=>!f.on[i]).map(i=>SH[i][0]);
 return [f.one?'One sheet':L.length==1?'1 sheet':`${L.length} sheets`,...(gone.length?[`without ${gone.join(' and ')}`]:[]),...(out?[`${out} column${out>1?'s':''} left out`]:[])].join(', ')+(same()?', with everything in it':'')};
const table=()=>{const cs=cols().filter(c=>c.on),v1=S.v==0;return !cs.length?'<p class="lead">No column is left.</p>':`<div class="tw" tabindex="0"><table><tr>${cs.map(c=>`<th class="${U.c==c.i&&v1?'sel2':''}">${v1?B('head','hb',`${esc(c.n)}${ic('down',15)}`,`data-c="${c.i}" aria-pressed="${U.c==c.i}"`):esc(c.n)}</th>`).join('')}</tr>${rowsOf(T()).slice(0,6).map(r=>`<tr>${cs.map(c=>`<td class="${/^[+1-9][\d.]*$/.test(r[c.i])&&/kg|Since/.test(was(c))?'n':''} ${U.c==c.i&&v1?'sel2':''}">${r[c.i]}</td>`).join('')}</tr>`).join('')}</table></div>`};
const noTag=()=>cols().find(c=>c.i==0).on?'':'<p class="sm warn">Without the tag nobody can see which animal a line is about.</p>';
const outList=()=>{const o=cols().filter(c=>!c.on);return o.length?`<div class="outs"><span>Left out</span>${o.map(c=>B('put','u',`Put ${esc(c.n)} back`,`data-c="${c.i}"`)).join('')}</div>`:''};
const tabs=()=>F().one?'':`<div class="tabs">${[0,1,2,3].map(i=>B('tab',F().on[i]?'':'gone',SH[i][0],`data-i="${i}" aria-pressed="${F().tab==i}"`)).join('')}</div>`;
const sheetLine=()=>`<div class="shl"><span>${F().one?`${[0,412,188,96].reduce((n,x,i)=>n+(F().on[i]?x:0),0)} lines, one for each thing that happened`:SH[T()][1]}</span>${F().one?'':B('sheetoff','u',F().on[T()]?'Leave this sheet out':'Put this sheet back')}</div>`;
const top=()=>`<div class="hd">${B('back','back',ic('back'),'aria-label="Back"')}<span>Take my records out</span></div><div class="dl"></div><div class="fn">${ic('file',20)}<span>Sample Farm, 25 December 2026.xlsx<small>${sum()}</small></span>${same()?'':B('reset','u','Put all back')}</div><div class="seg">${['Separate sheets','One sheet'].map((t,i)=>B('one','',t,`data-i="${i}" aria-pressed="${F().one==i}"`)).join('')}</div>`;
const page=(tool,mid='',fix='')=>`<div class="page">${top()}<div class="in xl ${!F().one&&!F().on[T()]?'off':''}" id="in">${mid}${table()}${noTag()}${tool}${sheetLine()}</div>${fix}${tabs()}<div class="foot ${fix?'low':''}">${B('save','p',F().did.save?'Save it again':'Save the Excel file')}${B('send','t','Send it to someone')}</div></div>${U.ren!=null?rename():''}`;
const rename=()=>{const c=cols().find(c=>c.i==U.ren),t=U.typed??c.n;return `<div class="veil" data-do="shut"></div><div class="sheet"><h2>What should ${esc(c.n)} be called?</h2><label class="fl">Heading in the file<input id="nm" maxlength="30" autocomplete="off" value="${esc(t)}"></label><p class="sm">Only the heading changes. What stands below it stays as it was recorded.</p>${B('named','p mt',t.trim()&&t.trim()!=c.n?`Call it ${esc(t.trim())}`:'Type another name',t.trim()&&t.trim()!=c.n?'':'disabled')}${c.n==was(c)?'':B('unname','t',`Call it ${was(c)} again`)}${B('shut','t','Cancel')}</div>`};
// 1, the headings of the table
const v1=()=>{const on=cols().filter(c=>c.on),k=on.findIndex(c=>c.i==U.c),c=on[k];return page((c?'':'<p class="hint">Tap a heading to rename it, move it or leave it out.</p>')+outList(),'',c?`<div class="tool"><header><b>${esc(c.n)}</b>${B('head','u','Close',`data-c="${c.i}"`)}</header><div>${B('ren','u','Rename',`data-c="${c.i}"`)}${k?B('mv','u','Move left',`data-c="${c.i}" data-d="-1"`):''}${k<on.length-1?B('mv','u','Move right',`data-c="${c.i}" data-d="1"`):''}${B('cut','u','Leave out',`data-c="${c.i}"`)}</div></div>`:'')};
// 2, a list in two parts, as when weaning
const pt=(t,n)=>`<div class="part"><b>${t}</b><span>${n}</span></div>`;
const v2=()=>{if(!U.list)return page(`<div class="chg">${B('list','u','Change the columns')}</div>`);const on=cols().filter(c=>c.on),off=cols().filter(c=>!c.on),ex=c=>rowsOf(T()).map(r=>r[c.i]).find(x=>x)||'';
 const r=(c,k)=>`<div class="cr" data-c="${c.i}"><span><b>${esc(c.n)}</b><small>${c.n==was(c)?`Such as ${ex(c)}`:`Was ${was(c)}`}</small></span>${c.on?`${B('ren','u','Rename',`data-c="${c.i}" aria-label="Rename ${esc(c.n)}"`)}<i class="ud">${B('mv','',ic('up',22),`data-c="${c.i}" data-d="-1" aria-label="Move ${esc(c.n)} up" ${k?'':'disabled'}`)}${B('mv','',ic('down',22),`data-c="${c.i}" data-d="1" aria-label="Move ${esc(c.n)} down" ${k<on.length-1?'':'disabled'}`)}</i>${B('cut','u','Leave out',`data-c="${c.i}" aria-label="Leave ${esc(c.n)} out"`)}`:B('put','u','Put in',`data-c="${c.i}" aria-label="Put ${esc(c.n)} in"`)}</div>`;
 return `<div class="page"><div class="hd">${B('unlist','back',ic('back'),'aria-label="Back"')}<span>Columns of ${F().one?'the sheet':SH[T()][0]}</span></div><div class="in" id="in">${pt('In the file',on.length)}${on.map(r).join('')||'<p class="lead">No column is left.</p>'}${noTag()}${pt('Left out',off.length)}${off.map(r).join('')||'<p class="lead q0">Nothing is left out</p>'}</div><div class="foot">${B('unlist','p','See the file')}</div></div>${U.ren!=null?rename():''}`};
// 3, a chip for every column
const v3=()=>page('',`<div class="chips" id="chips">${cols().map(c=>`<button class="cc" data-c="${c.i}" aria-pressed="${!!c.on}">${esc(c.n)}</button>`).join('')}</div><p class="hint">Tap a chip to leave it out or put it back. Hold it and drag to move it. Hold it still to rename it.</p>`);

// ---------- drawing ----------
const ph=document.getElementById('ph'),$=i=>document.getElementById(i);
function draw(keep=1){const at=$('in')?.scrollTop||0,x=ph.querySelector('.tw')?.scrollLeft||0,cur=document.activeElement?.id=='nm'?document.activeElement.selectionStart:null;ph.innerHTML=[v1,v2,v3][S.v]()+(U.sending?`<div class="veil" data-do="unsend"></div><div class="sheet"><h2>Send it with</h2><div class="tls">${B('sent','tl','<span>WhatsApp</span>')}${B('sent','tl','<span>Email</span>')}</div>${B('unsend','t','Cancel')}</div>`:'')+(U.toast?`<div class="toast" role="status"><span>${U.toast}</span></div>`:'');
 if($('in')&&keep)$('in').scrollTop=at;const t=ph.querySelector('.tw');if(t&&keep)t.scrollLeft=x;const s=ph.querySelector('th.sel2');if(t&&s&&U.show){U.show=0;const l=s.offsetLeft;if(l<t.scrollLeft+70||l+s.offsetWidth>t.scrollLeft+t.clientWidth)t.scrollLeft=Math.max(0,l-90)}if($('nm')){$('nm').focus({preventScroll:true});if(cur!=null)$('nm').setSelectionRange(cur,cur)}around()}
const ABOUT=['Everything happens on the file itself. Tap a heading, and what you can do with that column stands below it.','The columns stand in a list with two parts, In the file and Left out, as when you wean calves. The file shows the result.','Every column is a chip above the table. Tap, drag or hold it.'];
const TODO=['Leave the colour out of Cattle.','Put Group before Breed.','Give Kind another name.','Leave the sheet Everything else out.','See it all as one sheet.','Save the file.'];
const done=()=>{const f=F(),c=f.cols[0],at=i=>c.findIndex(x=>x.i==i),d=f.did;if(!c[at(1)].on)d.a=1;if(at(6)<at(3))d.b=1;if(c[at(2)].n!='Kind')d.c=1;if(!f.on[3])d.d=1;if(f.one)d.e=1;return[d.a,d.b,d.c,d.d,d.e,d.save]};
function around(){$('vers').innerHTML=NAMES.map((n,i)=>`<button data-ver="${i}" aria-pressed="${S.v==i}"><i class="nr">${i+1}</i>${n}</button>`).join('');$('about').textContent=ABOUT[S.v];
 const d=done();$('todo').innerHTML=TODO.map((t,i)=>`<li class="${d[i]?'ok':''}">${t}</li>`).join('');const n=d.filter(Boolean).length;$('goj').textContent=n?`${n} of ${d.length} done`:'What to try'}
const say=t=>{U.toast=t;clearTimeout(say.h);say.h=setTimeout(()=>{U.toast=null;ph.querySelector('.toast')?.remove()},3200)};
const C=i=>cols().find(c=>c.i==i);
// Moves a column past the next one that is in the file, so that one that is left out is no step.
const step=(i,d)=>{const l=cols(),a=l.findIndex(c=>c.i==i);let b=a+d;while(l[b]&&!l[b].on)b+=d;if(l[b])l.splice(b,0,...l.splice(a,1))};
const DO={
 back(){say('The profile is not in this round');draw()},one(e){F().one=+e.i;U={};draw(0)},tab(e){F().tab=+e.i;U={};draw(0)},
 reset(){const d=F().did,t=F().tab;Object.assign(F(),fresh(),{did:d,tab:t});U={};say('Everything is in the file again');draw(0)},
 sheetoff(){const f=F(),t=f.tab;if(f.on[t]&&f.on.filter(Boolean).length==1){say('One sheet has to stay');return draw()}f.on[t]=+!f.on[t];say(`${SH[t][0]} ${f.on[t]?'is in the file again':'is left out'}`);draw()},
 head(e){U.c=U.c==e.c?null:+e.c;U.show=1;draw()},ren(e){U.ren=+e.c;U.typed=null;draw();$('nm').select()},shut(){U.ren=null;draw()},
 named(){C(U.ren).n=U.typed.trim();U.ren=null;draw()},unname(){const c=C(U.ren);c.n=was(c);U.ren=null;draw()},
 mv(e){step(+e.c,+e.d);U.show=1;draw()},cut(e){const c=C(e.c);c.on=0;U.c=null;say(`${esc(c.n)} is left out`);draw()},put(e){const c=C(e.c);c.on=1;U.c=S.v?null:c.i;U.show=1;draw()},
 list(){U={list:1};draw(0)},unlist(){U={};draw(0)},
 save(){F().did.save=1;say('Saved in Downloads. StockMan remembers this file for next time');draw()},send(){U.sending=1;draw()},unsend(){U.sending=0;draw()},sent(){U.sending=0;say('Sent. Nothing really left this page');draw()}};
ph.addEventListener('click',e=>{const b=e.target.closest('[data-do]');if(b&&!b.disabled){U.toast=null;DO[b.dataset.do](b.dataset)}});
ph.addEventListener('input',e=>{if(e.target.id=='nm'){U.typed=e.target.value;draw()}});
// The chips: a tap, a hold, or a hold and a drag.
let H=null;
ph.addEventListener('pointerdown',e=>{const b=e.target.closest('.cc');if(!b)return;H={i:+b.dataset.c,x:e.clientX,y:e.clientY,t:setTimeout(()=>{if(H){H.held=1;mark()}},320)}});
const mark=()=>{for(const b of ph.querySelectorAll('.cc'))b.classList.toggle('lift',!!H?.held&&+b.dataset.c==H.i)};
addEventListener('pointermove',e=>{if(!H)return;if(!H.held){if(Math.hypot(e.clientX-H.x,e.clientY-H.y)>10){clearTimeout(H.t);H=null}return}const o=document.elementFromPoint(e.clientX,e.clientY)?.closest?.('.cc');if(!o||+o.dataset.c==H.i)return;const l=cols(),a=l.findIndex(c=>c.i==H.i),b=l.findIndex(c=>c.i==+o.dataset.c);l.splice(b,0,...l.splice(a,1));H.moved=1;draw();mark()});
addEventListener('pointerup',()=>{if(!H)return;clearTimeout(H.t);const h=H;H=null;if(h.moved)return draw();if(h.held)return DO.ren({c:h.i});const c=C(h.i);c.on=+!c.on;draw()});
addEventListener('pointercancel',()=>{if(H){clearTimeout(H.t);H=null;draw()}});
ph.addEventListener('touchmove',e=>{if(H?.held)e.preventDefault()},{passive:false});ph.addEventListener('contextmenu',e=>{if(e.target.closest('.cc'))e.preventDefault()});

// ---------- around the phone ----------
const KEY='file-control',EDIT=['Only rename a heading','Also change what stands in the file'];
const P=(()=>{try{return JSON.parse(localStorage['stockman-'+KEY])||{}}catch{return{}}})();
let doc=null,busy=0,again=0,wait;
const note=t=>{$('note').textContent=t};
const text=()=>`StockMan file. Build: ${P.pick==null?'no pick':P.pick==3?'none':NAMES[P.pick]}.${P.edit!=null?` Edit means: ${EDIT[P.edit].toLowerCase()}.`:''}${P.why?' '+P.why:''}`;
async function save(){try{localStorage['stockman-'+KEY]=JSON.stringify(P)}catch{}if(!doc)return note('Copy your pick to the chat when you are done.');if(busy){again=1;return}busy=1;note('Saving');
 try{await doc.set({page:'Control of the file, round 25',pick:P.pick??null,edit:P.edit??null,why:P.why||'',text:text(),at:new Date().toISOString()});note('Saved. Claude can read it.')}catch{note('Not saved with the page. Copy it to the chat instead.')}busy=0;if(again){again=0;save()}}
const btns=(el,l,k)=>{$(el).innerHTML=l.map((n,i)=>`<button data-k="${k}" data-a="${i}" aria-pressed="${P[k]===i}">${n}</button>`).join('')};
const answers=()=>{btns('pick',['1','2','3','None'],'pick');btns('edit',EDIT,'edit');$('why').value=P.why||''};
$('side').addEventListener('click',e=>{const b=e.target.closest('[data-a]');if(!b)return;const v=+b.dataset.a,k=b.dataset.k;P[k]=P[k]===v?null:v;answers();save()});
$('why').oninput=()=>{P.why=$('why').value;clearTimeout(wait);wait=setTimeout(save,700)};
const go=v=>{S.v=v;U={};draw(0);scrollTo({top:0,behavior:'smooth'})};
$('vers').onclick=e=>{const b=e.target.closest('[data-ver]');if(b)go(+b.dataset.ver)};
$('goj').onclick=()=>$('side').scrollIntoView({behavior:'smooth'});
$('again').onclick=()=>{S.f[S.v]=fresh();go(S.v)};
$('copy').onclick=()=>navigator.clipboard.writeText(text()).then(()=>note('Copied. Paste it in the chat.'),()=>note(text()));
answers();draw(0);
if(window.claude?.use)claude.use('db').then(async db=>{if(!db)return;const d=db.doc('reviews/'+KEY);const s=await d.get().catch(()=>null);if(!s)return;doc=d;
 if(s.exists&&P.pick==null&&P.edit==null&&!P.why){const v=s.data();P.pick=v.pick;P.edit=v.edit;P.why=v.why;answers()}else if(P.pick!=null||P.edit!=null||P.why)save()}).catch(()=>{});
}
