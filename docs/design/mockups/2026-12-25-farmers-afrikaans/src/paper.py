import json,html
d=json.load(open('data.json'));e=html.escape
row=lambda w:f"<tr><td class=en>{e(w['en'])}</td><td class=w><b>{e(w['word'])}</b>{'<i>nog onseker</i>' if w.get('sure')==0 else ''}</td><td>{e(', '.join(w.get('other') or []))}</td><td class=ln></td></tr>"
h="<tr><th>In Engels</th><th>Voorstel</th><th>Ander woorde</th><th>Ons sê</th></tr>"
b=''.join(f"<section><h2>{e(p['name'])}</h2><table>{h}{''.join(map(row,p['words']))}</table></section>" for p in d['parts'])
s=''.join(f"<tr><td class=en>{e(l['en'])}</td><td colspan=2><b>{e(l['word'])}</b>{'<br><small>'+e(l['note'])+'</small>' if l['note'] else ''}</td><td class=ln></td></tr>" for l in d['lines'])
sure=', '.join(e(w['word'].lower()) for w in d['sure'])
open('paper.html','w').write(f"""<!DOCTYPE html><html lang=af><meta charset=utf-8><title>StockMan se plaaswoorde</title><style>
@page{{size:A4;margin:14mm 14mm 15mm}}*{{box-sizing:border-box}}body{{font:11pt/1.3 Roboto,Arial,sans-serif;margin:0;color:#111}}h1{{font-size:23pt;margin:0 0 3mm;line-height:1.1}}h2{{font-size:13pt;margin:5mm 0 .5mm;break-after:avoid}}p{{margin:0 0 2mm}}
table{{width:100%;border-collapse:collapse;table-layout:fixed}}td,th{{border-bottom:.3mm solid #999;text-align:left;padding:1.2mm 2mm 1.2mm 0;height:8.6mm;vertical-align:middle}}th{{height:auto;font-size:9pt;font-weight:500;color:#444;border-bottom:.5mm solid #111}}
th:nth-child(1){{width:24%}}th:nth-child(2){{width:25%}}th:nth-child(3){{width:23%}}tr{{break-inside:avoid}}.en{{color:#444;font-size:10pt}}.w b{{font-size:12pt}}.w i{{display:block;font-size:8.5pt;font-style:normal;color:#444}}small{{color:#444}}.ln{{border-bottom:.5mm solid #111}}.wr{{border-bottom:.3mm solid #777;height:9mm}}</style>
<h1>Hoe sê julle dit op die plaas?</h1><p>Omkring die woord wat julle gebruik. Sê julle iets anders, skryf dit in die laaste kolom. Is die voorstel reg, merk dit af.</p>
<p>Naby watter dorp boer jy? ______________________________</p>{b}
<section><h2>Hierdie sinne moet presies reg wees</h2><p>Hulle gaan oor medisyne en slag. Lees elkeen stadig. Skryf reg of sê dit beter.</p><table><tr><th>In Engels</th><th>Voorstel</th><th></th><th>Reg, of sê dit so</th></tr>{s}</table></section>
<section><h2>Hierdie is seker reg</h2><p>Trek ’n streep deur wat verkeerd is: {sure}.</p></section>
<section><h2>Watter woorde kort nog?</h2><div class=wr></div><div class=wr></div><div class=wr></div><div class=wr></div></section></html>""")
