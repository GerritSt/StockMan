/// What a record or an example carries besides its fixed parts. It is saved exactly as it is.
typedef Data = Map<String, Object?>;

/// One line in the farm's diary: one thing that one person did, and what is different after it.
///
/// It is saved once and never rewritten, on phones we can't reach. So a part may be added here later,
/// but never renamed, removed or given another meaning.
class Record {
  const Record({
    required this.id,
    required this.farm,
    required this.person,
    required this.device,
    required this.n,
    required this.seen,
    required this.on,
    required this.at,
    required this.kind,
    required this.v,
    this.about = const [],
    this.session,
    this.data = const {},
    this.changes = const [],
    this.corrects,
    this.answers,
    this.reason,
  });

  final String id, farm, person;

  /// The phone, and the number of this record on that phone. The first is 1.
  final String device;
  final int n;

  /// The last number this phone had from each other phone. It shows later whether two people knew of
  /// each other's work.
  final Map<String, int> seen;

  /// The day it happened, and the moment it was saved. The phone's clock may be wrong, so [at] is
  /// shown but never decides what came first.
  final Day on;
  final DateTime at;

  /// What was done, such as `weigh`, and the version of what is in [data].
  final String kind;
  final int v;

  /// The animals, groups and other things this belongs to in the history.
  final List<String> about;
  final String? session;

  final Data data;
  final List<Change> changes;

  /// The record this one takes the place of. Without changes and data, that one is taken back.
  final String? corrects;

  /// The question of two phones that disagreed, which this record answers.
  final String? answers;
  final String? reason;

  /// Whether this phone already had [other] when it saved this one.
  bool knew(Record other) => device == other.device ? n > other.n : (seen[other.device] ?? 0) >= other.n;

  Data toLine() => {
    'id': id,
    'farm': farm,
    'person': person,
    'device': device,
    'n': n,
    'seen': seen,
    'on': on.text,
    'at': at.toUtc().toIso8601String(),
    'kind': kind,
    'v': v,
    if (about.isNotEmpty) 'about': about,
    if (session != null) 'session': session,
    if (data.isNotEmpty) 'data': data,
    if (changes.isNotEmpty) 'changes': [for (final change in changes) change.toLine()],
    if (corrects != null) 'corrects': corrects,
    if (answers != null) 'answers': answers,
    if (reason != null) 'reason': reason,
  };

  static Record fromLine(Data line) => Record(
    id: line['id'] as String,
    farm: line['farm'] as String,
    person: line['person'] as String,
    device: line['device'] as String,
    n: line['n'] as int,
    seen: (line['seen'] as Map).cast(),
    on: Day(line['on'] as String),
    at: DateTime.parse(line['at'] as String),
    kind: line['kind'] as String,
    v: line['v'] as int,
    about: (line['about'] as List? ?? const []).cast(),
    session: line['session'] as String?,
    data: line['data'] as Data? ?? const {},
    changes: [for (final change in line['changes'] as List? ?? const []) Change.fromLine(change as Data)],
    corrects: line['corrects'] as String?,
    answers: line['answers'] as String?,
    reason: line['reason'] as String?,
  );
}

/// One thing that is different afterwards: the [what] of [of] is now [to].
class Change {
  const Change(this.of, this.what, this.to);

  final String of, what;
  final Object? to;

  Data toLine() => {'of': of, 'what': what, 'to': to};
  static Change fromLine(Data line) => Change(line['of'] as String, line['what'] as String, line['to']);
}

/// Everything a record can change. The whole farm is worked out from these.
///
/// These words stand in saved files for good. Adding one needs a change of the code design, because an
/// older app doesn't know it.
abstract final class What {
  /// What a new thing is: one of [Type]. Every thing starts with this change.
  static const type = 'type';

  /// It is not on the farm any more, and why: sold, died or removed.
  static const left = 'left';
  static const name = 'name';

  // An animal. Its kind is cow, heifer, bull, steer or calf.
  static const tag = 'tag', colour = 'colour', kind = 'kind', born = 'born', breed = 'breed', group = 'group';

  /// Female or male, and the IDs of its parents.
  static const sex = 'sex', mother = 'mother', father = 'father';

  /// What waits for someone, see `attention.dart`. Each is empty again when it is solved.
  static const missing = 'missing', check = 'check', reminder = 'reminder', count = 'count';

  /// It stays without a tag, so nobody has to give it one.
  static const untagged = 'untagged';

  /// What the app has no place of its own for, such as a column of the farmer's own list: the name of each
  /// and what stands in it. It is shown and never calculated with.
  static const details = 'details';

  /// Two phones added the same animal. This one is the other one.
  static const sameAs = 'sameAs';

  /// The last day on which it may not be slaughtered. Of several, the latest counts.
  static const noSlaughterUntil = 'noSlaughterUntil';

  // A group.
  static const camp = 'camp';

  // A person.
  static const profile = 'profile', photo = 'photo';

  // A farm: whether it is made of invented cattle, and a tag colour that was added.
  static const sample = 'sample', tagColour = 'tagColour';

  // A product: what stands on its label.
  static const label = 'label';

  // A session: its groups, animals and jobs, whether it is open, and who records in it.
  static const groups = 'groups', animals = 'animals', jobs = 'jobs';
  static const open = 'open', recorder = 'recorder', asked = 'asked';
}

/// What a thing can be.
abstract final class Type {
  static const farm = 'farm', person = 'person', animal = 'animal', group = 'group', camp = 'camp';
  static const product = 'product', session = 'session';
}

/// A day on the calendar, such as 2027-01-04, without a time or a time zone.
extension type const Day(String text) {
  Day.of(DateTime moment)
    : text =
          '${moment.year.toString().padLeft(4, '0')}-'
          '${moment.month.toString().padLeft(2, '0')}-${moment.day.toString().padLeft(2, '0')}';

  int daysUntil(Day other) => other._utc.difference(_utc).inDays;
  Day plus(int days) => Day.of(_utc.add(Duration(days: days)));
  bool isAfter(Day other) => text.compareTo(other.text) > 0;

  DateTime get _utc => DateTime.parse('${text}T00:00:00Z');
}
