// A small trial of the farm's core, for docs/architecture/lasting-code.md. Not app code.
// Every record says what happened and what that changed. The changes come from a short fixed list.

typedef Data = Map<String, Object?>;

/// One thing that is different afterwards: [what] of [of] is now [to].
class Change {
  const Change(this.of, this.what, this.to);
  final String of, what;
  final Object? to;
  Data get data => {'of': of, 'what': what, 'to': to};
  static Change read(Object? d) => Change((d as Data)['of'] as String, d['what'] as String, d['to']);
}

class Record {
  Record({
    required this.id,
    required this.device,
    required this.n,
    required this.seen,
    required this.kind,
    required this.v,
    required this.data,
    this.about = const [],
    this.changes = const [],
    this.corrects,
  });
  final String id, device, kind;
  final int n, v;
  final Map<String, int> seen;
  final Data data;
  final List<String> about;
  final List<Change> changes;
  final String? corrects;

  Data get json => {
    'id': id,
    'device': device,
    'n': n,
    'seen': seen,
    'kind': kind,
    'v': v,
    'data': data,
    'about': about,
    'changes': [for (final c in changes) c.data],
    if (corrects != null) 'corrects': corrects,
  };
  static Record read(Data d) => Record(
    id: d['id'] as String,
    device: d['device'] as String,
    n: d['n'] as int,
    seen: (d['seen'] as Map).cast(),
    kind: d['kind'] as String,
    v: d['v'] as int,
    data: d['data'] as Data,
    about: (d['about'] as List).cast(),
    changes: [for (final c in d['changes'] as List) Change.read(c)],
    corrects: d['corrects'] as String?,
  );
  bool knew(Record other) => (seen[other.device] ?? 0) >= other.n;
}

/// A job is one file: its name in the records, its version, what it asks and what it changes.
class Job {
  const Job(this.id, this.asks, {this.v = 1, this.changes = none, this.upgrade = same, this.ownStep = false});
  final String id;
  final int v;
  final List<String> asks;
  final bool ownStep; // a dose is confirmed apart
  final List<Change> Function(List<String> about, Data d) changes;
  final Data Function(int from, Data old) upgrade; // an older record, read as today's
  static List<Change> none(List<String> _, Data _) => const [];
  static Data same(int _, Data old) => old;
}

/// Two phones may both change these without knowing of each other. Then a person is asked.
const askWhen = {'camp', 'group', 'left'};

class Farm {
  Farm(this.jobs);
  final Map<String, Job> jobs;
  final List<Record> records = [];
  final Map<String, Record> _byId = {};
  final Map<String, List<(Record, Change)>> _now = {};
  final Map<String, List<Record>> _history = {}, _corrections = {};
  final Map<String, (Record, Record)> questions = {};

  /// Never throws on a record it does not know. It is kept, and what it changed still counts.
  void add(Record r) {
    if (_byId.containsKey(r.id)) return;
    _byId[r.id] = r;
    records.add(r);
    for (final a in r.about) {
      (_history[a] ??= []).add(r);
    }
    final old = r.corrects;
    if (old != null) {
      final first = _root(old);
      (_corrections[first] ??= []).add(r);
      for (final list in _now.values) {
        list.removeWhere((e) => _root(e.$1.id) == first);
      }
    }
    for (final c in r.changes) {
      final key = '${c.what} ${c.of}', list = _now[key] ??= [];
      if (askWhen.contains(c.what)) {
        for (final (other, was) in list) {
          if (was.to != c.to && !r.knew(other) && !other.knew(r)) questions['${other.id}+${r.id}'] = (other, r);
        }
      }
      list.add((r, c));
    }
  }

  String _root(String id) {
    var r = _byId[id];
    while (r?.corrects != null) {
      id = r!.corrects!;
      r = _byId[id];
    }
    return id;
  }

  Object? last(String what, String of) => _now['$what $of']?.lastOrNull?.$2.to;
  Iterable<Object?> all(String what, String of) => (_now['$what $of'] ?? const []).map((e) => e.$2.to);
  bool inHerd(String animal) => all('joined', animal).isNotEmpty && all('left', animal).isEmpty;
  String? noSlaughterUntil(String animal) => all(
    'noSlaughterUntil',
    animal,
  ).cast<String>().fold<String?>(null, (a, b) => a == null || b.compareTo(a) > 0 ? b : a);
  List<Record> history(String animal) => _history[animal] ?? const [];
  Record latest(Record r) => _corrections[_root(r.id)]?.last ?? r;

  /// Today's shape of what was typed, or null when this app is too old to read it.
  Data? values(Record r) {
    final job = jobs[r.kind];
    if (job == null || r.v > job.v) return null;
    return r.v == job.v ? r.data : job.upgrade(r.v, r.data);
  }
}
