base=open('base.css').read()
t=open('page.html').read().replace('{{base}}',base).replace('{{script}}',open('app.js').read())
open('../index.html','w').write(t); print(len(t))
