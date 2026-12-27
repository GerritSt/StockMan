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
olds={n:[f'{F}/{n}/'+x for x in os.listdir(f'{F}/{n}')][0] for n in ('mvp.10','mvp.12')}; new=[f'{F}/new/'+x for x in os.listdir(F+'/new')][0]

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
def update_over(name):
    """A farm with three photos in Afrikaans, made in an older file, and then the new file over it."""
    print(f'=== {name}, and then the update'); adb('uninstall',APP); print(adb('install',olds[name]).strip()); signed_in(); start(18)
    tap('Go on without',wait=4); tap('Try a sample farm',wait=8)
    if name=='mvp.10': tap('Add your photo')
    else: tapxy(540,450,3); tap('Add your photo',wait=3)
    tap('Choose one on this phone',wait=3); choose()
    tap('Herd'); tap('0017'); tap('Missing'); tap('Mark 0017 as missing',wait=4)
    tap('0011'); tap('Add photo'); tap('Choose one on this phone',wait=3); choose(); back()
    tap('Farm'); tapxy(1000,140,3); tap('Your details' if name=='mvp.12' else 'Your account'); tap('Add photo','Add'); tap('Choose one on this phone',wait=3); choose()
    if name=='mvp.12': tap('Your details',wait=2,last=False); tap('Language',last=False); tap('Afrikaans',wait=3); back(); back()
    else: tap('Language (Taal)'); tap('Afrikaans',wait=3); back()
    stop()
    before=records(); has(f'three photos in {name}',photo_count()==3); print('   ',{p.split('/')[-1]:len(t.splitlines()) for p,t in before.items()})
    print(adb('install','-r',new).strip()); print('   ',re.findall(r'versionCode=\d+',sh('dumpsys package '+APP))[:1]); ALL.clear()
    start(18); shot('after-'+name); w=words(); has('the farm opens, still in Afrikaans','Plaas' in w and 'Trop' in w and 'Probeer' not in w)
    after=records(); has('every record from before is still there, unchanged',before and all(after.get(p,'').startswith(t) for p,t in before.items())); has('all three photos are still there',photo_count()==3)
update_over('mvp.10'); update_over('mvp.12')
print('=== Photos of cattle open large'); tap('Trop'); tap('0011',wait=3); words(); tap('Foto van 0011','Foto','Photo',wait=3); shot('cattle-photo-large'); words(); back(); shot('0011'); back()
gear=lambda: tapxy(1000,140,3)
def says(what,*need):
    w=words(); return has(what,all(n in w for n in need)) or print('      missing:',[n for n in need if n not in w])
print('=== Settings'); tap('Plaas',last=True,wait=3); gear(); shot('settings')
says('the gear opens Settings, all in Afrikaans','Instellings','Jou besonderhede','Taal','My rekords','’n Ander plaas','Praat met ons','Oor StockMan')
tap('Jou besonderhede',wait=3); shot('your-details'); says('your details fold open in place','Naam','anna@example.com','Wagwoord','Teken uit')
tap('Verander foto',wait=3); shot('own-photo-large'); says('your own photo opens large','Foto van jou','Verander foto','Haal foto af'); back()
tap('Jou besonderhede',wait=2,last=False)
tap('Foto, mense en medisyne',wait=3); shot('farm-settings'); says('the photo opens the page of the farm','Naam van die plaas','Foto van die plaas','Mense op die plaas','Medisyne wat ons gebruik')
tap('Mense op die plaas',wait=3); shot('people'); says('the people open','Nooi iemand'); back()
tap('Medisyne wat ons gebruik',wait=3); shot('medicine'); words(); back(); back()
tap('My rekords',wait=3); shot('my-records'); says('my records say where they are','Kry my rekords in Excel')
tap('Kry my rekords in Excel',wait=4); shot('records-out'); says('the Excel page opens','Stuur dit vir iemand'); back()
tap('Taal',last=False,wait=3); shot('language'); says('the language can be picked','English','Afrikaans')
tap('English',wait=3); shot('language-english'); back(); says('Settings are now in English','Settings','Your details','My records','Another farm','Talk to us')
tap('Talk to us',wait=3); shot('talk-to-us'); says('Talk to us opens','I miss something','Send'); back()
tap('StockMan 1.0.0','About StockMan',wait=3); shot('about'); says('About shows the version','Version 1.0.0'); back()
tap('Another farm',wait=3); shot('another-farm'); says('Another farm has both ways','Go to my own farm','Join a farm')
tap('Join a farm',wait=4); shot('join-a-farm'); says('Join a farm opens','Type the code'); back(); back()
if 'Your details' not in words(): gear()
tap('Your details',wait=3); tap('Sign out',wait=3); shot('sign-out'); tap('Sign out',wait=6); shot('first-page'); says('signing out leads to the first page with Google','Continue with Google')
kept=records(); has('signing out kept every record on the phone',sum(len(t.splitlines()) for t in kept.values())>0)
print('=== icon'); stop(); sh('input keyevent HOME'); time.sleep(3); sh('input swipe 540 1700 540 300 200'); time.sleep(4); shot('icon-among-apps')
sh('input keyevent HOME'); time.sleep(2); sh(f'am start -n {PAGE}'); time.sleep(.4); shot('icon-opening'); time.sleep(12)
print('=== crashes',sh('logcat -d -b crash').count(APP)); print('kinds',kinds())
