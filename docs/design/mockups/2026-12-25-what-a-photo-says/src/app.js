{
const PIC=/*PHOTOS*/;
// Everything here is invented: the farm, the cattle, the medicine, the vet and all numbers.
const TAGS=['0011','0014','17','0017','0019','0021','0027'];
const F={page:'farm',done:[],due:[],did:{},open:0};
const S={v:0};let U={},SEES='notes';
const IC={back:'M20 12H5m6-7-7 7 7 7',go:'m9 5 7 7-7 7',x:'M6 6l12 12M18 6 6 18',cam:'M4 8h3.5L9 5.5h6L16.5 8H20v11H4zM12 16.5a3.200 3.200 0 1 0 0-6.400 3.200 3.200 0 0 0 0 6.400',find:'M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14M16 16l5 5',farm:'M4 11l8-6.500 8 6.500M6 10v9.500h4.500v-5h3v5H18V10',work:'M5 5h14v15H5zM9 3.500h6v3H9zM8.500 13l2.500 2.500 4.500-5',mv:'M4 12h15m-6-6 6 6-6 6',dip:'M12 4s6 6.500 6 10.500a6 6 0 0 1-12 0C6 10.500 12 4 12 4z',cnt:'M5 6h2M5 12h2M5 18h2M11 6h8M11 12h8M11 18h8',add:'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18M12 8v8M8 12h8',plus:'M12 5v14M5 12h14',wean:'M8 5v14M16 5v14M4 9h4M16 15h4',inn:'M12 4v11m-5-5 5 5 5-5M5 20h14',out:'M12 15V4m-5 5 5-5 5 5M5 20h14',vet:'M4 8h16v11H4zM9 8V5h6v3M12 11v5M9.500 13.500h5',share:'M12 15V4m-4.500 4L12 3.500 16.500 8M6 12v8h12v-8',pin:'M12 20s-6-5.500-6-10a6 6 0 0 1 12 0c0 4.500-6 10-6 10M12 12a2 2 0 1 0 0-4 2 2 0 0 0 0 4',tag:'M8 4h8l4 5v9a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V9zM12 9h.01'};
const ic=(n,s=24)=>`<svg width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${IC[n]}"/></svg>`;
const B=(d,cls,body,more='')=>`<button class="${cls}" data-do="${d}" ${more}>${body}</button>`;
const esc=s=>String(s).replace(/[<&"]/g,c=>({'<':'&lt;','&':'&amp;','"':'&quot;'})[c]);
const CO={b:['#a9cde3','#5b87a3','#173447'],y:['#f4d774','#b08f22','#4a3a05'],g:['#a9d3a0','#5c8f52','#1c3c16']};
const tag=(t,w=50)=>{const i=TAGS.indexOf(t),[f,e,n]=CO[t.length<3?'y':'bg'[i%2]];return`<svg class="tg" width="${w}" height="${w*55/60}" viewBox="0 0 60 55" aria-hidden="true"><path d="M17 2H43L58 15V49a4 4 0 0 1-4 4H6a4 4 0 0 1-4-4V15z" fill="${f}" stroke="${e}" stroke-width="1.5"/><circle cx="30" cy="10" r="3.2" fill="#fff" stroke="${e}"/><text x="30" y="37" text-anchor="middle" font-family="Roboto,sans-serif" font-weight="700" font-size="${t.length>3?19:22}" fill="${n}">${t}</text></svg>`};
Object.assign(IC,{paper:'M6 3.500h9l3.500 3.500v13.500H6zM9 9h6M9 12.500h6M9 16h4',vial:'M9 3.500h6v3H9zM8.500 6.500h7l1 3v11h-9v-11zM7.500 12h9M7.500 17h9',bell:'M6 16.500V11a6 6 0 0 1 12 0v5.500l1.500 1.500h-15zM10 20.500h4',note:'M5 4.500h14v11l-4.500 4.500H5zM19 15.500h-4.500V20M8.500 9h7M8.500 12.500h4',ok:'m5 12.500 4.500 4.500L19 7.500'});
// ---------- the sign: a camera that is clearly not the ordinary one ----------
const CAM='M3.500 9h4L9 6.500h6L16.500 9h4v11.500h-17z',ST='M0 -5C.5 -1.200 1.200 -.5 5 0C1.200 .5 .5 1.200 0 5C-.5 1.200 -1.200 .5 -5 0C-1.200 -.5 -.5 -1.200 0 -5z';
const svg=(b,z)=>`<svg class="sg" width="${z}" height="${z}" viewBox="0 0 28 26" fill="none" stroke="currentColor" stroke-width="2.15" stroke-linejoin="round" stroke-linecap="round" aria-hidden="true">${b}</svg>`;
const SIGN=[
 z=>svg(`<path d="M16.500 6.500H9L7.500 9h-4v12.500h17V14"/><circle cx="12" cy="15" r="3.300"/><g transform="translate(21.800 6.300)"><path class="tw" d="${ST}" transform="scale(1.100)" fill="#c08a2e" stroke="none"/></g>`,z),
 z=>svg(`<path d="${CAM}" transform="translate(2 -.5)"/><g transform="translate(14 14.200)"><path class="tw" d="${ST}" transform="scale(1.050)" fill="#c08a2e" stroke="none"/></g>`,z),
 z=>svg(`<path d="M14.500 6.500H9L7.500 9h-4v12.500h17V17"/><circle cx="11" cy="15.500" r="3"/><g class="sw"><path d="M18.800 2.500h5.400l2.800 3.200v7.300h-11V5.700z" fill="#f4d774" stroke="#8a6d12" stroke-width="1.500"/><circle cx="21.500" cy="6" r="1" fill="#8a6d12" stroke="none"/></g>`,z)];
const cam=(z=27)=>B('cam','tc',SIGN[S.v](z),'aria-label="Show StockMan"');
const hd=(t,b='',more='',line=1)=>`<div class="hd">${b?B(b,'back',ic('back'),'aria-label="Back"'):''}<span>${t}</span>${more}</div>${line?'<div class="dl"></div>':''}`;
const signs=()=>cam()+B('none','tc',ic('find',25),'aria-label="Find a tag number"')+'<i class="me" style="--s:34px">S</i>';
const bar=on=>`<div class="nv">${[['farm','Farm','farm'],['work','Work','work'],['herd','Herd','tag']].map(([p,n,i])=>B('to',on==p?'on':'',ic(i,25)+n,`data-p="${p}" ${on==p?'aria-current="page"':''}`)).join('')}</div>`;
const pt=(t,n='')=>`<div class="part"><b>${t}</b><span>${n}</span></div>`;
const kind=t=>/^(17|0014)$/.test(t)?'Heifer':'Cow';
const rows=()=>TAGS.map(t=>B('beast','hrw',`<i>${tag(t)}</i><span>${kind(t)}</span><span><b>Group 1</b><small>Ridge</small></span>`,`data-t="${t}"`)).join('');
const TILES=[['Move a group','mv'],['Dip','dip'],['Count','cnt'],['Birth','add'],['Wean','wean'],['Buy cattle','inn'],['Sell cattle','out'],['Vet\'s visit','vet']];

// ---------- what a photo says: parts, and each part has its own place ----------
// One part: sign, title, the words on the photo, where it goes, lines to check, and an animal, a reminder or a number the farmer has to type.
const SAYS={
 notes:{t:'Your page of notes',day:'20 Dec 2026',from:'The date on the page',parts:[
  {i:'paper',t:'4 weights',s:'0021, 0017, 0019 and 0034',to:'To their weights',l:[['0021','371 kg'],['0017','431 kg'],['0019','433 kg'],['0034','430 kg']]},
  {i:'tag',t:'17 limps',s:'"17 mank, links agter"',to:'To the card of 17',l:[['Animal','17'],['You wrote','Limps, left hind leg']],w:'17'},
  {i:'bell',t:'Dip again',s:'"Dip weer 14 Jan"',to:'To your reminders, 14 January',l:[['Remind me on','14 Jan 2027']],due:'Dip again, 14 January'},
  {i:'note',t:'A line for yourself',s:'"Bel Piet oor hooi"',to:'Stays with the photo as a note',l:[['Note','Bel Piet oor hooi']]}]},
 vet:{t:'The vet\'s paper',day:'14 Dec 2026',from:'The date on the paper',parts:[
  {i:'vet',t:'3 cattle checked for calves',s:'0011, 0014 and 0017',to:'To the vet\'s visit of 14 December',l:[['0011','In calf, 5 months'],['0014','In calf, 4 months'],['0017','Empty']]},
  {i:'vial',t:'0019 got medicine from the vet',s:'"foot, Voorbeeld LA 40 ml"',to:'To the card of 0019, in the vet\'s words',l:[['Animal','0019'],['The vet wrote','Foot, Voorbeeld LA 40 ml']],w:'0019',need:1},
  {i:'bell',t:'The vet comes again',s:'"Come back in 3 weeks"',to:'To your reminders, 4 January',l:[['Remind me on','4 Jan 2027']],due:'The vet comes again, 4 January'}]},
 vaccine:{t:'A vaccine label',parts:[
  {i:'vial',t:'Voorbeeld Vac',s:'2 ml for each animal, from 3 months old',to:'To your medicine',l:[['Name','Voorbeeld Vac'],['Dose','2 ml'],['Youngest','3 months']],need:1},
  {i:'ok',t:'This bottle',s:'Batch VV2093, until November 2027',to:'Ready for the next session',l:[['Batch','VV2093'],['Expires','November 2027']]}]}
};
const lacks=()=>SAYS[U.pic].parts.some((p,i)=>p.need&&!U.off[i]&&!U.days);
const nOn=()=>SAYS[U.pic].parts.filter((p,i)=>!U.off[i]).length;
const footF=()=>{const n=nOn();return B('savef','p',!n?'Nothing to save':lacks()?'Type the days no slaughter':n==1?'Save it':`Save these ${n}`,n&&!lacks()?'':'disabled')};
const part=(p,i)=>{const off=U.off[i],op=U.on==i;return`<div class="fp ${off?'off':''} ${op?'op':''}"><div class="prow">${B('tick','tk',off?'':ic('ok',20),`data-i="${i}" aria-pressed="${!off}" aria-label="${off?'Take it in':'Leave it out'}: ${esc(p.t)}"`)}${B('fold','fb1',`<b>${p.t}</b><small>${esc(p.s)}</small><em>${ic('mv',16)}${p.to}</em>`,`data-i="${i}" aria-expanded="${op}"`)}</div>${op?`<div class="fl2">${p.l.map(([a,b])=>`<div><span>${a}</span><b>${b}</b></div>`).join('')}${B('none','u','Change')}</div>`:''}${p.need&&!off?`<div class="nd"><label class="fl">Days no slaughter<input data-f="days" value="${esc(U.days||'')}" inputmode="numeric" maxlength="3" placeholder="0" class="${U.days?'':'need'}"></label><small class="warn">Always type this one yourself, from the photo</small></div>`:''}</div>`};
const DAYS=['Today','Yesterday','Another day'];
const PAGES={
 farm:()=>hd('StockMan','',signs(),0)+`<div class="in" id="in"><div class="land"><img src="${PIC.farm}" alt="The land of the farm"><div><b>Sample Farm</b>100 cattle, 6 groups</div></div><div class="nums">${[[89,'Cows'],[5,'Heifers'],[2,'Bulls'],[2,'Steers'],[2,'Calves']].map(([n,t])=>`<div><b>${n}</b>${t}</div>`).join('')}</div>${pt('Groups and camps')}<div class="gr">${[['Group 1',11,'Ridge'],['Group 2',5,'Valley'],['Group 3',7,'River'],['Group 4',25,'Hill']].map(([g,n,c])=>B('none','',`<b>${g}</b><small>${n} cattle</small><small>${ic('pin',15)} ${c}</small>`)).join('')}</div></div>`+bar('farm'),
 work:()=>hd('Work','',signs())+`<div class="in" id="in"><div class="pd" style="padding-bottom:4px">${B('none','p','Start new session')}</div><div class="grid g3">${TILES.map(([t,i])=>B('none','',ic(i)+t)).join('')}</div>${pt('Needs attention',F.due.length||'')}${F.due.length?F.due.map(d=>`<div class="rw"><span><b>${d}</b></span></div>`).join(''):'<p class="lead q0">Nothing needs attention</p>'}${pt('Done')}${F.done.map(x=>`<div class="rw"><img class="th" src="${PIC[x.pic]}" alt=""><span><b>${esc(x.t)}</b><small>${esc(x.s)}</small></span><em>Today</em></div>`).join('')}<div class="rw"><span><b>6 groups, weigh</b><small>95 cattle</small></span><em>23 Nov</em></div></div>`+bar('work'),
 herd:()=>hd('Herd','',signs())+`<div class="in" id="in"><p class="lead"><b>100</b> cattle</p>${rows()}</div>${B('none','fab',ic('plus',28),'aria-label="Add cattle"')}`+bar('herd'),
 animal:()=>hd('Animal','close',cam())+`<div class="in" id="in"><div class="wg">${tag(U.t,74)}<div><b style="font-size:26px">${kind(U.t)}</b><small>Group 1, Ridge</small></div></div>${[['Weight','362 kg'],['Born','2022'],['Camp','Ridge']].map(([a,b])=>`<div class="wr2"><span class="q0">${a}</span><b>${b}</b></div>`).join('')}${pt('History')}${F.done.flatMap(x=>(x.w||[]).filter(w=>w.t==U.t).map(w=>`<div class="rw"><img class="th" src="${PIC[x.pic]}" alt=""><span><b>${esc(w.s)}</b><small>From a photo</small></span><em>Today</em></div>`)).join('')}<div class="rw"><span><b>Weighed 362 kg</b><small>With Group 1</small></span><em>23 Nov</em></div></div>`,
 found:()=>{const d=SAYS[U.pic];return hd(d.t,'close')+`<div class="pn2">${B('big','pz',`<img src="${PIC[U.pic]}" alt="Your photo">`,'aria-label="See the photo larger"')}</div><div class="in" id="in">${d.day?`<div class="kd2"><span><b>${d.day}</b><small>${d.from}</small></span>${B('none','u','Change')}</div>`:''}${d.parts.map(part).join('')}</div><div class="foot" id="foot">${footF()}</div>`},
 keep:()=>{const f=U.f;return hd('Where does this go?','close')+`<div class="in" id="in"><img class="kp" src="${PIC[f.pic]}" alt="Your photo"><div class="fm">${f.wa?`<div class="fd"><p>When was this? WhatsApp doesn't pass on the day.</p><div class="chs">${DAYS.map((t,i)=>B('when','',t,`data-i="${i}" aria-pressed="${f.day===i}"`)).join('')}</div></div>`:'<p class="sm3">Taken today at 14:20</p>'}<div class="chs">${[['animal','An animal'],['camp','A camp'],['farm','The farm']].map(([k,t])=>B('about','',t,`data-k="${k}" aria-pressed="${f.about==k}"`)).join('')}</div>${f.about=='animal'?`<div class="tgs2">${TAGS.slice(0,6).map(t=>B('which','',tag(t,54),`data-t="${t}" aria-label="${t}" aria-pressed="${f.t==t}"`)).join('')}</div>`:f.about=='camp'?`<div class="chs">${['Ridge','Valley','River'].map(t=>B('which','',t,`data-t="${t}" aria-pressed="${f.t==t}"`)).join('')}</div>`:''}<label class="fl">What do you want to remember?<input data-f="note" value="${esc(f.note)}" maxlength="80" autocomplete="off"></label>${B('send','u rem',ic('share',22)+(f.about=='animal'?'Send it to your vet':'Send it to someone'))}</div></div><div class="foot" id="foot">${footK()}</div>`}
};
const footK=()=>{const f=U.f,w=f.about=='farm'?'the farm':f.t,m=f.wa&&f.day==null?'Choose the day':!f.about?'Choose where it goes':!w?(f.about=='animal'?'Choose the animal':'Choose the camp'):'';return B('savek','p',m||`Keep it with ${w}`,m?'disabled':'')};

// ---------- the camera on the full screen ----------
const LAW='An AI service outside South Africa reads the photo for StockMan. It may keep it for up to 30 days. Leave out people, ID numbers and phone numbers.';
const shot=()=>SEES=='wa'?'cow':SEES;
const camera=()=>F.open?`<div class="cv full"><img class="vf" src="${PIC[shot()]}" alt="What the camera sees now">${B('shutcam','rd1',ic('x'),'aria-label="Close the camera"')}<div class="fb">${B('phone','lst',`<img src="${PIC.cow}" alt="">`,'aria-label="Choose a photo from this phone"')}${B('snap','snap','','aria-label="Take the photo"')}${B('help','rd2','?','aria-label="What can I take a photo of?"')}</div></div>`
 :`<div class="cv full"><img class="vf" src="${PIC.herd}" alt="Cattle in the veld"><div class="shade"></div>${B('shutcam','rd1',ic('x'),'aria-label="Close"')}<div class="big3"><h2>Take a photo. StockMan types it in.</h2><p>A vaccine bottle, a page from your notebook, the vet's paper. You look at it before it is saved.</p><p class="lw">${LAW}</p>${B('yes','p wh','Yes, open the camera')}${B('shutcam','t wt','Not now')}</div></div>`;
const HELP=[['vial','A vaccine or medicine label','Fills in the name, the dose, the batch and the date.'],['paper','A page from your notebook','Puts each line where it belongs: a weight, a note about a cow, a reminder.'],['vet','The vet\'s paper','Goes with the visit, and with each animal on it.'],['tag','An animal','Stays on her card. StockMan doesn\'t say what is wrong with her. Your vet can.'],['note','Something else','A gate, a trough, a plant. Stays with the camp, with your own words.']];
const SHEETS={
 help:()=>`<div class="page bk">${hd('What can I take a photo of?','shut')}<div class="in" id="hin">${HELP.map(([i,t,s])=>`<div class="hl">${ic(i,30)}<span><b>${t}</b><small>${s}</small></span></div>`).join('')}<div class="tip"><b>For a page or a label</b><p>Hold the phone straight above it, in daylight, and close enough to fill the screen.</p></div>${B('law','u lw2','What happens to my photos?')}${U.law?`<p class="lead" style="padding-top:0">${LAW}</p>`:''}</div></div>`,
 big:()=>`<div class="cv full"><div class="zm"><img src="${PIC[U.pic]}" alt="Your photo, larger"></div>${B('shut','rd1',ic('x'),'aria-label="Close the photo"')}</div>`
};
const ph=document.getElementById('ph'),$=i=>document.getElementById(i);
let was='',at='';
function draw(keep=1){const y=$('in')?.scrollTop||0,now=U.cam?'c'+F.open+(U.sh||''):U.sh||'',pg=F.page+S.v+(U.t||'');
 ph.innerHTML=`<div class="page ${pg==at?'seen':''}">${PAGES[F.page]()}</div>`+(U.cam?`<div class="${now==was?'still':''}">${camera()}</div>`:'')+(U.sh?`<div class="${now==was?'still':''}">${SHEETS[U.sh]()}</div>`:'')+(U.busy?`<div class="cv bz"><img class="vf" src="${PIC[U.busy]}" alt=""><i></i><b>Reading your photo</b></div>`:'')+(U.toast?`<div class="toast ${/farm|work|herd/.test(F.page)&&!U.cam?'up':''}" role="status"><span>${U.toast}</span></div>`:'');was=now;at=pg;if(keep&&$('in'))$('in').scrollTop=y;around()}
const NAMES=['Star','Star inside','Ear tag'];
const ABOUT=['A camera with a star beside it. The star twinkles when a page opens, and then stands still.','A camera with the star in the place of the lens.','A camera with a yellow ear tag on it, which swings when a page opens. No other app has this one.'];
const TODO=['Tap the camera at the top. This is the first time it opens.','Take a photo of the notebook page, look at what it found, and save it.','Above the phone, choose the vet\'s paper. Take the photo and save it.','In the camera, use the small photo on the left. It is a picture from WhatsApp. Put it with an animal.','Tap the question mark and read the help page.'];
const did=()=>['a','b','c','d','e'].map(k=>F.did[k]);
function around(){$('vers').innerHTML=NAMES.map((n,i)=>`<button data-ver="${i}" aria-pressed="${S.v==i}"><i class="nr">${i+1}</i>${n}</button>`).join('');$('sees').value=SEES;$('about').textContent=ABOUT[S.v];
 const d=did(),n=d.filter(Boolean).length;$('todo').innerHTML=TODO.map((t,i)=>`<li class="${d[i]?'ok':''}">${t}</li>`).join('');$('goj').textContent=n?`${n} of ${d.length} done`:'What to try'}
const say=(t,ms=3400)=>{U.toast=t;clearTimeout(say.h);say.h=setTimeout(()=>{U.toast=null;ph.querySelector('.toast')?.remove()},ms)};
const go=(p,t)=>{F.page=p;U={};if(t)say(t);draw(0)};
const take=(k,wa)=>{const t=F.page=='animal'?U.t:'';U={busy:k,t};draw();setTimeout(()=>{if(U.busy!=k)return;if(SAYS[k]){U={pic:k,off:{},on:-1,days:''};F.page='found'}else{U={f:{pic:k,wa,about:t?'animal':'',t,note:'',day:null}};F.page='keep'}draw(0)},900)};
const DO={
 none(){say('Not in this round');draw()},to(e){go(e.p)},beast(e){F.page='animal';U={t:e.t};draw(0)},close(){go(F.page=='animal'?'herd':'work')},
 cam(){U.cam=1;F.did.a=1;draw()},shutcam(){U.cam=0;draw()},yes(){F.open=1;draw()},snap(){take(shot(),SEES=='wa')},phone(){take('cow',1)},
 help(){U.sh='help';F.did.e=1;draw()},law(){U.law=!U.law;draw();const h=$('hin');h.scrollTop=h.scrollHeight},big(){U.sh='big';draw()},shut(){U.sh=U.law=null;draw()},
 tick(e){U.off[e.i]=!U.off[e.i];draw()},fold(e){U.on=U.on==e.i?-1:+e.i;draw()},
 savef(){const d=SAYS[U.pic],l=d.parts.filter((p,i)=>!U.off[i]);l.forEach(p=>p.due&&F.due.push(p.due));F.done.unshift({pic:U.pic,t:d.t,s:l.map(p=>p.t).join(', '),w:l.filter(p=>p.w).map(p=>({t:p.w,s:p.l[1][1]}))});if(U.pic=='notes')F.did.b=1;if(U.pic=='vet')F.did.c=1;go('work',l.length==1?'Saved':`${l.length==2?'Both':'All '+l.length} are saved. The photo stays with them.`)},
 when(e){U.f.day=+e.i;draw()},about(e){U.f.about=e.k;U.f.t='';draw()},which(e){U.f.t=e.t;draw()},send(){say('Here the phone\'s own list opens, such as WhatsApp');draw()},
 savek(){const f=U.f,w=f.about=='farm'?'the farm':f.t;F.done.unshift({pic:f.pic,t:f.note||`Photo of ${w}`,s:`Kept with ${w}`,w:f.about=='animal'?[{t:w,s:f.note||'A photo'}]:[]});if(f.wa)F.did.d=1;go('work',`The photo is kept with ${esc(w)}`)}};
ph.addEventListener('click',e=>{const b=e.target.closest('[data-do]');if(b&&!b.disabled){U.toast=null;ph.querySelector('.toast')?.remove();DO[b.dataset.do](b.dataset,e)}});
ph.addEventListener('input',e=>{const k=e.target.dataset.f;if(k=='days'){U.days=e.target.value=e.target.value.replace(/\D/g,'');e.target.classList.toggle('need',!U.days);$('foot').innerHTML=footF()}else if(k&&U.f)U.f[k]=e.target.value});

// ---------- around the phone ----------
const KEY='what-a-photo-says',P=(()=>{try{return JSON.parse(localStorage['stockman-'+KEY])||{}}catch{return{}}})();
let doc=null,busy=0,again=0,wait;
const Y=['Yes','Nearly','No'],Q={pick:['1','2','3','None'],mine:['1','2','3','None'],found:Y,help:Y,place:['Leave it off','Suggest the camp']},KS=[...Object.keys(Q),'why'];
const note=t=>{$('note').textContent=t},of=k=>P[k]==null?'no answer':/pick|mine/.test(k)?NAMES[P[k]]||'none':Q[k][P[k]];
const text=()=>`What a photo says. Sign for farmers: ${of('pick')}. My own favourite: ${of('mine')}. What it found: ${of('found')}. Words and help page: ${of('help')}. The place in a photo: ${of('place')}.${P.why?' '+P.why:''}`;
async function save(){try{localStorage['stockman-'+KEY]=JSON.stringify(P)}catch{}if(!doc)return note('Copy your answers to the chat when you are done.');if(busy){again=1;return}busy=1;note('Saving');
 try{await doc.set({page:'What a photo says, round 31',...Object.fromEntries(KS.map(k=>[k,P[k]??(k=='why'?'':null)])),text:text(),tried:did().map((d,j)=>d?j+1:'').filter(Boolean).join(' ')||'-',at:new Date().toISOString()});note('Saved. Claude can read it.')}catch{note('Not saved with the page. Copy it to the chat instead.')}busy=0;if(again){again=0;save()}}
const answers=()=>{for(const k in Q)$(k).innerHTML=Q[k].map((n,i)=>`<button data-k="${k}" data-a="${i}" aria-pressed="${P[k]===i}">${n}</button>`).join('');$('why').value=P.why||''};
$('side').addEventListener('click',e=>{const b=e.target.closest('[data-a]');if(!b)return;const v=+b.dataset.a,k=b.dataset.k;P[k]=P[k]===v?null:v;answers();save()});
$('why').oninput=()=>{P.why=$('why').value;clearTimeout(wait);wait=setTimeout(save,700)};
$('vers').onclick=e=>{const b=e.target.closest('[data-ver]');if(b){S.v=+b.dataset.ver;if(!/farm|work|herd|animal/.test(F.page)||U.cam||U.sh)go('farm');else draw()}};
$('sees').onchange=()=>{SEES=$('sees').value;if(!/farm|work|herd|animal/.test(F.page))F.page='work';U={t:U.t,cam:F.open};draw()};
$('goj').onclick=()=>$('side').scrollIntoView({behavior:'smooth'});
$('again').onclick=()=>{Object.assign(F,{page:'farm',done:[],due:[],did:{},open:0});U={};draw(0);scrollTo({top:0,behavior:'smooth'})};
$('copy').onclick=()=>navigator.clipboard.writeText(text()).then(()=>note('Copied. Paste it in the chat.'),()=>note(text()));
answers();draw(0);
if(window.claude?.use)claude.use('db').then(async db=>{if(!db)return;const d=db.doc('reviews/'+KEY);const s=await d.get().catch(()=>null);if(!s)return;doc=d;
 const has=KS.some(k=>P[k]!=null&&P[k]!=='');if(s.exists&&!has){const v=s.data();for(const k of KS)P[k]=v[k];answers()}else if(has)save()}).catch(()=>{});
}
