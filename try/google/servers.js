const http=require('http');
// stand-in for Google
let who={email:'dora@example.com',name:'Dora Google',sub:'g-1'},cancel=false;
http.createServer((q,r)=>{const u=new URL(q.url,'http://x');const j=o=>{r.setHeader('content-type','application/json');r.end(JSON.stringify(o))};
 if(u.pathname=='/who'){who={email:u.searchParams.get('email'),name:u.searchParams.get('name'),sub:u.searchParams.get('sub')};cancel=u.searchParams.get('cancel')=='1';return j(who)}
 if(u.pathname.endsWith('/auth')){const b=k=>{const x=new URL(u.searchParams.get('redirect_uri'));x.searchParams.set('state',u.searchParams.get('state'));x.searchParams.set(...k);return x.href.replace(/&/g,'&amp;')};
  r.setHeader('content-type','text/html');return r.end(`<!doctype html><meta name=viewport content="width=device-width"><body style="font:22px sans-serif;padding:30px"><h1>Stand-in for Google</h1><p><a href="${b(['code','c'])}">Choose Dora</a><p><a href="${b(['error','access_denied'])}">Cancel choosing</a>`)}
 if(u.pathname.endsWith('/token'))return j({access_token:'t',token_type:'bearer',expires_in:3600});
 if(u.pathname.endsWith('/userinfo'))return j({...who,email_verified:true});
 r.writeHead(404);r.end()}).listen(9001);
// hosted-like front: /auth/v1 -> gotrue; port 9002 real google, 9003 google played by the stand-in
for(const [port,sw] of [[9003,true]])http.createServer((q,r)=>{console.log(q.method,q.url);if(q.url.includes('/rpc/my_farms')){r.setHeader('content-type','application/json');return r.end('[]')}let p=q.url.replace('/auth/v1','');if(sw)p=p.replace('provider=google','provider=keycloak');
 const o=http.request({port:9999,host:'127.0.0.1',path:p,method:q.method,headers:q.headers},a=>{r.writeHead(a.statusCode,a.headers);a.pipe(r)});o.on('error',e=>{console.log(e.message);r.writeHead(503);r.end()});q.pipe(o)}).listen(port);
