import 'farm.dart';
import 'list/loads.dart';
import 'list/old_weights.dart';
import 'record.dart';
import 'sessions.dart';

/// One piece of work that is finished: a session, a group that moved, cattle that came in, or one of the
/// other jobs.
class WorkDone {
  const WorkDone(this.record, {required this.day, this.cattle = 0});

  /// The record that finished it. It says who and when.
  final Record record;

  /// The day of the work, also when it was written down later.
  final Day day;

  /// How many cattle came in or were sorted into a group.
  final int cattle;

  String? get session => record.kind == 'session-finished' ? record.session : null;

  /// The list that the cattle came from. Null when their tags were typed.
  String? get load => loadOf(record);

  /// The group that moved, or that all these cattle came in to. Null when they came in to none or to several.
  String? get group {
    if (record.kind == 'group-moved') return record.about.first;
    final groups = [
      for (final change in record.changes)
        if (change.what == What.group) change.to as String?,
    ];
    final all = record.kind == 'cattle-sorted' || groups.length == record.about.length;
    return all && groups.toSet().length == 1 ? groups.first : null;
  }
}

/// They say themselves what was done, in `screens/words/event_words.dart`.
const _otherJobs = {
  'treated',
  'missing',
  'died',
  'born',
  'bought',
  'sold',
  'dipped',
  'counted',
  'vet-visited',
  'weaned',
};

extension WorkDoneOnFarm on Farm {
  /// Everything that was done on this farm, the newest first. Small changes to one animal stand in the
  /// history of that animal, not here.
  List<WorkDone> get workDone => worked('work done', () {
    final done = <WorkDone>[];
    for (final record in records) {
      final work = _workIn(record);
      if (work == null) continue;
      // Tags that one person puts in one after another are one piece of work.
      if (done.lastOrNull case final last? when _goesOn(last, work)) {
        done.last = WorkDone(record, day: work.day, cattle: last.cattle + work.cattle);
      } else {
        done.add(work);
      }
    }
    // The number keeps work of the same day in its order.
    final newestFirst = done.reversed.indexed.toList()
      ..sort((a, b) {
        final byDay = b.$2.day.text.compareTo(a.$2.day.text);
        return byDay != 0 ? byDay : a.$1.compareTo(b.$1);
      });
    return [for (final (_, work) in newestFirst) work];
  });

  WorkDone? _workIn(Record record) {
    // What was taken back doesn't count, and neither does the record that says so.
    if (latest(record) != record || record.corrects != null || wasDiscarded(record)) return null;
    return switch (record.kind) {
      'session-finished' => WorkDone(record, day: session(record.session!)!.day),
      'group-moved' => WorkDone(record, day: record.on),
      // An animal that was added during a session is part of that session.
      'cattle-added' when record.session == null => WorkDone(
        record,
        day: record.on,
        cattle: record.about.length,
      ),
      'cattle-sorted' => WorkDone(
        record,
        day: record.on,
        cattle: record.changes.where((change) => change.what == What.group).length,
      ),
      // Weights that came with cattle stand in the line of that load.
      weightsLoaded when record == loadWith(record)?.records.first => WorkDone(record, day: record.on),
      _ when _otherJobs.contains(record.kind) => WorkDone(record, day: record.on),
      _ => null,
    };
  }

  bool _goesOn(WorkDone last, WorkDone next) =>
      next.cattle > 0 &&
      last.record.kind == next.record.kind &&
      last.record.person == next.record.person &&
      last.day == next.day &&
      last.load == next.load &&
      (next.load != null || last.group == next.group);
}
