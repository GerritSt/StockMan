{
const PIC=/*PHOTOS*/;
// Everything here is invented: the farm, the cattle, the medicine and all numbers.
const TAGS=['0011','0014','17','0017','0019','0021','0027'],ROWS=[['0011',405],['0014',448],['17',318],['0017',431],['0019',433],['0021',371],['0027',391],['0034',430],['0061',356],['0104',302],['0105',338],['0106',269]];
const fresh=()=>({page:'farm',photos:[],did:{},used:{},open:0});
const S={v:0,f:[fresh(),fresh(),fresh()]};let U={},SEES='label';
const F=()=>S.f[S.v];
const IC={back:'M20 12H5m6-7-7 7 7 7',go:'m9 5 7 7-7 7',x:'M6 6l12 12M18 6 6 18',cam:'M4 8h3.5L9 5.5h6L16.5 8H20v11H4zM12 16.5a3.200 3.200 0 1 0 0-6.400 3.200 3.200 0 0 0 0 6.400',find:'M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14M16 16l5 5',farm:'M4 11l8-6.500 8 6.500M6 10v9.500h4.500v-5h3v5H18V10',work:'M5 5h14v15H5zM9 3.500h6v3H9zM8.500 13l2.500 2.500 4.500-5',mv:'M4 12h15m-6-6 6 6-6 6',dip:'M12 4s6 6.500 6 10.500a6 6 0 0 1-12 0C6 10.500 12 4 12 4z',cnt:'M5 6h2M5 12h2M5 18h2M11 6h8M11 12h8M11 18h8',add:'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18M12 8v8M8 12h8',plus:'M12 5v14M5 12h14',wean:'M8 5v14M16 5v14M4 9h4M16 15h4',inn:'M12 4v11m-5-5 5 5 5-5M5 20h14',out:'M12 15V4m-5 5 5-5 5 5M5 20h14',vet:'M4 8h16v11H4zM9 8V5h6v3M12 11v5M9.500 13.500h5',share:'M12 15V4m-4.500 4L12 3.500 16.500 8M6 12v8h12v-8',pin:'M12 20s-6-5.500-6-10a6 6 0 0 1 12 0c0 4.500-6 10-6 10M12 12a2 2 0 1 0 0-4 2 2 0 0 0 0 4',tag:'M8 4h8l4 5v9a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V9zM12 9h.01'};
const ic=(n,s=24)=>`<svg width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${IC[n]}"/></svg>`;
const B=(d,cls,body,more='')=>`<button class="${cls}" data-do="${d}" ${more}>${body}</button>`;
const esc=s=>String(s).replace(/[<&"]/g,c=>({'<':'&lt;','&':'&amp;','"':'&quot;'})[c]);
const CO={b:['#a9cde3','#5b87a3','#173447'],y:['#f4d774','#b08f22','#4a3a05'],g:['#a9d3a0','#5c8f52','#1c3c16']};
const tag=(t,w=50)=>{const i=TAGS.indexOf(t),[f,e,n]=CO[t.length<3?'y':'bg'[i%2]];return`<svg class="tg" width="${w}" height="${w*55/60}" viewBox="0 0 60 55" aria-hidden="true"><path d="M17 2H43L58 15V49a4 4 0 0 1-4 4H6a4 4 0 0 1-4-4V15z" fill="${f}" stroke="${e}" stroke-width="1.5"/><circle cx="30" cy="10" r="3.2" fill="#fff" stroke="${e}"/><text x="30" y="37" text-anchor="middle" font-family="Roboto,sans-serif" font-weight="700" font-size="${t.length>3?19:22}" fill="${n}">${t}</text></svg>`};
// ---------- how to reach the camera: the bar on main pages, one small sign in the corner everywhere else ----------
const JOB={bottle:'label',weigh:'page',animal:'animal'};
const corner=()=>B('cam','tc',ic('cam',26),`aria-label="Show StockMan"`);
const words=(k,t)=>F().used[k]?'':B('cam','u rem',ic('cam',22)+t);
const bar=on=>`<div class="nv n4">${[['farm','Farm','farm'],['work','Work','work'],['herd','Herd','tag']].map(([p,n,i])=>B('to',on==p?'on':'',ic(i,25)+n,`data-p="${p}" ${on==p?'aria-current="page"':''}`)).join('')}${B('cam','',ic('cam',25)+'Show StockMan')}</div>`;
const hd=(t,b='',more='',line=1)=>`<div class="hd">${b?B(b,'back',ic('back'),'aria-label="Back"'):''}<span>${t}</span>${more}</div>${line?'<div class="dl"></div>':''}`;
const signs=()=>B('none','tc',ic('find',25),'aria-label="Find a tag number"')+'<i class="me" style="--s:34px">S</i>';
const pt=(t,n='')=>`<div class="part"><b>${t}</b><span>${n}</span></div>`;
const kind=t=>/^(17|0014)$/.test(t)?'Heifer':'Cow';
const herdRows=n=>TAGS.slice(0,n).map((t,i)=>B('beast','hrw',`<i>${tag(t)}</i><span>${kind(t)}</span><span><b>Group 1</b><small>Ridge</small></span>`,`data-t="${t}"`)).join('');
const TILES=[['Move a group','mv'],['Dip','dip'],['Count','cnt'],['Birth','add'],['Wean','wean'],['Buy cattle','inn'],['Sell cattle','out'],['Vet\'s visit','vet']];
const PAGES={
 farm:()=>hd('StockMan','',signs(),0)+`<div class="in" id="in"><div class="land"><img src="${PIC.farm}" alt="The land of the farm"><div><b>Sample Farm</b>100 cattle, 6 groups</div></div><div class="nums">${[[89,'Cows'],[5,'Heifers'],[2,'Bulls'],[2,'Steers'],[2,'Calves']].map(([n,t])=>`<div><b>${n}</b>${t}</div>`).join('')}</div>${pt('Groups and camps')}<div class="gr">${[['Group 1',11,'Ridge'],['Group 2',5,'Valley'],['Group 3',7,'River'],['Group 4',25,'Hill']].map(([g,n,c])=>B('to','',`<b>${g}</b><small>${n} cattle</small><small>${ic('pin',15)} ${c}</small>`,'data-p="group"')).join('')}</div></div>`+bar('farm'),
 group:()=>hd('Group 1','close')+`<div class="in" id="in"><p class="lead"><b>11</b> cattle on Ridge</p>${herdRows(7)}</div>`+bar('farm'),
 work:()=>hd('Work','',signs())+`<div class="in" id="in"><div class="pd" style="padding-bottom:4px">${B('job','p','Start new session')}</div><div class="grid g3">${TILES.map(([t,i])=>B('none','',ic(i)+t)).join('')}</div>${pt('Needs attention')}<p class="lead q0">Nothing needs attention</p>${pt('Done')}${F().photos.map(shown).join('')}<div class="rw"><span><b>6 groups, weigh</b><small>95 cattle</small></span><em>23 Nov</em></div></div>`+bar('work'),
 herd:()=>hd('Herd','',signs())+`<div class="in" id="in"><p class="lead"><b>100</b> cattle</p>${herdRows(7)}</div>${B('none','fab',ic('plus',28),'aria-label="Add cattle"')}`+bar('herd'),
 animal:()=>hd('Animal','close',corner())+`<div class="in" id="in"><div class="wg">${tag(U.t,74)}<div><b style="font-size:26px">${kind(U.t)}</b><small>Group 1, Ridge</small></div></div>${[['Weight','362 kg'],['Born','2022'],['Camp','Ridge']].map(([a,b])=>`<div class="wr2"><span class="q0">${a}</span><b>${b}</b></div>`).join('')}${pt('History')}${F().photos.filter(x=>x.w==U.t).map(shown).join('')}<div class="rw"><span><b>Weighed 362 kg</b><small>With Group 1</small></span><em>23 Nov</em></div><div class="rw"><span><b>Vaccinated</b><small>With Group 1</small></span><em>14 Sep</em></div></div>`,
 bottle:()=>{const f=U.f;return hd('A new bottle','close',corner())+`${f.pic?`<div class="pn2"><img src="${PIC.vaccine}" alt="Your photo of the label"></div>`:''}<div class="in" id="in"><div class="fm">${f.pic?'<p class="sm3">Read from your photo. Look if it is right.</p>':words('label','Show the label')}
<label class="fl">Vaccine<input data-f="name" value="${esc(f.name)}" autocomplete="off"></label><label class="fl">Batch<input data-f="batch" value="${esc(f.batch)}" autocomplete="off" maxlength="16"></label><label class="fl">Expires<input data-f="exp" value="${esc(f.exp)}" autocomplete="off" maxlength="16"></label></div></div><div class="foot" id="foot">${footB()}</div>`},
 med:()=>hd('Medicine label','close')+`<div class="pn2"><img src="${PIC.label}" alt="Your photo of the label"></div><div class="in" id="in"><div class="fm"><label class="fl">Name<input data-f="name" value="${esc(U.f.name)}" autocomplete="off"></label><div class="duo"><label class="fl">Dose, ml<input data-f="dose" value="1" inputmode="decimal"></label><label class="fl">For every, kg<input data-f="per" value="10" inputmode="numeric"></label></div><label class="fl">Days no slaughter<input data-f="days" value="${esc(U.f.days)}" inputmode="numeric" maxlength="3" placeholder="0" class="need"></label><small class="warn" style="margin-top:-6px">Always type this one yourself, from the label</small></div></div><div class="foot" id="foot">${footM()}</div>`,
 weigh:()=>hd('Weigh','close',corner())+`<div class="in" id="in"><div class="wg">${tag('0021',74)}<div><small>Last time 362 kg</small><b class="${U.kg?'':'no'}">${U.kg||'0.0'}<u>kg</u></b></div></div>${F().used.page?'':`<div class="rmw">${words('page','Show a page with weights')}</div>`}</div><div class="pad">${['1','2','3','4','5','6','7','8','9',',','0','⌫'].map(k=>B('key','',k,`data-k="${k}" ${k=='⌫'?'aria-label="Remove the last"':''}`)).join('')}</div><div class="foot">${B('kgok','p',U.kg?`Save ${U.kg} kg`:'Save weight',U.kg?'':'disabled')}</div>`,
 page:()=>hd('Page with weights','close')+`<div class="pn2"><img src="${PIC.page}" alt="Your photo of the page"></div><div class="in" id="in"><div class="kd2"><span>Weighed on <b>20 Dec 2026</b></span></div>${ROWS.map(([t,k])=>`<div class="wr2"><b>${t}</b><i>${k} kg</i></div>`).join('')}</div><div class="foot">${B('savep','p','Save 12 weights')}</div>`,
 keep:()=>{const f=U.f;return hd('Keep this photo','close')+`<div class="in" id="in"><img class="kp" src="${PIC[f.pic]}" alt="Your photo"><div class="fm"><div class="fd"><p>What is it about?</p><div class="chs">${[['animal','An animal'],['camp','A camp'],['farm','The farm']].map(([k,t])=>B('about','',t,`data-k="${k}" aria-pressed="${f.about==k}"`)).join('')}</div></div>${f.about=='animal'?`<div class="tgs2">${TAGS.slice(0,6).map(t=>B('which','',tag(t,54),`data-t="${t}" aria-label="${t}" aria-pressed="${f.t==t}"`)).join('')}</div>`:f.about=='camp'?`<div class="chs">${['Ridge','Valley','River'].map(t=>B('which','',t,`data-t="${t}" aria-pressed="${f.t==t}"`)).join('')}</div>`:''}<label class="fl">In your words<input data-f="note" value="${esc(f.note)}" maxlength="80" autocomplete="off"></label>${f.about=='animal'?'<p class="sm3">StockMan does not say what is wrong with an animal. Your vet can look at this photo.</p>':''}${B('send','u rem',ic('share',22)+'Send it to someone')}</div></div><div class="foot">${B('savek','p',keepWord(),f.about&&(f.about=='farm'||f.t)?'':'disabled')}</div>`}
};
const shown=x=>`<div class="rw"><img class="th" src="${PIC[x.pic]}" alt=""><span><b>${esc(x.t)}</b><small>${esc(x.s)}</small></span><em>Today</em></div>`;
const keepWord=()=>{const f=U.f;return!f.about?'Choose what it is about':f.about=='farm'?'Keep it with the farm':f.t?`Keep it with ${f.t}`:f.about=='animal'?'Choose the animal':'Choose the camp'};
const footB=()=>{const f=U.f,w=!f.batch.trim()?'Enter the batch':!f.exp.trim()?'Enter the date':'';return B('saveb','p',w||'Use this bottle',w?'disabled':'')};
const footM=()=>B('savem','p',U.f.days?`Save ${esc(U.f.name)}`:'Type the days no slaughter',U.f.days?'':'disabled');

// ---------- how the camera opens: a first time and after that, in three designs ----------
const SAY={label:'Vaccine label',page:'Page with weights',animal:'Photo of this animal'};
const view=()=>`<img class="vf" src="${PIC[U.cam.see]}" alt="What the camera sees now">`;
const head=()=>U.cam.k=='animal'?`Photo of ${U.t}`:SAY[U.cam.k]||'Show StockMan';
const LAW='To read them, StockMan sends your photos to an AI service outside South Africa. It may keep them for up to 30 days. Leave out people, ID numbers and phone numbers.';
const EX=[['vaccine','A label','Filled in'],['page','A page with weights','Filled in'],['animal','An animal','Kept'],['gate','Anything else','Kept']];
const yes=(c='p')=>B('yes',c,'Yes, open the camera'),notnow=(c='t')=>B('shutcam',c,'Not now');
const shutter=(c='')=>B('snap','snap '+c,'','aria-label="Take the photo"');
const OPEN=[
 // 1, a window that rises over the page he is on
 first=>`<div class="veil v2" data-do="shutcam"></div><div class="sheet win"><h2 class="hx"><span>${first?'Show StockMan what you see':head()}</span>${first?'':B('shutcam','x',ic('x'),'aria-label="Close the camera"')}</h2>${first?`<div class="ex3">${EX.slice(0,3).map(([p,t])=>`<div><img src="${PIC[p]}" alt=""><b>${t}</b></div>`).join('')}</div><p class="say">It fills in labels and weights for you. Anything else you see, it keeps.</p><p class="sm3">${LAW}</p>${yes('p mt')}${notnow()}`:`<div class="wv">${view()}</div><div class="wb">${B('phone','u l','From this phone')}${shutter('gr')}${B('help','u','What can it do?')}</div>`}</div>`,
 // 2, the whole screen, with nothing on it
 first=>first?`<div class="cv full">${EX.map(([p])=>`<img class="vf sl" src="${PIC[p]}" alt="">`).join('')}<div class="shade"></div>${B('shutcam','rd1',ic('x'),'aria-label="Close"')}<div class="big3"><h2>Show StockMan</h2><div class="tn">${EX.map(([,t])=>`<b class="sl">${t.toLowerCase()}</b>`).join('')}</div><p>It fills in labels and weights. Anything else you see, it keeps.</p><p class="lw">${LAW}</p>${yes('p wh')}${notnow('t wt')}</div></div>`
  :`<div class="cv full">${view()}${B('shutcam','rd1',ic('x'),'aria-label="Close the camera"')}${U.cam.k?`<span class="pill">${head()}</span>`:''}<div class="fb">${B('phone','lst',`<img src="${PIC[F().photos[0]?.pic||'farm']}" alt="">`,'aria-label="Choose a photo from this phone"')}${shutter()}${B('help','rd2','?','aria-label="What can it do?"')}</div></div>`,
 // 3, a page of its own, with the camera on top and his photos below
 first=>{const ph=F().photos.concat(OLD);return`<div class="page bk">${hd(first?'Show StockMan':head(),'shutcam')}<div class="in" id="cin">${first?`<div class="fm" style="padding-bottom:6px"><p class="say" style="margin:0">Take a photo of anything you see. It fills in labels and weights, and keeps the rest.</p></div><div class="g2">${EX.map(([p,t,s])=>`<div><img src="${PIC[p]}" alt=""><b>${t}</b><small>${s}</small></div>`).join('')}</div><p class="sm3" style="padding:4px 16px 14px">${LAW}</p>`:`<div class="lv">${view()}${shutter()}</div><div class="ph2"><b>Your photos</b>${B('phone','u','From this phone')}</div><div class="g3p">${ph.map(x=>`<div><img src="${PIC[x.pic]}" alt=""><small>${esc(x.g)}</small></div>`).join('')}</div>${B('help','u rem hp','What can it do?')}`}</div>${first?`<div class="foot">${yes()}</div>`:''}</div>`}
];
const OLD=[{pic:'gate',g:'The farm'},{pic:'label',g:'Medicine'},{pic:'animal',g:'0017'}];
const sheet=(h,b)=>`<div class="veil" data-do="shut"></div><div class="sheet"><h2>${h}</h2>${b}</div>`;
const it=([p,t,s])=>`<div class="li"><img src="${PIC[p]}" alt=""><span><b>${t}</b><small>${s=='Kept'?'Kept with an animal, a camp or the farm':'Filled in for you to check'}</small></span></div>`;
const SHEETS={
 job:()=>sheet('What work?',`<div class="chs">${B('jb','','Vaccinate','data-k="bottle"')}${B('jb','','Weigh','data-k="weigh"')}${B('none','','Treat')}${B('none','','Deworm')}</div>${B('shut','t mt','Cancel')}`),
 help:()=>sheet('What can it do?',`${EX.map(it).join('')}${B('shut','p mt','Back to the camera')}`)
};
const ph=document.getElementById('ph'),$=i=>document.getElementById(i);
let was='';
function draw(keep=1){const y=$('in')?.scrollTop||0,now=U.cam?S.v+'-'+!F().open:'';ph.innerHTML=`<div class="page">${PAGES[F().page]()}</div>`+(U.cam?`<div class="${now==was?'still':''}">${OPEN[S.v](!F().open)}</div>`:'')+(U.sh?SHEETS[U.sh]():'')+(U.busy?`<div class="cv bz"><img class="vf" src="${PIC[U.busy]}" alt=""><i></i><b>Looking at your photo</b></div>`:'')+(U.toast?`<div class="toast ${/farm|work|herd|group/.test(F().page)&&!U.cam?'up':''}" role="status"><span>${U.toast}</span></div>`:'');was=now;if(keep&&$('in'))$('in').scrollTop=y;around()}
const NAMES=['Window','Full screen','Photo page'];
const ABOUT=['The camera rises as a window over the page you are on, like the other sheets in the app.','The whole screen is the camera, with almost nothing on it. The first time, it shows by itself what you can use it for.','The camera gets a page of its own, with your earlier photos below it.'];
const TODO=['Tap Show StockMan in the bar. This is the first time it opens.','Take the photo and save it.','Open the camera again. This is how it opens after that.','Go to Herd, open 0021 and use the sign in the corner.','On Work, start a session with Vaccinate, and show the label.'];
const did=()=>['a','b','c','d','e'].map(k=>F().did[k]);
function around(){$('vers').innerHTML=NAMES.map((n,i)=>`<button data-ver="${i}" aria-pressed="${S.v==i}"><i class="nr">${i+1}</i>${n}</button>`).join('');$('when').innerHTML=['First time','After that'].map((n,i)=>`<button data-w="${i}" aria-pressed="${!!F().open==!!i}">${n}</button>`).join('');$('sees').value=SEES;$('about').textContent=ABOUT[S.v];
 const d=did(),n=d.filter(Boolean).length;$('todo').innerHTML=TODO.map((t,i)=>`<li class="${d[i]?'ok':''}">${t}</li>`).join('');$('goj').textContent=n?`${n} of ${d.length} done`:'What to try'}
const say=(t,ms=3400)=>{U.toast=t;clearTimeout(say.h);say.h=setTimeout(()=>{U.toast=null;ph.querySelector('.toast')?.remove()},ms)};
const go=(p,t)=>{F().page=p;U={};if(t)say(t);draw(0)};
const done=(t,s,pic,g,w)=>{F().photos.unshift({t,s,pic,g,w});F().did.b=1};
const vac=(o={})=>({name:'Voorbeeld Vac',batch:'',exp:'',...o});
const DO={
 none(){say('Not in this round');draw()},to(e){go(e.p)},shut(){U.sh=null;draw()},beast(e){F().page='animal';U={t:e.t};draw(0)},
 job(){U.sh='job';draw()},jb(e){F().page=e.k;U=e.k=='bottle'?{f:vac()}:{};draw(0)},
 close(){const p=F().page;go({bottle:'work',weigh:'work',animal:'herd',group:'farm'}[p]||U.from||'work')},
 cam(){const k=JOB[F().page]||'';U.sh=null;U.cam={k,see:k=='label'?'vaccine':k||SEES};F().did[F().open?'c':'a']=1;draw()},
 shutcam(){U.cam=null;draw()},yes(){F().open=1;draw()},help(){U.sh='help';draw()},phone(){say('Here you choose a photo that is on the phone');draw()},
 snap(){const{see,k}=U.cam,from=F().page,t=U.t;U.cam=null;U.busy=see;if(k)F().used[k]=1;draw();setTimeout(()=>{if(U.busy!=see)return;U.busy=null;
  if(k=='label'){U.f=vac({batch:'VV2093',exp:'November 2027',pic:1});F().did.e=1}
  else if(see=='label'){U={from,f:{name:'Voorbeeld LA',days:''}};F().page='med'}
  else if(see=='page'){U={from};F().page='page'}
  else{U={from:k=='animal'?'herd':from,f:{pic:see,about:k=='animal'?'animal':'',t:k=='animal'?t:'',note:''}};if(k=='animal')F().did.d=1;F().page='keep'}draw(0)},900)},
 about(e){U.f.about=e.k;U.f.t='';draw()},which(e){U.f.t=e.t;draw()},send(){say('Here the phone\'s own list opens, such as WhatsApp');draw()},
 key(e){let b=U.kg||'';b=e.k=='⌫'?b.slice(0,-1):e.k==','?(b&&!b.includes(',')?b+',':b):b.replace(',','').length<4?b+e.k:b;U.kg=b;draw()},kgok(){go('work','Weight saved')},
 saveb(){if(U.f.pic)done('Bottle ready to vaccinate',`Voorbeeld Vac, batch ${U.f.batch}`,'vaccine','Bottle');go('work','The bottle is saved')},
 savem(){done(`${U.f.name} added`,'To Medicine, from a photo','label','Medicine');go('work',`${esc(U.f.name)} is in Medicine`)},
 savep(){done('Weighed 12 cattle','From a page','page','12 weights');go('work','12 weights saved')},
 savek(){const f=U.f,w=f.about=='farm'?'the farm':f.t;done(f.note||`Photo of ${w}`,`Kept with ${w}`,f.pic,f.about=='farm'?'The farm':w,w);go('work',`The photo is kept with ${esc(w)}`)}};
ph.addEventListener('click',e=>{const b=e.target.closest('[data-do]');if(b&&!b.disabled){U.toast=null;ph.querySelector('.toast')?.remove();DO[b.dataset.do](b.dataset,e)}});
ph.addEventListener('input',e=>{const k=e.target.dataset.f;if(!k||!U.f)return;U.f[k]=k=='days'?e.target.value.replace(/\D/g,''):e.target.value;if(k=='days'){e.target.value=U.f.days;e.target.classList.toggle('need',!U.f.days);$('foot').innerHTML=footM()}else if(F().page=='bottle')$('foot').innerHTML=footB()});

// ---------- around the phone ----------
const KEY='camera-opens',P=(()=>{try{return JSON.parse(localStorage['stockman-'+KEY])||{}}catch{return{}}})();
let doc=null,busy=0,again=0,wait;
const Q={pick:['1','2','3','None'],mine:['1','2','3','None'],reach:['Yes','Nearly','No'],keep:['Yes','No']},KS=[...Object.keys(Q),'why'];
const note=t=>{$('note').textContent=t},of=k=>P[k]==null?'no answer':/pick|mine/.test(k)?NAMES[P[k]]||'none':Q[k][P[k]];
const text=()=>`How the camera opens. For farmers: ${of('pick')}. My own favourite: ${of('mine')}. Bar and corner sign: ${of('reach')}. Keep any other photo: ${of('keep')}.${P.why?' '+P.why:''}`;
const tried=()=>{const v=S.v,o=NAMES.map((n,i)=>{S.v=i;return`${n}: ${did().map((d,j)=>d?j+1:'').filter(Boolean).join(' ')||'-'}`});S.v=v;return o.join('; ')};
async function save(){try{localStorage['stockman-'+KEY]=JSON.stringify(P)}catch{}if(!doc)return note('Copy your answers to the chat when you are done.');if(busy){again=1;return}busy=1;note('Saving');
 try{await doc.set({page:'How the camera opens, round 30',...Object.fromEntries(KS.map(k=>[k,P[k]??(k=='why'?'':null)])),text:text(),tried:tried(),at:new Date().toISOString()});note('Saved. Claude can read it.')}catch{note('Not saved with the page. Copy it to the chat instead.')}busy=0;if(again){again=0;save()}}
const answers=()=>{for(const k in Q)$(k).innerHTML=Q[k].map((n,i)=>`<button data-k="${k}" data-a="${i}" aria-pressed="${P[k]===i}">${n}</button>`).join('');$('why').value=P.why||''};
$('side').addEventListener('click',e=>{const b=e.target.closest('[data-a]');if(!b)return;const v=+b.dataset.a,k=b.dataset.k;P[k]=P[k]===v?null:v;answers();save()});
$('why').oninput=()=>{P.why=$('why').value;clearTimeout(wait);wait=setTimeout(save,700)};
const base=()=>/farm|work|herd/.test(F().page)?F().page:'work';
// A press above the phone shows the camera at once, so the designs can be compared quickly.
const look=()=>{F().page=base();U={cam:{k:'',see:SEES}};draw(0)};
$('vers').onclick=e=>{const b=e.target.closest('[data-ver]');if(b){const o=!!U.cam;S.v=+b.dataset.ver;if(o)look();else{F().page=base();U={};draw(0)}}};
$('when').onclick=e=>{const b=e.target.closest('[data-w]');if(b){F().open=+b.dataset.w;look()}};
$('sees').onchange=()=>{SEES=$('sees').value;if(U.cam&&!U.cam.k)U.cam.see=SEES;draw()};
$('goj').onclick=()=>$('side').scrollIntoView({behavior:'smooth'});
$('again').onclick=()=>{S.f[S.v]=fresh();U={};draw(0);scrollTo({top:0,behavior:'smooth'})};
$('copy').onclick=()=>navigator.clipboard.writeText(text()).then(()=>note('Copied. Paste it in the chat.'),()=>note(text()));
answers();draw(0);
if(window.claude?.use)claude.use('db').then(async db=>{if(!db)return;const d=db.doc('reviews/'+KEY);const s=await d.get().catch(()=>null);if(!s)return;doc=d;
 const has=KS.some(k=>P[k]!=null&&P[k]!=='');if(s.exists&&!has){const v=s.data();for(const k of KS)P[k]=v[k];answers()}else if(has)save()}).catch(()=>{});
}
