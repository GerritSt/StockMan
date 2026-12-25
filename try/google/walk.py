"""Signs in with a stand-in for Google on the Android phone that adb sees, and keeps pictures."""
import html, re, subprocess, sys, time
out = sys.argv[1]; APP = 'com.svd.stockman.demo'; results = []
def adb(*w, wait=90): return subprocess.run(['adb', *w], capture_output=True, timeout=wait).stdout
def screen():
    adb('shell','uiautomator','dump','/sdcard/ui.xml')
    page = adb('exec-out','cat','/sdcard/ui.xml').decode(errors='replace'); parts=[]
    for n in re.findall(r'<node [^>]*>', page):
        said='\n'.join(re.findall(r'(?:text|content-desc|hint)="([^"]+)"', n))
        a,b,c,d=map(int,re.search(r'bounds="\[(-?\d+),(-?\d+)\]\[(-?\d+),(-?\d+)\]"',n).groups())
        if c>a and d>b and said: parts.append((html.unescape(said),(a+c)//2,(b+d)//2))
    return parts
def see(words, patience=25):
    for _ in range(patience):
        parts=screen(); f=[p for p in parts if words in p[0]]
        if f: return f[-1]
        no=[p for p in parts if p[0]=='No thanks']
        if no: adb('shell','input','tap',str(no[0][1]),str(no[0][2]))
        time.sleep(1)
    raise Exception(f'"{words}" is not there. There is: {[p[0] for p in parts]}')
def tap(words):
    _,x,y=see(words); adb('shell','input','tap',str(x),str(y)); time.sleep(1.5)
def picture(name): open(f'{out}/{name}.png','wb').write(adb('exec-out','screencap','-p'))
def start(): adb('shell','monkey','-p',APP,'-c','android.intent.category.LAUNCHER','1'); time.sleep(4)
def fresh(): adb('shell','pm','clear',APP); start()
def tasks(): return adb('shell','dumpsys','activity','activities').decode().count(f'ActivityRecord{{') , len(set(re.findall(r'ActivityRecord\{\w+ u0 com\.svd\.stockman\.demo[^}]*\}', adb('shell','dumpsys','activity','activities').decode())))
def signal():
    adb('shell','svc','wifi','enable'); adb('shell','svc','data','enable')
    for _ in range(30):
        if b' 0% packet loss' in adb('shell','ping','-c','1','-W','2','10.0.2.2'): break
        time.sleep(1)
    time.sleep(3)
def one(name, walk):
    signal()
    try: walk(); results.append(f'WORKED  {name}   (StockMan pages open in Android: {tasks()[1]})')
    except Exception as e: results.append(f'STOPPED {name}: {e}')
    picture(name)
    open(f'{out}/walk.txt','w').write('\n'.join(results)+'\n'); print(results[-1], flush=True)
def choose():
    fresh(); see('Continue with Google'); picture('0-first-page'); tap('Continue with Google'); see('Stand-in for Google'); picture('0-browser'); tap('Choose Dora'); see('Welcome, Dora')
def again():
    adb('shell','am','force-stop',APP); adb('shell','svc','wifi','disable'); adb('shell','svc','data','disable'); time.sleep(2); start()
    p=screen(); 
    if any('Continue with Google' in x[0] for x in p): raise Exception('signed out')
    see('Are you on a farm already'); picture('2-no-signal'); tap('Go on without'); see('Welcome, Dora')
    adb('shell','svc','wifi','enable'); adb('shell','svc','data','enable'); time.sleep(10)
def back():
    fresh(); tap('Continue with Google'); see('Stand-in for Google')
    for _ in range(3):
        if any('StockMan' in x[0] for x in screen()): break
        adb('shell','input','keyevent','4'); time.sleep(1)
    start(); see('You did not choose a Google account')
def cancel():
    fresh(); tap('Continue with Google'); tap('Cancel choosing'); see('You did not choose a Google account')
def twice():
    tap('Continue with Google'); tap('Choose Dora'); see('Welcome, Dora')
def killed():
    fresh(); tap('Continue with Google'); see('Stand-in for Google')
    before=adb('shell','pidof',APP).strip(); adb('shell','am','kill',APP); time.sleep(2); after=adb('shell','pidof',APP).strip()
    results.append(f'        process {before} then {after}')
    if after: raise Exception('Android did not close it')
    tap('Choose Dora'); see('Welcome, Dora')
def nosignal():
    fresh(); see('Continue with Google'); adb('shell','svc','wifi','disable'); adb('shell','svc','data','disable'); time.sleep(3); tap('Continue with Google'); see('This needs signal',40)
    adb('shell','svc','wifi','enable'); adb('shell','svc','data','enable'); time.sleep(8)
for n,w in [('1-choose',choose),('2-again-without-signal',again),('3-back-without-choosing',back),('4-cancel',cancel),('5-try-again',twice),('6-app-closed-by-the-phone',killed),('7-no-signal',nosignal)]: one(n,w)
