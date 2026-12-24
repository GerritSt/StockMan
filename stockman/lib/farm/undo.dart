import 'cattle.dart';
import 'farm.dart';
import 'farm_book.dart';
import 'people.dart';
import 'problems.dart';
import 'record.dart';

/// What can be undone, and whether that changes the herd so that a worker may not do it.
const _undoable = {
  'treated': Act.recordWork,
  'check-answered': Act.recordWork,
  'missing': Act.recordWork,
  'found': Act.recordWork,
  'reminder-set': Act.recordWork,
  'attention-done': Act.recordWork,
  'tag-changed': Act.recordWork,
  'born': Act.recordWork,
  'dipped': Act.recordWork,
  'vet-visited': Act.recordWork,
  'counted': Act.recordWork,
  'bought': Act.changeHerd,
  'sold': Act.changeHerd,
  'died': Act.changeHerd,
  'returned': Act.changeHerd,
  'cattle-sorted': Act.changeHerd,
  'group-moved': Act.changeHerd,
};

extension Undo on FarmBook {
  /// Takes back what was just saved. It is one more record, so both stay in the history.
  ///
  /// It is refused when something happened since: a calf that was weighed can't be unborn, and a tag that was
  /// changed twice doesn't go back to the first.
  Future<Record> undo(Record record) =>
      save(_undoable[record.kind] ?? (throw ArgumentError(record.kind)), (farm) {
        if (farm.wasTakenBack(record)) throw FarmProblem.alreadyDone;
        for (final Change(:of, :what) in record.changes) {
          if (what == What.type && farm.history(of).length > 1) throw FarmProblem.inUse;
          // Of the slaughter dates the latest counts, whichever came last.
          final last = farm.changes(of, what).lastOrNull?.record;
          if (what != What.noSlaughterUntil && last != record) throw FarmProblem.inUse;
          if (what == What.tag && _oldTagIsTaken(farm, record, of)) throw FarmProblem.tagInUse;
        }
        return Entry(
          record.kind,
          v: record.v,
          on: record.on,
          about: record.about,
          session: record.session,
          corrects: record.id,
        );
      });

  bool _oldTagIsTaken(Farm farm, Record record, String animal) {
    final old = farm.before(record, animal, What.tag) as String? ?? '';
    return old.isNotEmpty && farm.cattle.any((other) => other.id != animal && other.tag == old);
  }
}
