import json,re,words as w
from medicine import MEDICINE
name=lambda s:re.sub(r'[^a-z0-9]+','-',s.lower()).strip('-')[:60]
d={"parts":[{"name":n,"words":[dict(zip(("id","en","word","other","note","src","sure"),x)) for x in ws]} for n,ws in w.PARTS],
"sure":[{"id":a,"en":b,"word":c} for a,b,c in w.SURE],"med":[{"name":n,"lines":[{"id":name(a),"en":a,"word":b,"note":c} for a,b,c in ls]} for n,ls in MEDICINE]}
ids=[l["id"] for p in d["med"] for l in p["lines"]];assert len(ids)==len(set(ids))
s=json.dumps(d,ensure_ascii=False,indent=0).replace("<","\\u003c")
open("../index.html","w").write(open("page.html").read().replace("{{data}}",s).replace("{{script}}",open("app.js").read()))
json.dump(d,open("data.json","w"),ensure_ascii=False)
