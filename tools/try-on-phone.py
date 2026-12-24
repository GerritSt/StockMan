"""Walks through StockMan Try on the Android phone that adb sees, and keeps a picture of each step."""
import re, subprocess, sys, time

out = sys.argv[1]
APP = 'com.svd.stockman.tryout'


def adb(*words):
    return subprocess.run(['adb', *words], capture_output=True, timeout=60).stdout


def boxes():
    adb('shell', 'uiautomator', 'dump', '/sdcard/ui.xml')
    page = adb('shell', 'cat', '/sdcard/ui.xml').decode(errors='replace')
    found = []
    for node in re.findall(r'<node [^>]*>', page):
        said = ' '.join(re.findall(r'(?:text|content-desc|hint)="([^"]+)"', node))
        a, b, c, d = map(int, re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', node).groups())
        found.append((said, (a + c) // 2, (b + d) // 2, 'EditText' in node))
    return found


def find(words, field=False):
    seen = []
    for _ in range(20):
        seen = boxes()
        # The buttons of the pages stand at the bottom, so the last one counts.
        for said, x, y, is_field in seen if field else reversed(seen):
            if words in said and (is_field or not field):
                return x, y
        time.sleep(1)
    picture('failed')
    sys.exit(f'Not on the screen: {words}. It shows: {[s[0] for s in seen if s[0]]}')


def tap(words, field=False):
    x, y = find(words, field)
    adb('shell', 'input', 'tap', str(x), str(y))
    time.sleep(1.5)


def picture(name):
    open(f'{out}/{name}.png', 'wb').write(adb('exec-out', 'screencap', '-p'))
    print('picture', name, flush=True)


def start():
    adb('shell', 'am', 'start', '-W', '-n', f'{APP}/com.example.stockman.MainActivity')


start()
find('Create an account')
picture('1-start')
tap('Create an account')
# Android says no names of fields here, so tap the first one and go on with the Tab key.
tap('', field=True)
for typed in ('Tester', 'tester@example.com', 'invented1'):
    adb('shell', 'input', 'text', typed)
    time.sleep(1)
    adb('shell', 'input', 'keyevent', 'KEYCODE_TAB')
picture('2-account')
tap('Create account')
find('Try a sample farm')
picture('3-choose')
tap('Try a sample farm')
find('Herd')
time.sleep(2)
picture('4-sample-farm')
tap('Herd')
picture('5-herd')
tap('Work')
picture('6-work')
tap('Start new session')
picture('7-new-session')
adb('shell', 'am', 'force-stop', APP)
start()
find('Herd')
time.sleep(2)
picture('8-opened-again')
print('It opened again with the farm still there.')
