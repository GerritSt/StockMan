"""Makes ../index.html from the files beside it."""
import base64
from pathlib import Path
here = Path(__file__).parent
page = (here / 'page.html').read_text()
photo = 'data:image/jpeg;base64,' + base64.b64encode((here / 'farm.jpg').read_bytes()).decode()
for name, text in {'base': (here / 'base.css').read_text(), 'look': (here / 'look.css').read_text(),
                   'words': (here / 'words.js').read_text(), 'script': (here / 'app.js').read_text(), 'farm': photo}.items():
    page = page.replace('{{' + name + '}}', text)
(here.parent / 'index.html').write_text(page)
print(len(page))
