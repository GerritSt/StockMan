import json,words as w
d={"parts":[{"name":n,"words":[dict(zip(("id","en","word","other","note","src","sure"),x)) for x in ws]} for n,ws in w.PARTS],
"sure":[{"id":a,"en":b,"word":c} for a,b,c in w.SURE],"lines":[dict(zip(("id","en","word","note"),x)) for x in w.LINES]}
s=json.dumps(d,ensure_ascii=False,indent=0).replace("<","\\u003c")
open("../index.html","w").write(open("page.html").read().replace("{{data}}",s).replace("{{script}}",open("app.js").read()))
json.dump(d,open("data.json","w"),ensure_ascii=False)
