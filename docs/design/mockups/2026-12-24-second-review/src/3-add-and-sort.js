/* adding cattle by tag, and sorting a herd that has no groups yet */
COL.w=['#fff','#8c9a78','#1D2414'];
const F=()=>0,FS={hide:false},CN={b:'Blue',y:'Yellow',g:'Green',w:'White'};
const campAdd=c=>{c=(c||'').trim();if(c&&c!='No camp'&&!CP.includes(c))CP.push(c);CPN.length=0;CPN.push(...CP,'No camp')};
const newC=()=>`<input data-gcn aria-label="Name of the camp" placeholder="${CP.length?'A new camp, or choose':'Name of the camp, if any'}" maxlength="16" autocomplete="off" value="${esc(S.gcn||'')}">`;
const begin=()=>{const n=herdAll().length,g=Object.keys(GR).length,w=noG().length;if(FS.hide||n&&g&&!w)return'';const r=(y,d,b,x)=>`<button class="gl" data-do="${d}"><span class="c0 ${y?'y':''}">${y?ck(17):''}</span><span><b>${b}</b>${x?`<small>${x}</small>`:''}</span>${RT}</button>`;
 return`${gp('Set up the farm')}<div class="bg0">${r(n,'src0',n?'Add more cattle':'Add your cattle',n?`${n} in the herd`:FARM.lite?'Type the tags':'Type the tags, or load a list')}${n?r(0,'gnone','Put them in groups',g?`${w} without a group`:'If you work with groups'):''}</div>${n?'<button class="adr" data-do="fhide">Hide this list</button>':''}`};
const like2=t=>herdAll().filter(y=>y!=t&&y.replace(/^0+/,'').toUpperCase()==t.replace(/^0+/,'')),low=x=>x.toLowerCase();
/* one typed tag: a known animal goes into the group, a new number becomes a new animal, a number twice is refused */
const tySt=(x=S.tp.s)=>{const T=S.tp,t=TG1(x),h=used(t);if(T.re){if(!t||t==T.re)return{x:'Type the right number',no:1};if(h)return{x:`${h} is already in the herd`,no:1};const k=like2(t).filter(y=>y!=T.re);return{x:`Change ${T.re} to ${t}`,at:H[T.re].n,w:k.length?`${k.join(', ')} is also in the herd`:''}}if(!t)return{x:'Type a tag',no:1};if(h){const a=H[h];if(a.out)return{x:`${h} left the herd`,no:1};if(!T.g)return{x:`${h} is already in the herd`,no:1};if(a.g==T.g)return{x:`${h} is already in ${esc(gn(T.g))}`,no:1};return{x:`Put ${h} in ${esc(gn(T.g))}`,h,w:a.g?`Now in ${esc(gn(a.g))}`:'',at:a.n}}const k=like2(t);return{x:`Add ${t} as a new ${low(T.kind)}`,w:k.length?`${k.join(', ')} is also in the herd`:'',nw:1}};
const nextT=()=>{const l=S.tp.l[0]?.t,m=/^(.*?)(\d+)$/.exec(l||'');if(!m||S.tp.s||S.tp.g||S.tp.re)return'';const n=m[1]+String(+m[2]+1).padStart(m[2].length,'0');return used(n)?'':n};
const padK=()=>{const T=S.tp,ks=T.abc?[...'ABCDEFGHIJKLMNOPQRSTUVWXYZ-']:[1,2,3,4,5,6,7,8,9];return`<div class="kp ${T.abc?'az':''}">${ks.map(k=>`<button data-do="tyk" data-v="${k}">${k}</button>`).join('')}${T.abc?'<button class="w" data-do="tya">123</button>':`<button class="w" data-do="tya">ABC</button><button data-do="tyk" data-v="0">0</button><button data-do="tyk" data-v="del" aria-label="Delete">${DL}</button>`}</div>`};
const ok1=()=>{const a=tySt();return`<div class="act"><button class="p" data-do="tyok" ${a.no?'disabled':''}>${a.x}</button></div>`};
const fresh=(t,c,w)=>{const o=H[t];H[t]={c};const x=tag(t,w);if(o)H[t]=o;else delete H[t];return x};
const tyb=()=>{const T=S.tp;return`<button class="tyb" ${T.re?'disabled':'data-do="tys"'}><span>${T.re?`${esc(H[T.re].n)}, ${low(CN[H[T.re].c])} tag`:T.g?`Into ${esc(gn(T.g))}<small>New ones: ${esc(anN(T.kind,T.br))}, ${low(CN[T.col])} tag</small>`:`${esc(anN(T.kind,T.br))}, ${low(CN[T.col])} tag`}</span>${T.re?'':'<u>Change</u>'}</button>`};
const rowsT=()=>S.tp.l.map((x,i)=>`<button class="tyn ${i?'':'now'}" data-do="tyr" data-t="${x.t}">${tag(x.t,50)}<span><b>${esc(H[x.t].n)}</b><small>${x.m}</small></span>${RT}</button>`).join('');
const TY={
 /* one large tag that fills in, with everything about it in sight */
 b(){const T=S.tp,t=TG1(T.s),a=tySt(),h=t&&used(t);return`${tyb()}<div class="bt">${h?tag(h,138):fresh(t||' ',T.re?H[T.re].c:T.col,138)}<p class="${a.w||a.no&&t?'sk':''}">${a.no&&t?(H[h]?.g==T.g&&T.g?'Already in this group':'Already in the herd'):a.at?a.at+(a.w?'. '+a.w:''):a.w||(t?'New in the herd':T.l.length?'':'Type the number on the tag')}</p></div><div class="scr" data-keep="ty">${T.l.length?`<p class="gh" style="position:static">${T.g?'Put in':'Added'}<span>${T.l.length}</span></p>`:''}${rowsT()}</div>`},p:()=>padK()+ok1()};
Object.assign(view,{typ:()=>{const T=S.tp,v=TY;return`<div class="hd bk"><button class="ib" data-do="tyx" aria-label="Back">${BK}</button><h3>${T.re?`Not ${esc(T.re)}`:T.g?esc(gn(T.g)):'Add cattle'}</h3><span class="stp">${T.g?`${noG().length} left`:`${T.n} added`}</span></div><div class="tyv vB">${v.b()}</div><div class="tpd">${v.p()}</div>`}});
const softT=()=>{const n=cur.querySelector('.tyv .scr'),y=n.scrollTop;cur.querySelector('.tyv').innerHTML=TY.b();cur.querySelector('.tyv .scr').scrollTop=y;cur.querySelector('.tpd').innerHTML=TY.p();lock=0;return 1};
const pk=(d,l,c,s='')=>`<div class="ch ${s}" style="margin-bottom:12px">${l.map(([v,x])=>`<button data-do="${d}" data-v="${v}" aria-pressed="${c==v}">${esc(x)}</button>`).join('')}</div>`,PH4=x=>`<p style="font-weight:700;margin-bottom:6px">${x}</p>`;
Object.assign(SHEET,{
 tys:()=>{const T=S.tp;return(T.g?H4('Into which group?')+pk('tyg',Object.keys(GR).map(g=>[g,gn(g)]),T.g,'c3')+'<p class="fh" style="padding:4px 0 10px">A new number becomes</p>':H4('For the next tags'))+PH4('Kind')+pk('tyset',KS.map(k=>[k,k]),T.kind)+PH4('Breed')+brRow('tp')+PH4('Tag colour')+pk('tyc',Object.entries(CN),T.col)+B1('shx',T.n?'Done':'Start with the tags')},
 tyr:()=>H4(esc(S.tr))+B1('tyre','Type the tag again')+B1('tyrm',S.tp.l.find(x=>x.t==S.tr)?.o?`Take it out of ${esc(gn(S.tp.g))}`:'Remove it','s o')+CL('Close'),
 gadd:()=>H4(`Which cattle are in ${esc(gn(S.gp))}?`)+B1('tyin','Type the tags')+B1('gtick','Tick them in the list','s o')+CL('Later'),
 gsort:()=>H4(`${many(noG().length)} without a group`)+B1('gty2','Type the tags, group by group')+B1('gtk2','Tick them in the list','s o')+B1('gnew','New group','s o')+CL('Close'),
 qa:()=>{const q=S.qa,k=like2(q.t);return H4(`Add ${esc(q.t)}?`)+(k.length?`<p class="sk" style="font-weight:600;margin-bottom:10px">${k.join(', ')} is also in the herd</p>`:'')+PH4('Kind')+pk('qak',KS.map(x=>[x,x]),q.kind)+PH4('Breed')+brRow('qa')+PH4('Tag colour')+pk('qac',Object.entries(CN),q.col||'b')+B1('qaok',`Add ${esc(q.t)} and record`)+B1('qab','It was bought','s')+CL('Cancel')}});
const goS=(p,back)=>{S.sh='';S.un=null;S.y=0;S.tag=null;S.back=!!back;S.pg=p};
const home1=act.home,put1=x=>{const T=S.tp;if(T.re){const o=T.re,t=TG1(x);H[t]=H[o];delete H[o];H[t].ev.unshift({d:TD,x:'Tag put right',v:'Typed as '+o});const l=T.l.find(y=>y.t==o);l.t=t;l.m='Changed from '+o;T.re='';logIt(TD,`${o} changed to ${t}`,'',[]);return t}const a=tySt(x),t=a.h||TG1(x),b=snap();if(a.h){const q=H[t],was=q.g;q.g=T.g;q.ev.unshift({d:TD,x:'Put in '+gn(T.g),v:was&&GR[was]?'From '+gn(was):''})}else joins(t,anN(T.kind,T.br),T.g,{d:TD,x:'Added by hand',v:''},{c:T.col,br:T.br});logIt(TD,`${t} ${a.h?'put in '+gn(T.g):'added'}`,'',T.g?[T.g]:[]);T.l.unshift({t,o:!!a.h,m:a.h?'Now in '+esc(gn(T.g)):`Added${T.g?' to '+esc(gn(T.g)):''}`,was:a.h?JSON.parse(b).H[t].g:''});T.n++;return t};
const undo2=t=>{const T=S.tp,i=T.l.findIndex(x=>x.t==t),x=T.l[i];if(x.o){H[t].g=x.was;H[t].ev.shift()}else delete H[t];T.l.splice(i,1);T.n--};
Object.assign(act,{
 gty2(){S.tb=S.pg;const b=S.pg;S.gp=Object.keys(GR).at(-1);act.typ();S.tp.g=S.gp;S.tb=b},
 fhide(){FS.hide=true},
 typ(){const o=S.tp||{};S.tp={kind:o.kind||'Cow',col:o.col||'b',br:o.br||[],g:'',s:'',abc:false,l:[],n:0};S.tb=S.pg;goS('typ');if(!herdAll().length)S.sh='tys'},tyin(){const g=S.gp;act.typ();S.tp.g=g;S.tb='group'},
 tyx(){if(S.tp.re){S.tp.re=S.tp.s='';return}const b=S.tb;goS(b=='group'&&GR[S.gp]?'group':b=='herd'?b:'home',1)},
 tyk(d){const T=S.tp,v=d.v;T.s=v=='del'?T.s.slice(0,-1):v.length>1?v:(T.s+v).slice(0,8);return softT()},tya(){S.tp.abc=!S.tp.abc;return softT()},
 tys(){S.sh='tys'},tyset(d){S.tp.kind=d.v;return soft()},tyc(d){S.tp.col=d.v;return soft()},tyg(d){S.tp.g=d.v;S.tp.l=[];return soft()},
 tyok(){put1(S.tp.s);S.tp.s='';S.tp.abc=false;S.top=true;dg();prog()},
 tyr(d){S.tr=d.t;S.sh='tyr'},tyre(){const T=S.tp;if(T.l.find(x=>x.t==S.tr).o)undo2(S.tr);else T.re=S.tr;T.s=S.tr;S.sh='';dg();prog()},tyrm(){undo2(S.tr);S.sh='';dg();prog()},
 qak(d){S.qa.kind=d.v;return soft()},qac(d){S.qa.col=d.v;return soft()},qab(){const t=S.qa.t;S.sh='';S.find=null;act.io({v:'buy'});Object.assign(S.io,{ses:1,tag:t,g:S.sg[0]||''})},
 qaok(){const q=S.qa,b=snap(),t=q.t;joins(t,anN(q.kind,q.br),q.g,{d:TD,x:'Added by hand',v:'In a session'},{c:q.col||'b',br:q.br||[]});logIt(TD,`${t} added`,'',q.g?[q.g]:[]);ALL=[...ALL,t].sort();N=ALL.length;S.r[t]={};S.sh='';S.find=null;go(t);S.un={t,msg:`${esc(t)} added`,b}},
 home(){home1();S.sh=''},gnok(){const b=snap(),g=mkG(S.gt,S.gc);S.sh='';logIt(TD,`${gn(g)} made`,GR[g]=='No camp'?'':`In ${GR[g]}`,[g]);S.gfrom=S.pg;act.gopen({v:g});S.gb=S.gfrom=='home'?'home':'herd';if(noG().length)S.sh='gadd';else S.un={t:'',msg:`${esc(gn(g))} made`,b};dg();prog()}
});
Object.assign(SHEET,{src0:()=>H4('Add cattle')+B1('typ','Type the tags')+B1('pickf','From an Excel list','s o')+CL('Close')});Object.assign(act,{src0(){if(FARM.lite)return act.typ();S.sh='src0'}});
const dg=()=>{};
