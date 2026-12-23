/* adding cattle by tag, and sorting a herd that has no groups yet */
COL.w=['#fff','#8c9a78','#1D2414'];
const F=()=>0,FS={hide:false},CN={b:'Blue',y:'Yellow',g:'Green',w:'White'};
const campAdd=c=>{c=(c||'').trim();if(c&&c!='No camp'&&!CP.includes(c))CP.push(c);CPN.length=0;CPN.push(...CP,'No camp')};
const newC=()=>`<input data-gcn aria-label="Name of the camp" placeholder="${CP.length?'A new camp, or choose':'Name of the camp, if any'}" maxlength="16" autocomplete="off" value="${esc(S.gcn||'')}">`;
const begin=()=>{const n=herdAll().length,g=Object.keys(GR).length,w=noG().length;if(FS.hide||n&&g&&!w)return'';const r=(y,d,b,x)=>`<button class="gl" data-do="${d}"><span class="c0 ${y?'y':''}">${y?ck(17):''}</span><span><b>${b}</b>${x?`<small>${x}</small>`:''}</span>${RT}</button>`;
 return`${gp('Set up the farm')}<div class="bg0">${r(n,'src0',n?'Add more cattle':'Add your cattle',n?`${n} in the herd`:'Type the tags, or load a list')}${n?r(0,'gnone','Put them in groups',g?`${w} without a group`:'If you work with groups'):''}</div>${n?'<button class="adr" data-do="fhide">Hide this list</button>':''}`};
const like2=t=>herdAll().filter(y=>y!=t&&y.replace(/^0+/,'').toUpperCase()==t.replace(/^0+/,'')),low=x=>x.toLowerCase();
const VK=()=>opt.ty;
/* one typed tag: a known animal goes into the group, a new number becomes a new animal, a number twice is refused */
const tySt=(x=S.tp.s)=>{const T=S.tp,t=TG1(x),h=used(t);if(T.re){if(!t||t==T.re)return{x:'Type the right number',no:1};if(h)return{x:`${h} is already in the herd`,no:1};const k=like2(t).filter(y=>y!=T.re);return{x:`Change ${T.re} to ${t}`,at:H[T.re].n,w:k.length?`${k.join(', ')} is also in the herd`:''}}if(!t)return{x:'Type a tag',no:1};if(h){const a=H[h];if(a.out)return{x:`${h} left the herd`,no:1};if(!T.g)return{x:`${h} is already in the herd`,no:1};if(a.g==T.g)return{x:`${h} is already in ${esc(gn(T.g))}`,no:1};return{x:`Put ${h} in ${esc(gn(T.g))}`,h,w:a.g?`Now in ${esc(gn(a.g))}`:'',at:a.n}}const k=like2(t);return{x:`Add ${t} as a new ${low(T.kind)}`,w:k.length?`${k.join(', ')} is also in the herd`:'',nw:1}};
const nextT=()=>{const l=S.tp.l[0]?.t,m=/^(.*?)(\d+)$/.exec(l||'');if(!m||S.tp.s||S.tp.g||S.tp.re)return'';const n=m[1]+String(+m[2]+1).padStart(m[2].length,'0');return used(n)?'':n};
const padK=()=>{const T=S.tp,ks=T.abc?[...'ABCDEFGHIJKLMNOPQRSTUVWXYZ-']:[1,2,3,4,5,6,7,8,9];return`<div class="kp ${T.abc?'az':''}">${ks.map(k=>`<button data-do="tyk" data-v="${k}">${k}</button>`).join('')}${T.abc?'<button class="w" data-do="tya">123</button>':`<button class="w" data-do="tya">ABC</button><button data-do="tyk" data-v="0">0</button><button data-do="tyk" data-v="del" aria-label="Delete">${DL}</button>`}</div>`};
const ok1=()=>{const a=tySt();return`<div class="act"><button class="p" data-do="tyok" ${a.no?'disabled':''}>${a.x}</button></div>`};
const fresh=(t,c,w)=>{const o=H[t];H[t]={c};const x=tag(t,w);if(o)H[t]=o;else delete H[t];return x};
const tyb=()=>{const T=S.tp;return`<button class="tyb" ${T.re?'disabled':'data-do="tys"'}><span>${T.re?`${H[T.re].n}, ${low(CN[H[T.re].c])} tag`:T.g?`Into ${esc(gn(T.g))}`:`${T.kind}, ${low(CN[T.col])} tag`}</span>${T.re?'':'<u>Change</u>'}</button>`};
const rowsT=()=>S.tp.l.map((x,i)=>`<button class="tyn ${i?'':'now'}" data-do="tyr" data-t="${x.t}">${tag(x.t,50)}<span><b>${esc(H[x.t].n)}</b><small>${x.m}</small></span>${RT}</button>`).join('');
const TY={
 /* details once, then only numbers */
 A:{b:()=>`${tyb()}<div class="scr" data-keep="ty">${rowsT()||'<p class="mt" style="padding:20px 18px">Each tag is saved as you add it</p>'}</div>`,
  p(){const T=S.tp,a=tySt(),n=nextT(),nt=a.w||a.at;return`<div class="tpb"><b>${esc(T.s)||'<i>Tag</i>'}</b>${n?`<button class="s" data-do="tyk" data-v="${n}">${n}</button>`:''}</div>${nt?`<span class="nt" ${a.at&&!a.w?'style="color:var(--c-quiet);font-weight:400"':''}>${a.at?a.at+(a.w?'. '+a.w:''):a.w}</span>`:''}${padK()}${ok1()}`}},
 /* one large tag that fills in, with everything about it in sight */
 B:{b(){const T=S.tp,t=TG1(T.s),a=tySt(),h=t&&used(t);return`${tyb()}<div class="bt">${h?tag(h,138):fresh(t||' ',T.re?H[T.re].c:T.col,138)}<p class="${a.w||a.no&&t?'sk':''}">${a.no&&t?(H[h]?.g==T.g&&T.g?'Already in this group':'Already in the herd'):a.at?a.at+(a.w?'. '+a.w:''):a.w||(t?'New in the herd':T.l.length?'':'Type the number on the tag')}</p></div><div class="scr" data-keep="ty">${T.l.length?`<p class="gh" style="position:static">${T.g?'Put in':'Added'}<span>${T.l.length}</span></p>`:''}${rowsT()}</div>`},p:()=>padK()+ok1()},
 /* all the numbers in one go, saved together */
 C:{b(){const T=S.tp,w=T.q.map(t=>({t,a:tySt(t)})).filter(x=>x.a.no||x.a.w);return`${tyb()}<div class="scr" data-keep="ty"><div class="pp">${T.q.map(t=>{const a=tySt(t);return`<button class="${a.no?'no':a.w?'w':''}" data-do="tyq" data-t="${t}">${t}</button>`}).join('')}<b>${esc(T.s)}</b></div>${w.map(x=>`<p class="pw ${x.a.no?'no':''}"><b>${x.t}</b> ${x.a.no?(T.g?'is already in this group':'is already in the herd'):x.a.w}</p>`).join('')}${T.g&&T.q.some(t=>tySt(t).nw)?`<p class="pw"><b>${T.q.filter(t=>tySt(t).nw).join(', ')}</b> not in the herd yet</p>`:''}${rowsT()}</div>`},
  p(){const T=S.tp;if(T.re)return padK()+ok1();const n=T.q.filter(t=>!tySt(t).no).length,s=TG1(T.s);return`${padK()}<div class="act two2"><button class="s o" data-do="tyn" ${s?'':'disabled'}>Next tag</button><button class="p" data-do="tyall" ${n||s?'':'disabled'}>${T.g?'Put in':'Add'} ${n+(s&&!T.q.includes(s)&&!tySt(s).no?1:0)||''}</button></div>`}}};
Object.assign(view,{typ:()=>{const T=S.tp,v=TY[VK()];return`<div class="hd bk"><button class="ib" data-do="tyx" aria-label="Back">${BK}</button><h3>${T.re?`Not ${esc(T.re)}`:T.g?esc(gn(T.g)):'Add cattle'}</h3><span class="stp">${T.g?`${noG().length} left`:`${T.n} added`}</span></div><div class="tyv v${VK()}">${v.b()}</div><div class="tpd">${v.p()}</div>`}});
const softT=()=>{const v=TY[VK()];if(VK()!='A'){const n=cur.querySelector('.tyv .scr'),y=n.scrollTop,x=n.querySelector('.bl')?.scrollLeft;cur.querySelector('.tyv').innerHTML=v.b();const m=cur.querySelector('.tyv .scr');m.scrollTop=VK()=='C'?m.scrollHeight*(S.tp.l.length?0:1):y;if(x)m.querySelector('.bl').scrollLeft=x}cur.querySelector('.tpd').innerHTML=v.p();lock=0;return 1};
const pk=(d,l,c,s='')=>`<div class="ch ${s}" style="margin-bottom:12px">${l.map(([v,x])=>`<button data-do="${d}" data-v="${v}" aria-pressed="${c==v}">${esc(x)}</button>`).join('')}</div>`,PH4=x=>`<p style="font-weight:700;margin-bottom:6px">${x}</p>`;
Object.assign(SHEET,{
 tys:()=>{const T=S.tp,g=Object.keys(GR);return T.g?H4('Which group?')+g.map(x=>`<button class="pk" role="radio" data-do="tyg" data-v="${x}" aria-checked="${x==T.g}"><b>${esc(gn(x))}</b><small>${many(inG(x).length)}</small></button>`).join('')+CL('Close'):H4('For the next tags')+PH4('Kind')+pk('tyset',KS.map(k=>[k,k]),T.kind)+PH4('Tag colour')+pk('tyc',Object.entries(CN),T.col)+B1('shx','Done')},
 tyr:()=>H4(esc(S.tr))+B1('tyre','Type the tag again')+B1('tyrm',S.tp.l.find(x=>x.t==S.tr)?.o?`Take it out of ${esc(gn(S.tp.g))}`:'Remove it','s o')+CL('Close'),
 tyl:()=>H4(`${S.tp.q.length+(S.tp.s?1:0)} tag${S.tp.q.length+(S.tp.s?1:0)>1?'s':''} not saved`)+B1('tyall','Save now')+B1('tylx','Throw away','s o')+CL('Keep typing'),
 gadd:()=>H4(`Which cattle are in ${esc(gn(S.gp))}?`)+B1('tyin','Type the tags')+B1('gtick','Tick them in the list','s o')+CL('Later'),
 gsort:()=>H4(`${many(noG().length)} without a group`)+B1('gty2','Type the tags, group by group')+B1('gtk2','Tick them in the list','s o')+B1('gnew','New group','s o')+CL('Close'),
 qa:()=>{const q=S.qa,k=like2(q.t);return H4(`Add ${esc(q.t)}?`)+(k.length?`<p class="sk" style="font-weight:600;margin-bottom:10px">${k.join(', ')} is also in the herd</p>`:'')+PH4('Kind')+pk('qak',KS.map(x=>[x,x]),q.kind)+PH4('Tag colour')+pk('qac',Object.entries(CN),q.col||'b')+B1('qaok',`Add ${esc(q.t)} and record`)+B1('qab','It was bought','s')+CL('Cancel')}});
const goS=(p,back)=>{S.sh='';S.un=null;S.y=0;S.tag=null;S.back=!!back;S.pg=p};
const home1=act.home,put1=x=>{const T=S.tp;if(T.re){const o=T.re,t=TG1(x);H[t]=H[o];delete H[o];H[t].ev.unshift({d:TD,x:'Tag put right',v:'Typed as '+o});const l=T.l.find(y=>y.t==o);l.t=t;l.m='Changed from '+o;T.re='';logIt(TD,`${o} changed to ${t}`,'',[]);return t}const a=tySt(x),t=a.h||TG1(x),b=snap();if(a.h){const q=H[t],was=q.g;q.g=T.g;q.ev.unshift({d:TD,x:'Put in '+gn(T.g),v:was&&GR[was]?'From '+gn(was):''})}else joins(t,T.kind,T.g,{d:TD,x:'Added by hand',v:''},{c:T.col});logIt(TD,`${t} ${a.h?'put in '+gn(T.g):'added'}`,'',T.g?[T.g]:[]);T.l.unshift({t,o:!!a.h,m:a.h?'Now in '+esc(gn(T.g)):`Added${T.g?' to '+esc(gn(T.g)):''}`,was:a.h?JSON.parse(b).H[t].g:''});T.n++;return t};
const undo2=t=>{const T=S.tp,i=T.l.findIndex(x=>x.t==t),x=T.l[i];if(x.o){H[t].g=x.was;H[t].ev.shift()}else delete H[t];T.l.splice(i,1);T.n--};
Object.assign(act,{
 gty2(){S.tb=S.pg;const b=S.pg;S.gp=Object.keys(GR).at(-1);act.typ();S.tp.g=S.gp;S.tb=b},
 fhide(){FS.hide=true},
 typ(){const o=S.tp||{};S.tp={kind:o.kind||'Cow',col:o.col||'b',g:'',s:'',abc:false,l:[],n:0,q:[]};S.tb=S.pg;goS('typ')},tyin(){const g=S.gp;act.typ();S.tp.g=g;S.tb='group'},
 tyx(){if(S.tp.re){S.tp.re=S.tp.s='';return}if(S.tp.q.length||VK()=='C'&&TG1(S.tp.s)&&!tySt().no){S.sh='tyl';return}const b=S.tb;goS(b=='group'&&GR[S.gp]?'group':b=='herd'||b=='groups'?b:'home',1)},tylx(){S.tp.q=[];S.tp.s='';act.tyx()},
 tyk(d){const T=S.tp,v=d.v;T.s=v=='del'?T.s.slice(0,-1):v.length>1?v:(T.s+v).slice(0,8);return softT()},tya(){S.tp.abc=!S.tp.abc;return softT()},
 tys(){S.sh='tys'},tyset(d){S.tp.kind=d.v;return S.sh?soft():softT()},tyc(d){S.tp.col=d.v;return S.sh?soft():softT()},tyg(d){S.tp.g=d.v;S.tp.l=[];if(S.sh){S.sh='';return}return softT1()},
 tyok(){put1(S.tp.s);S.tp.s='';S.tp.abc=false;S.top=true;dg();prog()},
 tyn(){const T=S.tp,t=TG1(T.s);if(t&&!T.q.includes(t))T.q.push(t);T.s='';return softT()},tyq(d){const T=S.tp;T.q=T.q.filter(t=>t!=d.t);T.s=d.t;return softT()},
 tyall(){const T=S.tp,s=TG1(T.s);if(s&&!T.q.includes(s))T.q.push(s);T.s='';S.sh='';const ok=T.q.filter(t=>!tySt(t).no);T.q=T.q.filter(t=>tySt(t).no);ok.forEach(put1);S.top=true;dg();prog()},
 tyr(d){S.tr=d.t;S.sh='tyr'},tyre(){const T=S.tp;if(T.l.find(x=>x.t==S.tr).o)undo2(S.tr);else T.re=S.tr;T.s=S.tr;S.sh='';dg();prog()},tyrm(){undo2(S.tr);S.sh='';dg();prog()},
 qak(d){S.qa.kind=d.v;return soft()},qac(d){S.qa.col=d.v;return soft()},qab(){const t=S.qa.t;S.sh='';S.find=null;act.io({v:'buy'});Object.assign(S.io,{ses:1,tag:t,g:S.sg[0]||''})},
 qaok(){const q=S.qa,b=snap(),t=q.t;joins(t,q.kind,q.g,{d:TD,x:'Added by hand',v:'In a session'},{c:q.col||'b'});logIt(TD,`${t} added`,'',q.g?[q.g]:[]);ALL=[...ALL,t].sort();N=ALL.length;S.r[t]={};S.sh='';S.find=null;go(t);S.un={t,msg:`${esc(t)} added`,b}},
 home(){home1();S.sh=''},gnok(){const b=snap(),g=mkG(S.gt,S.gc);S.sh='';logIt(TD,`${gn(g)} made`,GR[g]=='No camp'?'':`In ${GR[g]}`,[g]);act.gopen({v:g});S.gb='groups';if(noG().length)S.sh='gadd';else S.un={t:'',msg:`${esc(gn(g))} made`,b};dg();prog()}
});
const softT1=()=>{cur.querySelector('.hd h3').textContent=gn(S.tp.g);return softT()};
Object.assign(SHEET,{src0:()=>H4('Add cattle')+B1('typ','Type the tags')+B1('pickf','From an Excel list','s o')+CL('Close')});Object.assign(act,{src0(){S.sh='src0'}});
const dg=()=>{};
