"""Walks the signed files on a phone in the computer, without internet, so nothing reaches the online service."""
import base64, io, json, os, re, subprocess, sys, time
F=os.environ['RUNNER_TEMP']+'/f'; APP='com.svd.stockman.demo'; PAGE=APP+'/com.example.stockman.MainActivity'
DIR=f'/data/data/{APP}/files/stockman'
def adb(*a,raw=False,t=60):
    try: o=subprocess.run(['adb',*a],capture_output=True,timeout=t).stdout
    except subprocess.TimeoutExpired: o=b'(timeout)'
    return o if raw else o.decode('utf8','replace')
sh=lambda c,**k: adb('shell',c,**k)
def nodes():
    for _ in range(3):
        sh('uiautomator dump /sdcard/w.xml'); x=sh('cat /sdcard/w.xml')
        out=[]
        for n in re.findall(r'<node [^>]*>',x):
            g=lambda k:(re.search(rf' {k}="([^"]*)"',n) or [0,''])[1].replace('&#10;',' / ').replace('&amp;','&').replace('&apos;',"'")
            b=[int(v) for v in re.findall(r'\d+',g('bounds'))]
            out.append((g('text') or g('content-desc'),g('resource-id'),g('class'),b,g('clickable')))
        if out: return out
        time.sleep(1)
    return []
def words(n=60):
    seen=[]
    for w,*_ in nodes():
        w=re.sub(r'https?:\S+','',w)
        if w and w not in seen: seen.append(w)
    ALL.append(' | '.join(seen)); print('   ',' | '.join(seen[:n]),flush=True); return ' | '.join(seen)
ALL=[]; num=0
def shot(name):
    global num; num+=1; open(f'shots/{num:02d}-{name}.png','wb').write(adb('exec-out','screencap','-p',raw=True))
def tapxy(x,y,w=2): sh(f'input tap {x} {y}'); time.sleep(w)
def tap(*ways,wait=2.5,last=True,tries=3):
    for k in range(tries):
        N=nodes()
        for way in ways:
            for test in (lambda s:s==way,lambda s:s.startswith(way),lambda s:way in s):
                hit=[n for n in N if n[0] and test(n[0]) and len(n[3])==4 and n[3][3]>n[3][1]]
                if hit:
                    b=hit[-1 if last else 0][3]; tapxy((b[0]+b[2])//2,(b[1]+b[3])//2,wait); return True
        if k<tries-1: sh('input swipe 540 1400 540 800 300'); time.sleep(1.2)
    print('    NOT FOUND:',ways,flush=True); shot('not-found'); words(); return False
def start(w=12): sh(f'am start -W -n {PAGE}'); time.sleep(w)
def stop(): sh('am force-stop '+APP); time.sleep(1)
def has(what,text): print(('  ok  ' if text else '  FAIL ')+what,flush=True); return bool(text)
def records():
    f=sh(f'find {DIR}/farms -type f').split(); return {p:sh(f'cat {p}') for p in f}
def signed_in():
    j=json.dumps({'id':'trial-person','name':'Anna','email':'anna@example.com','signsInWith':['password']})
    u=sh(f'stat -c %u /data/data/{APP}').strip()
    open('/tmp/s.json','w').write(j); adb('push','/tmp/s.json','/data/local/tmp/s.json')
    sh(f'mkdir -p {DIR}; cp /data/local/tmp/s.json {DIR}/signed-in.json; chown -R {u}:{u} /data/data/{APP}/files; restorecon -R /data/data/{APP}/files')
def offline(): sh('svc wifi disable'); sh('svc data disable'); sh('cmd connectivity airplane-mode enable'); time.sleep(3)

os.makedirs('shots',exist_ok=True); adb('root'); time.sleep(4); adb('wait-for-device'); offline()
print('airplane mode',sh('settings get global airplane_mode_on').strip(), 'camera', 'back' in sh('dumpsys media.camera').lower())
old=[f'{F}/old/'+x for x in os.listdir(F+'/old')][0]; new=[f'{F}/new/'+x for x in os.listdir(F+'/new')][0]

adb('push','trial/farm.jpg','/sdcard/DCIM/Camera/farm.jpg') ; sh('am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/DCIM/Camera/farm.jpg'); sh('content call --method scan_volume --uri content://media --arg external_primary'); time.sleep(4)
def kinds(): 
    c={}
    for t in records().values():
        for l in t.splitlines():
            try: r=json.loads(l)
            except Exception: continue
            for one in ([r]+(r.get('records') or []) if isinstance(r,dict) else []):
                k=str(one.get('kind')); c[k]=c.get(k,0)+1
    return c
def photo_count(): return sum(t.count('"photo":"') for t in records().values())
def choose():
    """Taps the first photo in the phone's own page for photos."""
    time.sleep(3); shot('phones-own-page'); N=nodes(); words(25)
    hit=[n for n in N if ('icon_thumbnail' in n[1] or 'Photo taken' in n[0] or 'farm.jpg' in n[0])]
    if hit: b=hit[0][3]; tapxy((b[0]+b[2])//2,(b[1]+b[3])//2,5)
    else: tapxy(180,900,5)

back=lambda:(sh('input keyevent BACK'),time.sleep(2))
print('=== 1. mvp.10 with a farm, two photos and Afrikaans'); print(adb('install',old).strip()); signed_in(); start(18)
tap('Go on without',wait=4); tap('Try a sample farm',wait=8); words()
tap('Add your photo'); tap('Choose one on this phone',wait=3); choose()
tap('Herd'); tap('0017'); tap('Missing'); tap('Mark 0017 as missing',wait=4)
tap('0011'); tap('Add photo'); tap('Choose one on this phone',wait=3); choose(); back()
tap('Farm'); tapxy(1000,140,3); tap('Language (Taal)'); tap('Afrikaans',wait=3); back(); shot('mvp10-profile'); words()
stop(); before=records(); has('two photos in mvp.10',photo_count()==2); print('   ',{p.split('/')[-1]:len(t.splitlines()) for p,t in before.items()})
print('=== 2. The update'); print(adb('install','-r',new).strip()); print('   ',re.findall(r'versionCode=\d+',sh('dumpsys package '+APP))[:1]); ALL.clear()
start(18); shot('farm-after-update'); w=words(); has('the farm opens, still in Afrikaans','Plaas' in w and 'Trop' in w and 'Probeer' not in w)
after=records(); has('every record from before is still there, unchanged',before and all(after.get(p,'').startswith(t) for p,t in before.items())); has('both photos are still there',photo_count()==2)
has('no words for a photo on the first page','foto by' not in w)
print('=== 3. The photo of the farm opens large'); tapxy(540,450,3); shot('large-photo'); w=words(); has('changing and removing stand there','Verander foto' in w and 'Haal foto af' in w)
sh('input swipe 800 900 300 900 300'); time.sleep(1); shot('large-photo-moved'); back(); w=words(); has('back closes it and the farm is there','Trop' in w)
print('=== 4. The words about slaughter'); tap('Werk'); w=words(); shot('work'); has('the Work page says it in Afrikaans','geslag' in w and 'slaughter' not in w.lower())
tap('0203',last=False,wait=3); w=words(); shot('0203'); has('the card of 0203 says it','geslag' in w)
tap('Dokter',wait=3); words(); shot('treat'); tap('Kreupel'); tap('Sample LA',wait=3); words(); shot('treat-medicine')
sh('input swipe 540 1500 540 600 400'); time.sleep(1); words(); shot('treat-medicine-2')
stop(); start(12); tap('Werk'); tap('Weeg en ent Groep 2',wait=4); words(); shot('session'); 
stop(); start(12); tapxy(1000,140,3); tap('Medisyne',wait=3); words(); shot('medicine-list'); tap('Sample Vaccine',wait=3); words(); shot('medicine-one')
every=' | '.join(ALL); has('onttrekkingsperiode is nowhere on these pages','onttrek' not in every.lower()); print('    all lines with slag:',sorted(set(re.findall(r'[^|/]*slag[^|/]*',every)))[:30])
has('no English about slaughter','slaughter' not in every.lower())
print('=== 5. Changing it back'); stop(); start(12); tapxy(540,450,3); tap('Haal foto af',wait=3); words(); shot('photo-removed'); back(); 
stop(); start(12); w=words(); shot('own-photo-again'); has('it opens again after all this','Trop' in w)
print('=== crashes',sh('logcat -d -b crash').count(APP)); print('kinds',kinds())
