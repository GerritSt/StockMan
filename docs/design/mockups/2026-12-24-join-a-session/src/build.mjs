// Joins the parts into ../index.html. Run: node build.mjs
import { readFileSync, readdirSync, writeFileSync } from 'node:fs';

const here = new URL('.', import.meta.url);
const read = (name) => readFileSync(new URL(name, here), 'utf8');
const parts = readdirSync(here).filter((name) => /^\d.*\.js$/.test(name)).sort((a, b) => parseInt(a) - parseInt(b));
const page = read('page.html')
  .replace('{{styles}}', () => read('photos.css') + read('look.css'))
  .replace('{{scripts}}', () => parts.map(read).join(''));

writeFileSync(new URL('../index.html', here), page);
console.log(`index.html, ${Math.round(page.length / 1024)} KB from ${parts.length} parts`);
