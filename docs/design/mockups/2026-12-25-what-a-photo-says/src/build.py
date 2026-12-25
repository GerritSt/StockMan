import base64,json
r=lambda f:open(f).read()
img=lambda f:'data:image/jpeg;base64,'+base64.b64encode(open(f,'rb').read()).decode()
js=r('app.js').replace('/*PHOTOS*/',json.dumps({k:img(k+'.jpg') for k in('notes','vet','vaccine','cow','herd','gate','farm')}))
t=r('page.html').replace('/*PLAN*/','https://claude.ai/artifact/TGCFpGqJadxHGLofqtf1An').replace('{{css}}',r('base.css')+r('rounds.css')+r('camera.css')).replace('{{script}}',js)
open('../index.html','w').write(t);print(len(t))
