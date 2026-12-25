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
    print('   ',' | '.join(seen[:n]),flush=True); return ' | '.join(seen)
num=0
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

print('=== 1. A new phone: the first page and its language'); print(adb('install',new).strip())
start(18); shot('first-page'); w=words(); has('the first page asks the language','Afrikaans' in w and 'English' in w)
tap('Afrikaans'); shot('first-page-afrikaans'); w=words(); has('the first page is in Afrikaans','Jou trop, op jou foon.' in w)
stop(); start(); w=words(); has('it stays Afrikaans after closing','Jou trop' in w)
tap('English'); w=words(); has('back in English','Your herd, on your phone.' in w)
adb('uninstall',APP)

print('=== 2. mvp.9 with a farm on it, then the update'); print(adb('install',old).strip())
signed_in(); start(18); words(); tap('Go on without',wait=4); words(); tap('Try a sample farm',wait=8); shot('mvp9-farm'); w=words()
tap('Herd'); tap('0017'); words(); tap('Missing'); tap('Mark 0017 as missing',wait=4); shot('mvp9-missing'); words()
stop(); before=records(); print('   ',{p.split('/')[-1]:len(t.splitlines()) for p,t in before.items()})
print(adb('install','-r',new).strip()); print('   ',re.findall(r'versionCode=\d+',sh('dumpsys package '+APP))[:1])
start(18); shot('mvp10-farm'); w=words(); has('the farm opens after the update','Farm' in w and 'Go on without' not in w and 'Try a sample' not in w)
after=records(); has('every record from before is still there, unchanged', before and all(after.get(p,'').startswith(t) for p,t in before.items()))
tap('Herd'); w=words(); tap('0017'); w=words(); shot('mvp10-0017'); has('0017 is still missing','issing' in w)
sh('input keyevent BACK'); time.sleep(2)

print('=== 3. Photos')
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
def camera():
    time.sleep(5)
    for allow in ('While using the app','Only this time','ALLOW','Allow','NEXT','Next'):
        if any(n[0]==allow for n in nodes()): tap(allow,tries=1)
    shot('camera'); N=nodes(); print('   ',[ (n[0],n[1].split('/')[-1]) for n in N if n[0] or n[1]][:25])
    hit=[n for n in N if 'shutter' in n[1].lower() or n[0].lower()=='shutter']
    if hit: b=hit[-1][3]; tapxy((b[0]+b[2])//2,(b[1]+b[3])//2,6)
    else: sh('input keyevent KEYCODE_CAMERA'); time.sleep(6)
    shot('camera-taken'); N=nodes(); print('   ',[ (n[0],n[1].split('/')[-1]) for n in N if n[0] or n[1]][:25])
    hit=[n for n in N if n[1].endswith('done_button') or n[0] in('Done','OK')]
    if hit: b=hit[-1][3]; tapxy((b[0]+b[2])//2,(b[1]+b[3])//2,6)
def add(what,n):
    ok=photo_count()==n; shot(what); words(); has(f'{what}: the photo is saved ({photo_count()} photos in the records)',ok); return ok
n=photo_count()
tap('Farm'); tap('Add your photo'); words(); tap('Choose one on this phone',wait=3); choose(); n+=add('farm, chosen',n+1)
tap('Herd'); tap('0011'); time.sleep(1); tap('Add photo'); words(); tap('Choose one on this phone',wait=3); choose(); n+=add('animal, chosen',n+1)
tap('Add photo'); tap('Take a photo',wait=3); camera(); n+=add('animal, taken with the camera',n+1)
sh('input keyevent BACK'); time.sleep(2); tapxy(1010,140,3); words(); shot('profile')
tap('Your account'); tap('Add photo','Add'); words(); tap('Choose one on this phone',wait=3); choose(); n+=add('person, chosen',n+1)
stop(); start(14); shot('all-after-closing'); has('the photos are there after closing',photo_count()==n and n>0)
from PIL import Image
for t in records().values():
    for b in re.findall(r'"photo":"([A-Za-z0-9+/=]+)"',t):
        d=base64.b64decode(b); im=Image.open(io.BytesIO(d)); e=im.getexif()
        print('    a photo of',im.size,len(d)//1024,'kB, orientation',e.get(274),'place',dict(e.get_ifd(0x8825)),'phone',e.get(271))
        has('no place, time or phone in it',b'SamplePhone' not in d and not e.get_ifd(0x8825) and not e.get(306))
print('=== 4. Afrikaans inside')
tapxy(1010,140,3); w=words(); tap('Language (Taal)'); tap('Afrikaans',wait=3); sh('input keyevent BACK'); time.sleep(1); w=words(); shot('profile-afrikaans'); has('the profile is in Afrikaans','Profiel' in w)
stop(); start(14); shot('farm-afrikaans'); w=words(); has('the farm page is in Afrikaans','Plaas' in w and 'Trop' in w)
tap('Werk'); words(); shot('work-afrikaans'); tap('Ent'); words(); shot('medicine-1'); 
sh('input keyevent BACK'); time.sleep(2); tap('Trop'); tap('0011'); w=words(); shot('animal-afrikaans')
sh('input swipe 540 1500 540 500 400'); time.sleep(1); words(); shot('animal-afrikaans-2')
print('=== crashes',sh('logcat -d -b crash').count(APP)); print('kinds',kinds())
