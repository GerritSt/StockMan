import base64,json
r=lambda f:open(f).read()
img=lambda f:'data:image/jpeg;base64,'+base64.b64encode(open(f,'rb').read()).decode()
js=r('app.js').replace('/*PHOTOS*/',json.dumps({k:img(k+'.jpg') for k in('page','label','gate')})).replace('/*POS*/',r('pos.json'))
t=r('page.html').replace('{{css}}',r('base.css')+r('rounds.css')+r('photo.css')).replace('{{script}}',js)
open('../index.html','w').write(t);print(len(t))
