import 'record.dart';

/// Everything known about one farm, worked out from its records and nothing else.
///
/// It only understands changes, not jobs or screens. So it stays right when a record comes from a newer
/// app. What farmers ask, such as who is in Group 2, stands in a file for each subject: `cattle.dart`,
/// `groups.dart`, `sessions.dart` and so on.
class Farm {
  Farm([Iterable<Record> records = const []]) {
    records.forEach(take);
  }

  /// Every record, in the order that counts.
  final List<Record> records = [];

  final _places = <String, int>{};
  final _history = <String, List<Record>>{};
  final _corrections = <String, List<Record>>{};
  final _answers = <String, Record>{};
  final _changes = <(String what, String of), List<Standing>>{};
  final _things = <String, List<String>>{};
  final _twins = <String, List<String>>{};
  final _worked = <Object, Object?>{};

  /// Takes in the next record. A record that is already here changes nothing.
  void take(Record record) {
    if (_places.containsKey(record.id)) return;
    _worked.clear();
    _places[record.id] = records.length;
    records.add(record);
    for (final thing in {...record.about, ?record.session}) {
      (_history[thing] ??= []).add(record);
    }

    final answers = record.answers;
    if (answers != null) {
      // Someone else was first. This one only stays in the history.
      if (_answers.containsKey(answers)) return;
      _answers[answers] = record;
    }

    if (record.corrects != null) {
      final first = original(record);
      _remove(latest(first));
      (_corrections[first.id] ??= []).add(record);
    }
    _apply(record);
  }

  Record? record(String id) => switch (_places[id]) {
    final place? => records[place],
    null => null,
  };

  /// What a thing has now, such as the group of an animal.
  Object? now(String of, String what) => _changes[(what, of)]?.lastOrNull?.to;

  /// What a thing had when [record] was saved, as far as that phone knew. So a weight from before a move
  /// still belongs to the old camp, also when the move reached the service first.
  Object? then(Record record, String of, String what) {
    final place = _places[original(record).id]!;
    for (final standing in changes(of, what).reversed) {
      if (standing._place <= place && (standing._place == place || record.knew(original(standing.record)))) {
        return standing.to;
      }
    }
    return null;
  }

  /// What this thing had just before the record, as far as that phone knew. Someone else can have changed the
  /// same thing without it.
  Object? before(Record record, String of, String what) =>
      changes(of, what).where((one) => record.knew(one.record)).lastOrNull?.to;

  /// Every change of this that still counts, the first one first.
  List<Standing> changes(String of, String what) => _changes[(what, of)] ?? const [];

  /// All things of a [Type] that are on the farm.
  Iterable<String> all(String type) => (_things[type] ?? const []).where(
    (thing) => now(thing, What.type) == type && now(thing, What.left) == null,
  );

  /// Also those that left the farm.
  Iterable<String> ever(String type) =>
      (_things[type] ?? const []).where((thing) => now(thing, What.type) == type);

  bool has(String thing) => now(thing, What.type) != null && now(thing, What.left) == null;

  /// Every record about a thing, also those that were corrected or taken back.
  List<Record> history(String thing) {
    final own = _history[thing] ?? const [], twins = this.twins(thing);
    if (twins.isEmpty) return own;
    return {...own, for (final twin in twins) ...?_history[twin]}.toList()
      ..sort((a, b) => _places[a.id]!.compareTo(_places[b.id]!));
  }

  /// Other IDs of the same animal, because two phones both added it.
  List<String> twins(String thing) => _twins[thing] ?? const [];

  /// The record as it was first written, before any correction.
  Record original(Record record) {
    var first = record;
    while (first.corrects != null) {
      final earlier = this.record(first.corrects!);
      if (earlier == null) break;
      first = earlier;
    }
    return first;
  }

  /// The corrections of a record, the first one first.
  List<Record> corrections(Record record) => _corrections[original(record).id] ?? const [];

  /// The record that counts now, after its corrections.
  Record latest(Record record) => corrections(record).lastOrNull ?? original(record);

  /// Whether it was undone, or said not to have happened after all.
  bool wasTakenBack(Record record) {
    final last = latest(record);
    return last.corrects != null && last.data.isEmpty && last.changes.isEmpty;
  }

  /// The answer to a question between two phones. The first one counts.
  Record? answer(String question) => _answers[question];

  /// Keeps something that takes time to work out until the next record comes in.
  T worked<T>(Object name, T Function() work) => (_worked[name] ??= work()) as T;

  /// A correction stands where the original stood. So an old weight that is corrected today doesn't
  /// count as today's weight.
  void _apply(Record record) {
    final place = _places[original(record).id]!;
    for (final change in record.changes) {
      final standing = _changes[(change.what, change.of)] ??= [];
      var at = standing.length;
      while (at > 0 && standing[at - 1]._place > place) {
        at--;
      }
      standing.insert(at, Standing._(record, change.to, place));
      if (change.what == What.type) (_things[change.to as String] ??= []).add(change.of);
      if (change.what == What.sameAs) (_twins[change.to as String] ??= []).add(change.of);
    }
  }

  void _remove(Record record) {
    for (final change in record.changes) {
      _changes[(change.what, change.of)]?.removeWhere((standing) => standing.record == record);
      if (change.what == What.type) _things[change.to as String]?.remove(change.of);
      if (change.what == What.sameAs) _twins[change.to as String]?.remove(change.of);
    }
  }
}

/// A change that still counts, with the record that made it.
class Standing {
  const Standing._(this.record, this.to, this._place);

  final Record record;
  final Object? to;
  final int _place;
}
