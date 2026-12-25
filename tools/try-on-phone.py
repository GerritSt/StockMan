"""Uses StockMan Try on the Android phone that adb sees, and keeps pictures.

    python3 tools/try-on-phone.py day PICTURES          every job once, in a new sample farm
    python3 tools/try-on-phone.py update PICTURES OLD NEW   records in OLD, installs NEW over it, looks again

A job that stops is written down and the next one starts, so one run shows everything. The words on the
buttons are those of stockman/test/all_jobs_day_test.dart.
"""
import html, re, subprocess, sys, time

what, out = sys.argv[1:3]
APP = 'com.svd.stockman.tryout'
results = []


class Stopped(Exception):
    pass


def adb(*words, wait=90):
    return subprocess.run(['adb', *words], capture_output=True, timeout=wait).stdout


def screen():
    """Every part on the screen: its words, its box, and if it is a field."""
    adb('shell', 'uiautomator', 'dump', '/sdcard/ui.xml')
    page = adb('exec-out', 'cat', '/sdcard/ui.xml').decode(errors='replace')
    parts = []
    for node in re.findall(r'<node [^>]*>', page):
        said = '\n'.join(re.findall(r'(?:text|content-desc|hint)="([^"]+)"', node))
        a, b, c, d = map(int, re.search(r'bounds="\[(-?\d+),(-?\d+)\]\[(-?\d+),(-?\d+)\]"', node).groups())
        if c > a and d > b:
            parts.append((html.unescape(said), (a + c) // 2, (b + d) // 2, 'EditText' in node))
    return parts


def matches(parts, words, first):
    lines = [one for one in parts if words in one[0].split('\n')] or [one for one in parts if words in one[0]]
    # What lies on top comes last.
    return (lines[0] if first else lines[-1]) if lines else None


def see(words, first=False, scroll=True, patience=8):
    parts = []
    for again in range(patience):
        parts = screen()
        found = matches(parts, words, first)
        if found:
            return found
        if scroll and again > 0:
            adb('shell', 'input', 'swipe', '540', '1250', '540', '850', '400')
        time.sleep(0.5)
    raise Stopped(f'"{words}" is not there. There is: {[one[0] for one in parts if one[0]]}')


def touch(x, y):
    adb('shell', 'input', 'tap', str(x), str(y))
    time.sleep(1)


def tap(*all_words, first=False):
    for words in all_words:
        _, x, y, _ = see(words, first)
        touch(x, y)


def write(words, beside=None):
    """Types in the field with this title beside or above it, or in the only field."""
    for _ in range(6):
        parts = screen()
        fields = [one for one in parts if one[3]]
        title = matches([one for one in parts if not one[3]], beside, False) if beside else None
        if beside and title:
            near = [one for one in fields if -60 <= one[2] - title[2] <= 200]
            fields = sorted(near, key=lambda one: abs(one[2] - title[2]) + abs(one[1] - title[1]) / 10)
        if fields and (title or not beside):
            touch(*fields[0][1:3])
            adb('shell', 'input', 'text', words.replace(' ', '%s'))
            time.sleep(0.7)
            if b'mInputShown=true' in adb('shell', 'dumpsys', 'input_method'):
                adb('shell', 'input', 'keyevent', 'KEYCODE_BACK')
                time.sleep(0.8)
            return
        adb('shell', 'input', 'swipe', '540', '1250', '540', '850', '400')
        time.sleep(0.5)
    raise Stopped(f'No field for "{beside}". There is: {[one[0] for one in parts if one[0]]}')


def keys(number):
    for key in number:
        tap(key)


def picture(name):
    open(f'{out}/{name}.png', 'wb').write(adb('exec-out', 'screencap', '-p'))


def start():
    adb('shell', 'am', 'force-stop', APP)
    adb('shell', 'am', 'start', '-W', '-n', f'{APP}/com.example.stockman.MainActivity')


def to_work():
    start()
    see('Herd', scroll=False, patience=30)
    tap('Work')


def card(tag):
    tap('Find a tag number')
    write(tag)
    tap(tag)


def job(name, steps):
    began = time.time()
    try:
        to_work()
        steps()
        picture(name)
        results.append((name, True, ''))
    except Stopped as problem:
        picture(f'{name}-stopped')
        results.append((name, False, str(problem)))
    print(*results[-1], f'{time.time() - began:.0f}s', flush=True)


def new_account():
    start()
    see('Create an account', scroll=False, patience=40)
    tap('Create an account')
    # Android says no names of fields here, so tap the first one and go on with the Tab key.
    x, y = next(one[1:3] for one in screen() if one[3])
    touch(x, y)
    for typed in ('Tester', 'tester@example.com', 'invented1'):
        adb('shell', 'input', 'text', typed)
        time.sleep(1)
        adb('shell', 'input', 'keyevent', 'KEYCODE_TAB')
    tap('Create account')
    tap('Try a sample farm')
    see('Herd', scroll=False, patience=20)


def bottle():
    tap('It matches the bottle', 'Use this bottle')


def session():
    tap('Start new session', 'Group 2')
    tap('Weigh', 'Ear tags', 'Condition', 'Pregnancy', 'Inspect', 'Deworm', 'Vaccinate')
    tap('Choose the bottle', first=True)
    tap('Sample Wormer')
    write('W1', 'Batch')
    tap('Month', 'Jun', 'Year', '2028')
    bottle()
    tap('Choose the bottle', 'Sample Vaccine')
    bottle()
    tap('Start with 5 cattle')
    tap('0042', first=True)
    keys('293')
    tap('Readable', '3', 'Pregnant', 'OK')
    picture('session-one-animal')
    tap('Save 293 kg for 0042')
    tap('Give to 0042', first=True)
    tap('Use 6 ml', 'Yes, dewormer given', 'Give to 0042', 'Yes, vaccine given')
    picture('session-table')
    tap('Finish session', 'Animal absent', 'and finish')
    see('Done')


def check():
    tap('Lame', 'Check', 'Better', 'Save, better')


def treat():
    card('0021')
    tap('Treat', 'Eye', 'Sample Eye', 'Use 5 ml', '3 days', '5 ml Sample Eye for 0021', 'Yes, medicine given')


def new_tag():
    card('17')
    tap('New tag')
    keys('175')
    tap('Lost', 'Give 17 the tag 175')


def missing():
    card('0023')
    tap('Missing', 'Mark 0023 as missing')


def death():
    card('0034')
    tap('Death', 'Illness', 'Record the death of 0034', 'Yes, 0034 died')


def move():
    tap('Move a group')
    tap('Group 3', first=True)
    tap('House', 'Move Group 3 to House')


def dip():
    tap('Dip', 'Group 3', 'Sample Dip', 'Dip 7 cattle', 'Yes, dipped')


def count():
    tap('Count', 'Group 3')
    write('7')
    tap('Save 7 for Group 3', 'Done')


def birth():
    tap('Birth', 'Choose the mother')
    write('0008')
    tap('0008', 'Heifer')
    write('C-20', 'Tag')
    tap('Save heifer calf for 0008')


def buy():
    tap('Buy cattle')
    write('0450')
    tap('Heifer', 'Add')
    write('Sample Stud', 'Bought from')
    tap('Group 2', 'Add 0450 to Group 2', 'Yes, add 0450')


def sell():
    tap('Sell cattle', '0011', 'Use 1 animal', 'Farmer')
    write('Sample Farmer', 'Name')
    tap('Sell 0011', 'Yes, sold')


def after_closing():
    """Work shows what was done, and the numbers of the herd are right."""
    for words in ('sold', 'bought', 'born'):
        see(words, patience=12)
    tap('Herd')
    see('100 cattle', scroll=False)


if what == 'day':
    adb('shell', 'pm', 'clear', APP)
    new_account()
    to_work()
    picture('work')
    for name, steps in [
        ('session', session), ('check', check), ('treat', treat), ('new-tag', new_tag), ('missing', missing),
        ('death', death), ('move', move), ('dip', dip), ('count', count), ('birth', birth), ('buy', buy),
        ('sell', sell), ('after-closing', after_closing),
    ]:
        job(name, steps)
else:
    old, new = sys.argv[3:5]
    print(adb('install', old, wait=200).decode())
    new_account()
    # The first version of a session only needs a weight for this.
    job('before-update', lambda: (tap('Start new session', 'Group 2', 'Weigh', 'Start with 5 cattle'),
                                  tap('0042', first=True), keys('293'), tap('Save 293 kg for 0042')))
    said = adb('install', '-r', new, wait=200).decode()
    print(said)
    results.append(('install over it', 'Success' in said, said))
    print(adb('shell', 'dumpsys', 'package', APP).decode().split('versionCode=')[1][:9])
    job('after-update', lambda: (tap('Herd', 'Find a tag number'), write('0042'), see('293')))

lines = [f'{"ok" if good else "STOPPED"}  {name}  {problem}'.strip() for name, good, problem in results]
open(f'{out}/{what}.txt', 'w').write('\n'.join(lines) + '\n')
sys.exit(0 if all(good for _, good, _ in results) else 1)
