/* the breed of an animal is a list of breeds with percentages that make 100, such as [['Bonsmara',75],['Angus',25]]. An empty list is not known yet, 'Not sure' is a mix nobody knows. */
const BRC=['Afrikaner','Angus','Beefmaster','Bonsmara','Brahman','Brangus','Charolais','Drakensberger','Hereford','Limousin','Nguni','Santa Gertrudis','Simbra','Simmentaler','Sussex'],UNK='Not sure';
const brAll=()=>[...new Set([...FARM.breeds,...BRC])],pct=p=>`${Math.round(p*10)/10}%`,brS=b=>[...b].sort((x,y)=>y[1]-x[1]);
/* the short name for a list and the full one for the card */
const brN=b=>!b?.length?'':b.length==1?b[0][0]==UNK?'Mixed':b[0][0]:b.length>2?brS(b).find(x=>x[0]!=UNK)[0].replace(/ cross$/,'')+' cross':brS(b).slice(0,2).map(x=>x[0]==UNK?'not known':x[0]).join(' × '),brL=b=>b?.length>1?brS(b).map(x=>`${pct(x[1])} ${x[0]==UNK?'not known':x[0]}`).join(', '):'';
const FR={50:'½',75:'¾',25:'¼',87.5:'⅞',12.5:'⅛',37.5:'⅜',62.5:'⅝'},brC=b=>b.length==1?b[0][0]==UNK?'Mixed, not sure':b[0][0]:brS(b).map(x=>`${FR[x[1]]||pct(x[1])} ${x[0]==UNK?'not known':x[0]}`).join(', ');
const anN=(k,b)=>brN(b)?`${brN(b)} ${k.toLowerCase()}`:up(k),setBr=(t,b)=>{const a=H[t],k=/heifer calf|bull calf/i.exec(a.n)?.[0]||kd(t)||'Animal';a.br=b;a.n=anN(k,b)};
/* a calf gets half of each parent */
const brMix=(m,f)=>{const o={};for(const[l,h]of[[m,!0],[f,!1]])for(const[b,p]of l?.length?l:[[UNK,100]])o[b]=(o[b]||0)+p/2;const e=Object.entries(o);return e.length==1&&e[0][0]==UNK?[]:e};
const brOf=t=>H[t].br||(H[t].br=(b=>b?[[b,100]]:[])(BRC.find(b=>H[t].n.startsWith(b+' '))));
/* where a breed is asked. Once an animal has a breed it stays, so only an animal without one can still get it. */
const BT={tp:{g:()=>S.tp.br,s:b=>{S.tp.br=b}},qa:{g:()=>S.qa.br,s:b=>{S.qa.br=b}},io:{g:()=>S.io.br,s:b=>{S.io.br=b}},an:{g:()=>brOf(S.brt),s:b=>{const t=S.brt,x=snap();setBr(t,b);H[t].ev.unshift({d:TD,x:'Breed added',v:brL(b)||brN(b)});S.un={t,msg:`${t} is ${esc(brC(b))}`,b:x}}},cv:{g:()=>calfB(),s:b=>{S.io.cb=b}}};
const noBr=b=>!b?.length||b.length==1&&b[0][0]==UNK,brRow=k=>{const c=BT[k].g()||[];return`<button class="gv" style="height:auto;min-height:48px;margin-bottom:12px" data-do="brs" data-w="${k}"><span style="flex:1">${esc(brC(c.length?c:[[ 'Choose',100]]))}</span>${c.length?'<u>Change</u>':RT}</button>`};
/* a bar with the share of each breed */
const BC=['#4d6332','#c08a2e','#9c4a2f','#6d93a8'],brBar=b=>b.length?`<span class="bbar">${brS(b).map((x,i)=>`<i style="flex:${x[1]};background:${x[0]==UNK?'repeating-linear-gradient(45deg,#d7ded0 0 5px,#fff 5px 10px)':BC[i%4]}"></i>`).join('')}</span>`:'';
/* the breed is a bar of eight parts. One tap makes it all one breed, and a second breed takes half. */
const F6=()=>[...new Set([...(FARM.breeds.length?FARM.breeds:['Bonsmara','Nguni','Angus','Brahman'])])].slice(0,6),BU='#c9d1be',bdC=(b,i)=>b==UNK?BU:BC[i];
const bdH=()=>{const p=S.bd.p,has=b=>p.some(x=>x[0]==b),c=p.flatMap(([b,n],i)=>Array(n).fill(bdC(b,i))),l=[...F6().filter(b=>!has(b)).map(b=>[b,b]),['+','Another'],...(has(UNK)?[]:[[UNK,p.length?'Not known':'Not sure']])];
 return`<div class="b8">${[...Array(8)].map((_,i)=>`<i ${c[i]?`style="background:${c[i]}"`:''}></i>`).join('')}</div>${p.map(([b,n],i)=>`<div class="b8r"><i style="background:${bdC(b,i)}"></i><b>${esc(b==UNK?'Not known':b)}</b><span>${n==8?'All':FR[n*12.5]}</span><button class="ib" data-do="bdn" data-i="${i}" data-v="-1" aria-label="Less ${esc(b)}" ${p.length<2?'disabled':''}>${mi(22)}</button><button class="ib" data-do="bdn" data-i="${i}" data-v="1" aria-label="More ${esc(b)}" ${n>7?'disabled':''}>${ic('<path d="M12 6v12M6 12h12"/>',22)}</button></div>`).join('')}${p.length<4?PH4(p.length?'Add a breed':'Tap a breed')+`<div class="ch brr">${l.map(([v,n])=>`<button data-do="bdp" data-v="${esc(v)}">${esc(n)}</button>`).join('')}</div>`:''}`};
const bdB=()=>S.bd.p.map(([b,n])=>[b,n*12.5]),bdOpen=b=>{const c=b?.length?b:[];S.bd={p:c.every(y=>y[1]%12.5==0)?c.map(y=>[y[0],y[1]/12.5]):[]};S.sh='brd'};
Object.assign(SHEET,{
 brd:()=>{const m=S.bd.p.length?'':'Tap a breed',x=m?'':brC(bdB());return H4(S.bw=='an'?`Breed of ${esc(S.brt)}`:'Breed')+(m?'':'<button class="s bdz" data-do="bdz">Clear</button>')+bdH()+`<button class="p" style="width:100%;margin-top:14px" data-do="bdok" ${m?'disabled':''}>${m||(x=='Mixed, not sure'?'Save as not sure':`Use ${esc(x)}`)}</button><button class="s" style="width:100%;margin-top:4px" data-do="brx">Cancel</button>`},
 bro:()=>H4('Another breed')+`<div class="ch c2">${brAll().filter(b=>!F6().includes(b)).map(b=>`<button data-do="bdp" data-v="${esc(b)}">${esc(b)}</button>`).join('')}</div><div class="adb" style="margin-top:12px"><input class="tin" data-tx="nb" aria-label="Another breed" placeholder="Or type the breed" maxlength="24" autocomplete="off" value="${esc(S.nb1||'')}"><button class="s o" data-do="brt2">Use</button></div><button class="s" style="width:100%;margin-top:8px" data-do="bdb">Back</button>`
});
const brSet=b=>{const w=S.bw,s=S.bk;for(const[x]of b)for(const y of x.replace(/ cross$/,'').split(' × '))if(y!=UNK&&!FARM.breeds.includes(y))FARM.breeds.push(y);BT[w].s(b);S.sh=w=='an'?'':s||'';if(w=='an')prog()};
/* a new breed takes half of the largest, so two breeds start as half and half */
const bdAdd=b=>{const p=S.bd.p;if(p.some(x=>x[0]==b))return;if(!p.length){p.push([b,8]);return}const g=p.reduce((x,y)=>y[1]>x[1]?y:x),n=Math.max(1,Math.floor(g[1]/2));g[1]-=n;p.push([b,n])};
Object.assign(act,{
 brs(d){S.bw=d.w;S.bk=S.sh;bdOpen(BT[d.w].g())},brx(){S.sh=S.bk||''},bdb(){S.sh='brd'},
 bdp(d){if(d.v=='+'){S.nb1='';S.sh='bro';return}bdAdd(d.v);if(S.sh=='brd')return soft();S.sh='brd'},
 bdn(d){const p=S.bd.p,i=+d.i,n=+d.v,o=p.filter((_,k)=>k!=i),g=n>0?o.reduce((x,y)=>y[1]>x[1]?y:x):o[0];p[i][1]+=n;g[1]-=n;S.bd.p=p.filter(x=>x[1]>0);return soft()},
 bdz(){S.bd.p=[];return soft()},
 brt2(){const b=up1(S.nb1);if(b)act.bdp({v:b})},bdok(){if(S.bd.p.length)brSet(bdB())},
 bropen(d){S.brt=d.t;S.bw='an';S.bk='';bdOpen(noBr(brOf(d.t))?[]:brOf(d.t))}
});
/* the calf: half of the mother and half of the father, until someone says otherwise */
const calfB=()=>S.io.cb||(S.io.mo?brMix(brOf(S.io.mo),S.io.fa&&S.io.fa!='-'?brOf(S.io.fa):null):[]);
const birthX=()=>{const f=S.io,bl=herdAll().filter(t=>kd(t)=='Bull').slice(0,8),b=calfB(),pr=(n,t)=>`<div class="prb"><span>${n}</span><b>${t&&t!='-'?esc(brC(brOf(t)))||'Not known':'Not known'}</b></div>`;return iln('Father',`<div class="ch c2">${bl.map(t=>`<button data-do="ifa" data-v="${t}" aria-pressed="${f.fa==t}">${t}<small>${esc(brN(brOf(t)))}</small></button>`).join('')}<button data-do="ifa" data-v="-" aria-pressed="${f.fa=='-'}">Not known</button></div>`)+(f.mo?iln('Breed',`${brBar(b)}<b class="cbr">${esc(brC(b))||'Not known yet'}</b>${f.cb?'':`${pr('Mother',f.mo)}${pr('Father',f.fa)}<span class="nt">Half of each share</span>`}<button class="s o" style="width:100%;margin-top:8px" data-do="brs" data-w="cv">Something else</button>`):'')};
Object.assign(act,{ifa(d){S.io.fa=S.io.fa==d.v?'':d.v;S.io.cb=null;return softI()}});
