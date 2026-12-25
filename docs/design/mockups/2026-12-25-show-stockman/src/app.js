{
const PIC=/*PHOTOS*/;
// Everything here is invented: the farm, the cattle, the medicine and all numbers.
const TAGS=['0011','0014','17','0017','0019','0021','0027'],ROWS=[['0011',405],['0014',448],['17',318],['0017',431],['0019',433],['0021',371],['0027',391],['0034',430],['0061',356],['0104',302],['0105',338],['0106',269]];
// The three names, and how each one is said for one job. s is the short form for the top of a page.
const N=[
 {n:'Show StockMan',label:'Show the label',page:'Show a page with weights',old:'Show an old notebook',ls:'Show the label',ps:'Show a page',next:'Next time you can show the label'},
 {n:'Camera help',label:'Let the camera read the label',page:'Let the camera read a page with weights',old:'Let the camera read an old notebook',ls:'Read the label',ps:'Read a page',next:'Next time the camera can read the label'},
 {n:'Use a photo',label:'Use a photo of the label',page:'Use a photo of a page with weights',old:'Use a photo of an old notebook',ls:'Photo of the label',ps:'Photo of a page',next:'Next time you can use a photo of the label'}];
const fresh=()=>({page:'farm',done:[],did:{},hint:0});
const S={v:0,f:[fresh(),fresh(),fresh()]};let U={},NM=0;
const F=()=>S.f[S.v],nm=()=>N[NM];

const IC={back:'M20 12H5m6-7-7 7 7 7',go:'m9 5 7 7-7 7',x:'M6 6l12 12M18 6 6 18',cam:'M4 8h3.5L9 5.5h6L16.5 8H20v11H4zM12 16.5a3.200 3.200 0 1 0 0-6.400 3.200 3.200 0 0 0 0 6.400',find:'M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14M16 16l5 5',farm:'M4 11l8-6.500 8 6.500M6 10v9.500h4.500v-5h3v5H18V10',work:'M5 5h14v15H5zM9 3.500h6v3H9zM8.500 13l2.500 2.500 4.500-5',mv:'M4 12h15m-6-6 6 6-6 6',dip:'M12 4s6 6.500 6 10.500a6 6 0 0 1-12 0C6 10.500 12 4 12 4z',cnt:'M5 6h2M5 12h2M5 18h2M11 6h8M11 12h8M11 18h8',add:'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18M12 8v8M8 12h8',plus:'M12 5v14M5 12h14',wean:'M8 5v14M16 5v14M4 9h4M16 15h4',inn:'M12 4v11m-5-5 5 5 5-5M5 20h14',out:'M12 15V4m-5 5 5-5 5 5M5 20h14',vet:'M4 8h16v11H4zM9 8V5h6v3M12 11v5M9.500 13.500h5',share:'M12 15V4m-4.500 4L12 3.500 16.500 8M6 12v8h12v-8',pin:'M12 20s-6-5.500-6-10a6 6 0 0 1 12 0c0 4.500-6 10-6 10M12 12a2 2 0 1 0 0-4 2 2 0 0 0 0 4',tag:'M8 4h8l4 5v9a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V9zM12 9h.01'};
const ic=(n,s=24)=>`<svg width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${IC[n]}"/></svg>`;
const B=(d,cls,body,more='')=>`<button class="${cls}" data-do="${d}" ${more}>${body}</button>`;
const esc=s=>String(s).replace(/[<&"]/g,c=>({'<':'&lt;','&':'&amp;','"':'&quot;'})[c]);
const CO={b:['#a9cde3','#5b87a3','#173447'],y:['#f4d774','#b08f22','#4a3a05'],g:['#a9d3a0','#5c8f52','#1c3c16']};
const tag=(t,w=50)=>{const i=TAGS.indexOf(t),[f,e,n]=CO[t.length<3?'y':'bg'[i%2]];return`<svg class="tg" width="${w}" height="${w*55/60}" viewBox="0 0 60 55" aria-hidden="true"><path d="M17 2H43L58 15V49a4 4 0 0 1-4 4H6a4 4 0 0 1-4-4V15z" fill="${f}" stroke="${e}" stroke-width="1.5"/><circle cx="30" cy="10" r="3.2" fill="#fff" stroke="${e}"/><text x="30" y="37" text-anchor="middle" font-family="Roboto,sans-serif" font-weight="700" font-size="${t.length>3?19:22}" fill="${n}">${t}</text></svg>`};

// ---------- the camera, once for each version ----------
// 3: the sign at the top. On a main page without words, inside a job with the words for that job.
const topCam=(k='')=>S.v!=2?'':k?B('cam','tcw',ic('cam',22)+`<b>${nm()[k[0]+'s']}</b>`,`data-k="${k}"`):B('cam','tc',ic('cam',27),`aria-label="${nm().n}"`);
// 1 and 2: the reminder inside a job, where the typing starts.
const remind=(k,line)=>S.v==0?B('cam','u rem',ic('cam',22)+nm()[k],`data-k="${k}"`):S.v==1?B('cam','bx sm1',`${ic('cam',30)}<span><b>${nm()[k]}</b><small>${line}</small></span>`,`data-k="${k}"`):'';
const bar=()=>{const on=F().page,t=[['farm','Farm','farm'],['work','Work','work'],['herd','Herd','tag']];return`<div class="nv ${S.v?'':'n4'}">${t.map(([p,n,i])=>B('to',on==p?'on':'',ic(i,25)+n,`data-p="${p}" ${on==p?'aria-current="page"':''}`)).join('')}${S.v?'':B('cam','cm1',`<i>${ic('cam',25)}</i>${nm().n}`)}</div>`};
const hd=(t,b='',more='',line=1)=>`<div class="hd">${b?B(b,'back',ic('back'),'aria-label="Back"'):''}<span>${t}</span>${more}</div>${line?'<div class="dl"></div>':''}`;
const signs=()=>topCam()+B('none','tc',ic('find',25),'aria-label="Find a tag number"')+'<i class="me" style="--s:34px">S</i>';
const pt=(t,n='')=>`<div class="part"><b>${t}</b><span>${n}</span></div>`;

const TILES=[['Move a group','mv'],['Dip','dip'],['Count','cnt'],['Birth','add'],['Wean','wean'],['Buy cattle','inn'],['Sell cattle','out'],['Vet\'s visit','vet']];
const PAGES={
 farm:()=>hd('StockMan','',signs(),0)+`<div class="in" id="in"><div class="land"><img src="${PIC.farm}" alt="The land of the farm"><div><b>Sample Farm</b>100 cattle, 6 groups</div></div><div class="nums">${[[89,'Cows'],[5,'Heifers'],[2,'Bulls'],[2,'Steers'],[2,'Calves']].map(([n,t])=>`<div><b>${n}</b>${t}</div>`).join('')}</div>${pt('Groups and camps')}<div class="gr">${[['Group 1',11,'Ridge'],['Group 2',5,'Valley'],['Group 3',7,'River'],['Group 4',25,'Hill']].map(([g,n,c])=>B('none','',`<b>${g}</b><small>${n} cattle</small><small>${ic('pin',15)} ${c}</small>`)).join('')}</div></div>`+bar(),
 work:()=>{const d=F().done;return hd('Work','',signs())+`<div class="in" id="in"><div class="pd" style="padding-bottom:${S.v==1?10:4}px">${B('job','p','Start new session')}${S.v==1?B('cam','bx',`${ic('cam',32)}<span><b>${nm().n}</b><small>A label, a page, an animal, anything you see</small></span>`):''}</div><div class="grid g3">${TILES.map(([t,i])=>B('none','',ic(i)+t)).join('')}</div>${pt('Needs attention')}<p class="lead q0">Nothing needs attention</p>${pt('Done')}${d.map((x,i)=>B('done','rw',`${x.pic?`<img class="th" src="${PIC[x.pic]}" alt="">`:''}<span><b>${esc(x.t)}</b><small>${esc(x.s)}</small></span><em>Today</em>${ic('go',20)}`,`data-i="${i}"`)).join('')}<div class="rw"><span><b>6 groups, weigh</b><small>95 cattle</small></span><em>23 Nov</em></div></div>`+bar()},
 herd:()=>hd('Herd','',signs())+`<div class="in" id="in"><p class="lead"><b>100</b> cattle</p>${TAGS.map((t,i)=>`<div class="hrw"><i>${tag(t)}</i><span>${i%3==2?'Heifer':'Cow'}</span><span><b>Group 1</b><small>Ridge</small></span></div>`).join('')}</div>${B('add','fab',ic('plus',28),'aria-label="Add cattle"')}`+bar(),
 bottle:()=>{const f=U.f;return hd('A new bottle','close',topCam('label'))+`${f.pic?`<div class="pn2"><img src="${PIC.vaccine}" alt="Your photo of the label"></div>`:''}<div class="in" id="in"><div class="fm">${f.pic?'<p class="sm3">Read from your photo. Look if it is right.</p>':remind('label','It fills in the batch and the date')}
<label class="fl">Vaccine<input data-f="name" value="${esc(f.name)}" autocomplete="off"></label><label class="fl">Batch<input data-f="batch" id="f-batch" value="${esc(f.batch)}" autocomplete="off" maxlength="16"></label><label class="fl">Expires<input data-f="exp" id="f-exp" value="${esc(f.exp)}" autocomplete="off" maxlength="16"></label></div></div><div class="foot" id="foot">${footB()}</div>`},
 med:()=>{const f=U.f;return hd('Medicine label','close')+`<div class="pn2"><img src="${PIC.label}" alt="Your photo of the label"></div><div class="in" id="in"><div class="fm"><label class="fl">Name<input data-f="name" value="${esc(f.name)}" autocomplete="off"></label><div class="duo"><label class="fl">Dose, ml<input data-f="dose" value="1" inputmode="decimal"></label><label class="fl">For every, kg<input data-f="per" value="10" inputmode="numeric"></label></div><label class="fl">Days no slaughter<input data-f="days" id="f-days" value="${esc(f.days)}" inputmode="numeric" maxlength="3" placeholder="0" class="need"></label><small class="warn" style="margin-top:-6px">Always type this one yourself, from the label</small></div></div><div class="foot" id="foot">${footM()}</div>`},
 weigh:()=>hd('Weigh','close',topCam('page'))+`<div class="in" id="in"><div class="wg">${tag('0021',74)}<div><small>Last time 362 kg</small><b class="${U.kg?'':'no'}">${U.kg||'0.0'}<u>kg</u></b></div></div>${S.v==2?'':`<div class="rmw">${remind('page','For weights that are on paper already')}</div>`}</div><div class="pad">${['1','2','3','4','5','6','7','8','9',',','0','⌫'].map(k=>B('key','',k,`data-k="${k}" ${k=='⌫'?'aria-label="Remove the last"':''}`)).join('')}</div><div class="foot">${B('kgok','p',U.kg?`Save ${U.kg} kg`:'Save weight',U.kg?'':'disabled')}</div>`,
 page:()=>hd(U.old?'Old weights':'Page with weights','close')+`<div class="pn2"><img src="${PIC.page}" alt="Your photo of the page"></div><div class="in" id="in"><div class="kd2"><span>Weighed on <b>20 Dec 2026</b></span></div>${ROWS.map(([t,k])=>`<div class="wr2"><b>${t}</b><i>${k} kg</i></div>`).join('')}</div><div class="foot">${B('savep','p','Save 12 weights')}</div>`,
 keep:()=>{const f=U.f;return hd('Keep this photo','close')+`<div class="in" id="in"><img class="kp" src="${PIC[f.pic]}" alt="Your photo"><div class="fm"><div class="fd"><p>What is it about?</p><div class="chs">${[['animal','An animal'],['camp','A camp'],['farm','The farm']].map(([k,t])=>B('about','',t,`data-k="${k}" aria-pressed="${f.about==k}"`)).join('')}</div></div>${f.about=='animal'?`<div class="tgs2">${TAGS.slice(0,6).map(t=>B('which','',tag(t,54),`data-t="${t}" aria-label="${t}" aria-pressed="${f.t==t}"`)).join('')}</div>`:f.about=='camp'?`<div class="chs">${['Ridge','Valley','River'].map(t=>B('which','',t,`data-t="${t}" aria-pressed="${f.t==t}"`)).join('')}</div>`:''}<label class="fl">In your words<input data-f="note" value="${esc(f.note)}" maxlength="80" autocomplete="off"></label>${f.about=='animal'?'<p class="sm3">StockMan does not say what is wrong with an animal. Your vet can look at this photo.</p>':''}${B('send','u rem',ic('share',22)+'Send it to someone')}</div></div><div class="foot">${B('savek','p',keepWord(),f.about&&(f.about=='farm'||f.t)?'':'disabled')}</div>`}
};
const keepWord=()=>{const f=U.f;return!f.about?'Choose what it is about':f.about=='farm'?'Keep it with the farm':f.t?`Keep it with ${f.t}`:f.about=='animal'?'Choose the animal':'Choose the camp'};
const footB=()=>{const f=U.f,w=!f.batch.trim()?'Enter the batch':!f.exp.trim()?'Enter the date':'';return B('saveb','p',w||'Use this bottle',w?'disabled':'')};
const footM=()=>B('savem','p',U.f.days?`Save ${esc(U.f.name)}`:'Type the days no slaughter',U.f.days?'':'disabled');

// ---------- the camera itself, the same in every version ----------
const SEE={label:'Medicine label',vaccine:'Vaccine label',page:'Page with weights',animal:'An animal',gate:'A broken gate'};
const cam=()=>{const k=U.cam.k,see=U.cam.see,l=k=='label'?['vaccine']:k?['page']:['label','page','animal','gate'];
 return`<div class="cv"><img class="vw" src="${PIC[see]}" alt="What the camera sees: ${SEE[see].toLowerCase()}"><div class="ct1">${B('shutcam','x',ic('x'),'aria-label="Close the camera"')}<b>${k?nm()[k]:nm().n}</b></div>
${k?'':`<div class="cw"><span>Point at anything you see. StockMan fills it in or keeps it</span>${B('what','','What can it do?')}</div>`}
<div class="cb">${l.length>1?`<p>To try, point the camera at:</p><div class="see">${l.map(x=>B('see','',`<img src="${PIC[x]}" alt="">${SEE[x]}`,`data-k="${x}" aria-pressed="${see==x}"`)).join('')}</div>`:''}<div class="sh1">${B('phone','','From this phone')}${B('snap','snap','','aria-label="Take the photo"')}<span></span></div></div></div>`};
const sheet=(h,b,more='')=>`<div class="veil" data-do="shut"></div><div class="sheet"><h2 class="${more?'hx':''}"><span>${h}</span>${more}</h2>${b}</div>`;
const it=(p,t,s)=>`<div class="li"><img src="${PIC[p]}" alt=""><span><b>${t}</b><small>${s}</small></span></div>`;
const SHEETS={
 job:()=>sheet('What work?',`<div class="chs">${B('jb','','Vaccinate','data-k="bottle"')}${B('jb','','Weigh','data-k="weigh"')}${B('none','','Treat')}${B('none','','Deworm')}</div>${B('shut','t mt','Cancel')}`),
 add:()=>sheet('Add cattle',`${B('none','pk','<b>Type the tags</b>')}${B('none','pk','<b>From an Excel list</b>')}${B('none','pk','<b>A birth or a purchase</b>')}<div class="old"><p>Weights of earlier years on paper?</p>${S.v==2?B('cam','tcw',ic('cam',22)+`<b>${nm().old}</b>`,'data-k="old"'):remind('old','It reads the weights, one page at a time')}</div>${B('shut','t','Cancel')}`),
 what:()=>sheet('What can it do?',`<h3>It fills in for you</h3>${it('vaccine','A label','Vaccine, dip or medicine')}${it('page','A page with weights','Of today, or from an old notebook')}<h3>It keeps for you</h3>${it('animal','Anything else you see','An animal, a fence, a plant. With your words, and ready to send to your vet or someone else')}${B('shut','p mt','Back to the camera')}`),
 done:()=>{const x=F().done[U.i];return sheet(esc(x.t),`${x.pic?`<img class="kp r" src="${PIC[x.pic]}" alt="The photo">`:''}<p class="say">${esc(x.s)}.</p>${B('shut','t','Close')}`)}
};
const ph=document.getElementById('ph'),$=i=>document.getElementById(i);
function draw(keep=1){const y=$('in')?.scrollTop||0;ph.innerHTML=`<div class="page">${PAGES[F().page]()}</div>`+(U.cam?cam():'')+(U.sh?SHEETS[U.sh]():'')+(U.busy?`<div class="cv bz"><img class="vw" src="${PIC[U.busy]}" alt=""><i></i><b>Looking at your photo</b></div>`:'')+(U.toast?`<div class="toast ${/farm|work|herd/.test(F().page)&&!U.cam?'up':''}" role="status"><span>${U.toast}</span></div>`:'');if(keep&&$('in'))$('in').scrollTop=y;around()}
const NAMES=['In the bar','On Work','At the top'];
const ABOUT=['The camera stands in the bar at the bottom, so it is there on every main page. Inside a job, small words stand where the typing starts.','One wide button on the Work page, with a line that says what it is good for. Inside a job, the same button stands above the form.','A camera sign at the top of every page. Inside a job it gets words for that job, always in the same corner.'];
const TODO=['Find the camera and show it the medicine label.','Show it an animal or the broken gate, and keep the photo.','Look at what it can do.','Start a session, choose Vaccinate, and let a photo fill in the bottle.','Start a session, choose Weigh, and bring in weights from paper.','On Herd, tap the plus and bring in an old notebook.'];
const did=()=>['a','b','c','d','e','f'].map(k=>F().did[k]);
function around(){$('vers').innerHTML=NAMES.map((n,i)=>`<button data-ver="${i}" aria-pressed="${S.v==i}"><i class="nr">${i+1}</i>${n}</button>`).join('');$('nms').innerHTML=N.map((n,i)=>`<button data-nm="${i}" aria-pressed="${NM==i}">${n.n}</button>`).join('');$('about').textContent=ABOUT[S.v];
 const d=did(),n=d.filter(Boolean).length;$('todo').innerHTML=TODO.map((t,i)=>`<li class="${d[i]?'ok':''}">${t}</li>`).join('');$('goj').textContent=n?`${n} of ${d.length} done`:'What to try'}
const say=(t,ms=3400)=>{U.toast=t;clearTimeout(say.h);say.h=setTimeout(()=>{U.toast=null;ph.querySelector('.toast')?.remove()},ms)};
const go=(p,t,ms)=>{F().page=p;U={};if(t)say(t,ms);draw(0)};
const done=(t,s,pic)=>F().done.unshift({t,s,pic});
const vac=(o={})=>({name:'Voorbeeld Vac',batch:'',exp:'',...o});
const DO={
 none(){say('Not in this round');draw()},to(e){go(e.p)},shut(){const c=U.cam,i=U.f;U={cam:c,f:i,old:U.old,toast:U.toast};draw()},
 job(){U.sh='job';draw()},add(){U.sh='add';draw()},jb(e){F().page=e.k;U=e.k=='bottle'?{f:vac()}:{};draw(0)},
 close(){go(F().page=='bottle'||F().page=='weigh'?'work':U.from||'work')},
 cam(e){const k=e.k||'';U.sh=null;U.cam={k,see:k=='label'?'vaccine':k?'page':'animal'};draw()},shutcam(){U.cam=null;draw()},see(e){U.cam.see=e.k;draw()},what(){U.sh='what';F().did.c=1;draw()},phone(){say('Here you choose a photo that is on the phone');draw()},
 snap(){const{see,k}=U.cam,from=F().page;U.cam=null;U.busy=see;draw();setTimeout(()=>{if(U.busy!=see)return;U.busy=null;
  if(k=='label'){U.f=vac({batch:'VV2093',exp:'November 2027',pic:1});F().did.d=1}
  else if(see=='label'){U={from,f:{name:'Voorbeeld LA',days:''}};F().page='med'}
  else if(see=='page'){U={from,old:k=='old',k};F().page='page'}
  else{U={from,f:{pic:see,about:'',t:'',note:''}};F().page='keep'}draw(0)},900)},
 about(e){U.f.about=e.k;U.f.t='';draw()},which(e){U.f.t=e.t;draw()},send(){say('Here the phone\'s own list opens, such as WhatsApp');draw()},
 key(e){let b=U.kg||'';b=e.k=='⌫'?b.slice(0,-1):e.k==','?(b&&!b.includes(',')?b+',':b):b.replace(',','').length<4?b+e.k:b;U.kg=b;draw()},kgok(){done('Weighed 1 animal',`0021, ${U.kg} kg`);go('work','Weight saved')},
 saveb(){const typed=!U.f.pic;done('Bottle ready to vaccinate',`Voorbeeld Vac, batch ${U.f.batch}`,typed?'':'vaccine');const h=typed&&!F().hint;if(h)F().hint=1;go('work',h?`The bottle is saved. ${nm().next}.`:'The bottle is saved',h?6500:3400)},
 savem(){done(`${U.f.name} added`,'To Medicine, from a photo','label');F().did.a=1;go('work',`${esc(U.f.name)} is in Medicine`)},
 savep(){done('Weighed 12 cattle',U.old?'From an old notebook':'From a page','page');if(U.k=='old')F().did.f=1;else if(U.k=='page')F().did.e=1;go(U.k=='old'?'herd':'work','12 weights saved')},
 savek(){const f=U.f,w=f.about=='farm'?'the farm':f.t;done(f.note||`Photo of ${w}`,`Kept with ${w}`,f.pic);F().did.b=1;go('work',`The photo is kept with ${esc(w)}`)},done(e){U.sh='done';U.i=+e.i;draw()}};
ph.addEventListener('click',e=>{const b=e.target.closest('[data-do]');if(b&&!b.disabled){U.toast=null;ph.querySelector('.toast')?.remove();DO[b.dataset.do](b.dataset,e)}});
ph.addEventListener('input',e=>{const k=e.target.dataset.f;if(!k||!U.f)return;U.f[k]=k=='days'?e.target.value.replace(/\D/g,''):e.target.value;if(k=='days'){e.target.value=U.f.days;e.target.classList.toggle('need',!U.f.days);$('foot').innerHTML=footM()}else if(F().page=='bottle')$('foot').innerHTML=footB()});

// ---------- around the phone ----------
const KEY='show-stockman',P=(()=>{try{return JSON.parse(localStorage['stockman-'+KEY])||{}}catch{return{}}})();
let doc=null,busy=0,again=0,wait;
const note=t=>{$('note').textContent=t},of=(l,i)=>i==null?'no pick':i==3?'none':l[i],nl=N.map(n=>n.n);
const text=()=>`StockMan camera. Place for farmers: ${of(NAMES,P.pick)}. My own favourite: ${of(NAMES,P.mine)}. Name: ${of(nl,P.name)}.${P.why?' '+P.why:''}`;
const tried=()=>{const v=S.v,o=NAMES.map((n,i)=>{S.v=i;return`${n}: ${did().map((d,j)=>d?j+1:'').filter(Boolean).join(' ')||'-'}`});S.v=v;return o.join('; ')};
async function save(){try{localStorage['stockman-'+KEY]=JSON.stringify(P)}catch{}if(!doc)return note('Copy your pick to the chat when you are done.');if(busy){again=1;return}busy=1;note('Saving');
 try{await doc.set({page:'Camera, round 29',pick:P.pick??null,mine:P.mine??null,name:P.name??null,why:P.why||'',text:text(),tried:tried(),at:new Date().toISOString()});note('Saved. Claude can read it.')}catch{note('Not saved with the page. Copy it to the chat instead.')}busy=0;if(again){again=0;save()}}
const btns=(k,l)=>{$(k).innerHTML=l.map((n,i)=>`<button data-k="${k}" data-a="${i}" aria-pressed="${P[k]===i}">${n}</button>`).join('')};
const answers=()=>{btns('pick',['1','2','3','None']);btns('mine',['1','2','3','None']);btns('name',[...nl,'None']);$('why').value=P.why||''};
$('side').addEventListener('click',e=>{const b=e.target.closest('[data-a]');if(!b)return;const v=+b.dataset.a,k=b.dataset.k;P[k]=P[k]===v?null:v;if(k=='name'&&v<3){NM=v;draw()}answers();save()});
$('why').oninput=()=>{P.why=$('why').value;clearTimeout(wait);wait=setTimeout(save,700)};
$('vers').onclick=e=>{const b=e.target.closest('[data-ver]');if(b){const p=F().page;S.v=+b.dataset.ver;F().page=/farm|work|herd/.test(p)?p:'work';U={};draw(0)}};
$('nms').onclick=e=>{const b=e.target.closest('[data-nm]');if(b){NM=+b.dataset.nm;draw()}};
$('goj').onclick=()=>$('side').scrollIntoView({behavior:'smooth'});
$('again').onclick=()=>{S.f[S.v]=fresh();U={};draw(0);scrollTo({top:0,behavior:'smooth'})};
$('copy').onclick=()=>navigator.clipboard.writeText(text()).then(()=>note('Copied. Paste it in the chat.'),()=>note(text()));
answers();draw(0);
if(window.claude?.use)claude.use('db').then(async db=>{if(!db)return;const d=db.doc('reviews/'+KEY);const s=await d.get().catch(()=>null);if(!s)return;doc=d;
 const has=P.pick!=null||P.mine!=null||P.name!=null||P.why;if(s.exists&&!has){const v=s.data();for(const k of['pick','mine','name','why'])P[k]=v[k];answers()}else if(has)save()}).catch(()=>{});
}
