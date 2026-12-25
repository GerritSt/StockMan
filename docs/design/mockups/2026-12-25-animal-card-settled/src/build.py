"""Run from this folder: python3 build.py. Writes ../index.html with the photos inside."""
import re
ph=open('../../2026-12-24-fourth-review/src/photos.css').read()
hero=re.search(r'--hero:url\([^)]+\)',ph)[0]; p1=re.search(r'--p1:url\([^)]+\)',ph)[0]
t=open('page.html').read().replace('{{script}}',open('app.js').read()).replace('/* the phone */','/* the phone */\n#ph{'+hero+';'+p1+'}',1)
open('../index.html','w').write(t); print(len(t))
