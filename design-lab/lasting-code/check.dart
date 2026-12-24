// dart run check.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'farm.dart';
import 'jobs.dart' as app;

final all = {for (final j in app.jobs) j.id: j};
void expect(Object? a, Object? b, String why) {
  if ('$a' != '$b') {
    print('FAILED: $why. Got $a, wanted $b');
    exit(1);
  }
}

class Phone {
  Phone(this.name, [Map<String, Job>? jobs]) : jobs = jobs ?? all {
    farm = Farm(this.jobs);
  }
  final String name;
  final Map<String, Job> jobs;
  late Farm farm;
  final Map<String, int> seen = {};
  final List<Record> unsent = [];
  int n = 0, got = 0;
  Record save(String job, List<String> about, Data d, {String? corrects}) {
    final j = jobs[job]!;
    final r = Record(
      id: '$name-${++n}',
      device: name,
      n: n,
      seen: {...seen},
      kind: job,
      v: j.v,
      data: d,
      about: about,
      changes: j.changes(about, d),
      corrects: corrects,
    );
    seen[name] = n;
    unsent.add(r);
    farm.add(r);
    return r;
  }
}

/// The service only keeps text in order. It never looks at what a record means.
class Service {
  final List<String> lines = [];
  void meet(Phone p) {
    for (final r in p.unsent) {
      lines.add(jsonEncode(r.json));
    }
    p.unsent.clear();
    p.farm = Farm(p.jobs);
    for (final l in lines) {
      final r = Record.read(jsonDecode(l) as Data);
      p.seen[r.device] = max(p.seen[r.device] ?? 0, r.n);
      p.farm.add(r);
    }
  }
}

Data herd(List<String> a) => {
  'how': 'start',
  'group': 'G1',
  'tags': {for (final x in a) x: 'T$x'},
};
String picture(Farm f, List<String> things) => [
  for (final t in things)
    [
      t,
      f.inHerd(t),
      f.last('tag', t),
      f.last('group', t),
      f.last('camp', t),
      f.noSlaughterUntil(t),
      f.history(t).length,
    ],
  f.questions.keys.toList()..sort(),
].toString();

void main() {
  // 1. All 17 jobs are saved in the same way, by one piece of code, and survive the file.
  final p = Phone('A'), s = Service();
  p.save('buy', ['x', 'y', 'z'], herd(['x', 'y', 'z']));
  p.save('weigh', ['x'], {'kg': 348500});
  final dose = p.save('vaccinate', ['x'], {'bottle': 'b1', 'until': '2027-01-24'});
  p.save('deworm', ['x'], {'bottle': 'b2', 'ml': 20, 'until': '2027-01-10'});
  for (final j in ['ear-tags', 'condition', 'inspect', 'count']) {
    p.save(j, ['x'], {'again': '2027-01-09'});
  }
  p.save('pregnancy', ['y'], {'result': 'yes', 'month': '2027-03'});
  p.save('treat', ['y'], {'problem': 'eye', 'until': '2027-02-01', 'again': '2027-01-08'});
  p.save('dip', ['x', 'y', 'z'], {'product': 'd'});
  p.save(
    'birth',
    ['c'],
    {
      ...herd(['c']),
      'mother': 'y',
    },
  );
  p.save('move', ['G1'], {'camp': 'Hill'});
  p.save('move', ['z'], {'group': 'G2'});
  p.save('new-tag', ['x'], {'tag': '0017'});
  p.save('missing', ['y'], {'last-seen': 'Dam'});
  p.save('sell', ['z'], {'how': 'sold', 'buyer': 'B'});
  p.save('death', ['c'], {'how': 'died', 'cause': 'unknown'});
  s.meet(p);
  expect(p.farm.records.map((r) => r.kind).toSet().length, 17, 'every job was saved');
  expect([p.farm.inHerd('x'), p.farm.inHerd('z'), p.farm.inHerd('c')], [true, false, false], 'who is in the herd');
  expect(p.farm.noSlaughterUntil('x'), '2027-01-24', 'the latest date counts, not the last dose');
  // A dose taken back also takes back its date. Both records stay.
  p.save('vaccinate', ['x'], {'bottle': null}, corrects: dose.id);
  expect(p.farm.noSlaughterUntil('x'), '2027-01-10', 'a dose taken back');
  expect(p.farm.history('x').where((r) => r.kind == 'vaccinate').length, 2, 'both stay in the history');
  final before = p.farm.records.length;
  p.farm.add(p.farm.records.first);
  expect(p.farm.records.length, before, 'a record that arrives twice counts once');
  print('17 jobs, one way to save them.');

  // 2. A new job is one new entry. Nothing above changes.
  final bolus = Job('bolus', ['bottle', 'until'], changes: app.slaughter, ownStep: true);
  final leased = Job('lease', ['to', 'how'], changes: app.leaves);
  final newer = Phone('B', {...all, 'bolus': bolus, 'lease': leased, 'weigh': weigh2});
  s.meet(newer);
  newer.save('bolus', ['x'], {'bottle': 'b3', 'until': '2027-03-01'});
  newer.save('lease', ['y'], {'to': 'Neighbour', 'how': 'leased'});
  final w = newer.save('weigh', ['x'], {'grams': 351000, 'scale': 'crush'});
  s.meet(newer);
  s.meet(p);
  // 3. The older app does not know these jobs. It keeps them, and the herd is still right.
  expect([p.farm.noSlaughterUntil('x'), p.farm.inHerd('y')], ['2027-03-01', false], 'an older app and a newer record');
  expect(
    p.farm.values(p.farm.records.firstWhere((r) => r.id == w.id)),
    null,
    'the older app says: update to read this',
  );
  p.save('weigh', ['x'], {'kg': 350000});
  s.meet(p);
  s.meet(newer);
  expect(newer.farm.records.length, p.farm.records.length, 'nothing dropped');
  // 4. The newer app reads the old weight in today's shape. The saved line did not change.
  final old = newer.farm.records.firstWhere((r) => r.kind == 'weigh');
  expect(
    [old.v, newer.farm.values(old)],
    [
      1,
      {'grams': 348500, 'scale': null},
    ],
    'an old weight',
  );
  print('Two new jobs and a changed one. An older app keeps working beside a newer one.');

  // 5. Two phones do anything at all, also what makes no sense together, in any order. Never a crash, always the same farm.
  var asked = 0;
  for (var seed = 0; seed < 2000; seed++) {
    final r = Random(seed), s = Service(), a = Phone('A'), b = Phone('B');
    a.save('buy', ['x', 'y', 'z'], herd(['x', 'y', 'z']));
    s.meet(a);
    s.meet(b);
    for (var i = 0; i < 25; i++) {
      final me = r.nextBool() ? a : b;
      if (r.nextInt(6) == 0) {
        s.meet(me);
        continue;
      }
      final job = app.jobs[r.nextInt(17)], who = ['x', 'y', 'z'][r.nextInt(3)];
      final corrects = r.nextInt(5) == 0 ? me.farm.records.where((x) => x.kind == job.id).lastOrNull : null;
      me.save(job.id, job.id == 'move' && r.nextBool() ? ['G1'] : corrects?.about ?? [who], {
        ...herd(corrects?.about ?? [who]),
        'camp': r.nextBool() ? 'Hill' : 'Dam',
        'tag': '${r.nextInt(3)}',
        'until': r.nextBool() ? '2027-01-${10 + r.nextInt(20)}' : null,
        'how': 'x${r.nextInt(2)}',
      }, corrects: corrects?.id);
    }
    // Added one by one, or read again from the start: the same farm.
    for (final p in [a, b]) {
      final again = Farm(all);
      for (final x in p.farm.records) {
        again.add(Record.read(jsonDecode(jsonEncode(x.json)) as Data));
      }
      expect(
        picture(p.farm, ['x', 'y', 'z', 'G1']),
        picture(again, ['x', 'y', 'z', 'G1']),
        'reading again, story $seed',
      );
    }
    s.meet(a);
    s.meet(b);
    s.meet(a);
    const things = ['x', 'y', 'z', 'G1'];
    expect(picture(a.farm, things), picture(b.farm, things), 'both phones the same, story $seed');
    if (a.farm.questions.isNotEmpty) asked++;
  }
  print('2,000 random stories on two phones. No crash, always the same farm. A person was asked in $asked.');

  // 6. Size and speed.
  for (final cattle in [100, 1000]) {
    final f = Phone('A'), ids = [for (var i = 0; i < cattle; i++) 'a$i'];
    f.save('buy', ids, herd(ids));
    for (var i = 0; i < cattle * 100; i++) {
      i % 3 == 0
          ? f.save('dip', [ids[i % cattle]], {'until': '2027-01-24'})
          : f.save('weigh', [ids[i % cattle]], {'kg': 300000 + i});
    }
    final text = f.unsent.map((r) => jsonEncode(r.json)).join('\n');
    final watch = Stopwatch()..start(), farm = Farm(all);
    for (final l in const LineSplitter().convert(text)) {
      farm.add(Record.read(jsonDecode(l) as Data));
    }
    final open = watch.elapsedMilliseconds;
    watch.reset();
    farm.add(
      Record(id: 'c', device: 'A', n: f.n + 1, seen: {'A': f.n}, kind: 'dip', v: 1, data: {}, corrects: f.unsent[1].id),
    );
    print(
      '$cattle cattle, ${farm.records.length} records, ${(text.length / 1e6).toStringAsFixed(1)} MB: opened in $open ms, corrected one in ${watch.elapsedMicroseconds / 1000} ms on this computer.',
    );
  }
}

final weigh2 = Job('weigh', ['grams', 'scale'], v: 2, upgrade: (from, old) => {'grams': old['kg'], 'scale': null});
