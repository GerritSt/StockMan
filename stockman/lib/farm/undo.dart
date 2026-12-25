import 'cattle.dart';
import 'farm.dart';
import 'farm_book.dart';
import 'list/old_weights.dart';
import 'people.dart';
import 'photos.dart';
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
  'breed-added': Act.changeHerd,
  'details-fixed': Act.changeHerd,
  'weaned': Act.changeHerd,
  photoAdded: Act.recordWork,
  oldWeights: Act.changeHerd,
  oldWeightWrong: Act.changeHerd,
};

/// The animal that a treatment was first written down for, and the ID of that record.
const _movedFrom = 'movedFrom', _moved = 'moved';

/// Why something is taken back later, in the words of the button.
const reasonsToTakeBack = [wrongAnimal, 'Filled in wrong', 'Did not happen', 'Entered twice'];
const wrongAnimal = 'Wrong animal';

extension Moves on Farm {
  /// The treatment on the right animal that took the place of this one. Null when it was only taken back.
  Record? movedTo(Record record) => worked('moved', () {
    return {
      for (final one in records)
        if (one.data[_moved] case final String first when !wasTakenBack(one)) first: one,
    };
  })[original(record).id];

  /// The animal that this treatment was first written down for, and by whom. Null for any other record.
  ({String animal, Record first})? movedFrom(Record record) =>
      switch ((record.data[_movedFrom], this.record(record.data[_moved] as String? ?? ''))) {
        (final String animal, final first?) => (animal: animal, first: first),
        _ => null,
      };
}

extension Undo on FarmBook {
  /// Takes back what was just saved. It is one more record, so both stay in the history.
  ///
  /// It is refused when something happened since: a calf that was weighed can't be unborn, and a tag that was
  /// changed twice doesn't go back to the first.
  Future<Record> undo(Record record) async =>
      (await saveAll(_actOf(record), (farm) => _undoing(farm, record))).first;

  /// Whether this person may take it back later. A worker may only do that with their own work of today.
  bool mayTakeBack(Record record) {
    final act = _undoable[record.kind];
    if (act == null || record.corrects != null || !may(profile, act)) return false;
    if (farm.wasTakenBack(record)) return false;
    final ownOfToday = record.person == me.person && Day.of(record.at.toLocal()) == today;
    return profile != Profile.worker || ownOfToday;
  }

  /// Why it can't be taken back now, or null when it can.
  FarmProblem? whyNotTakeBack(Record record) {
    try {
      _undoing(farm, record);
      return null;
    } on FarmProblem catch (problem) {
      return problem;
    }
  }

  /// The same as [undo], for something that was found wrong later. The [reason] stays in the history.
  Future<Record> takeBackLater(Record record, {required String reason}) async {
    final records = await saveAll(_actOf(record), (farm) {
      _mayLater(record, reason);
      return _undoing(farm, record, reason: reason);
    });
    return records.first;
  }

  /// Moves a treatment that was written down for the wrong animal to the right one: medicine, dose, day,
  /// check and slaughter date. It is one save, so the date never stands on both or on neither. Gives the
  /// treatment on the right animal.
  Future<Record> moveTreatment(Record record, {required String to}) async {
    final records = await saveAll(_actOf(record), (farm) {
      _mayLater(record, wrongAnimal);
      final now = farm.latest(record), from = record.about.first;
      if (record.kind != 'treated') throw ArgumentError(record.kind);
      if (!farm.has(to) || to == from) throw FarmProblem.gone;
      return [
        ..._undoing(farm, record, reason: wrongAnimal, keepProducts: true),
        Entry(
          record.kind,
          v: now.v,
          on: record.on,
          about: [to, ...record.about.skip(1)],
          data: {...now.data, _movedFrom: from, _moved: farm.original(record).id},
          changes: [
            for (final Change(:of, :what, to: value) in now.changes)
              // That there is nothing more to check was said of the other animal.
              if (of == from && value != null) Change(to, what, value),
          ],
        ),
      ];
    });
    return records.last;
  }

  /// Undoes [takeBackLater] and [moveTreatment] right after them: what was taken back counts again.
  Future<void> putBack(Record record) => saveAll(_actOf(record), (farm) {
    if (!farm.wasTakenBack(record)) throw FarmProblem.alreadyDone;
    final first = farm.original(record), moved = farm.movedTo(record);
    for (final Change(:of, :what) in first.changes) {
      // Someone gave it another tag or another camp since.
      final last = farm.changes(of, what).lastOrNull?.record;
      if (what == What.noSlaughterUntil || last == null || first.knew(last) || last == first) continue;
      if (farm.now(of, What.type) != Type.product) throw FarmProblem.inUse;
    }
    return [
      if (moved != null) ..._undoing(farm, moved),
      Entry(
        first.kind,
        v: first.v,
        on: first.on,
        about: first.about,
        session: first.session,
        // The first record still has the photo, and it is too heavy to send twice.
        data: {...first.data, _again: true}..remove('photo'),
        changes: [
          for (final change in first.changes)
            if (farm.now(change.of, What.type) != Type.product) change,
        ],
        corrects: first.id,
      ),
    ];
  });

  /// Stands in the record that counts again, so that it is not empty. Empty is what taken back looks like.
  static const _again = 'again';

  Act _actOf(Record record) => _undoable[record.kind] ?? (throw ArgumentError(record.kind));

  void _mayLater(Record record, String reason) {
    if (reason.trim().isEmpty) throw FarmProblem.empty;
    if (farm.wasTakenBack(record)) throw FarmProblem.alreadyDone;
    if (!mayTakeBack(record)) throw FarmProblem.notAllowed;
  }

  List<Entry> _undoing(Farm farm, Record record, {String? reason, bool keepProducts = false}) {
    if (farm.wasTakenBack(record)) throw FarmProblem.alreadyDone;
    // A medicine that was typed with this record, and that something else uses by now, stays.
    final kept = {
      for (final Change(:of, :what, :to) in record.changes)
        if (what == What.type && to == Type.product && (keepProducts || farm.history(of).length > 1)) of,
    };
    for (final Change(:of, :what) in record.changes) {
      if (kept.contains(of)) continue;
      if (what == What.type && farm.history(of).length > 1) throw FarmProblem.inUse;
      // Of the slaughter dates the latest counts, whichever came last.
      final last = farm.changes(of, what).lastOrNull?.record;
      if (what != What.noSlaughterUntil && (last == null || farm.original(last) != farm.original(record))) {
        throw FarmProblem.inUse;
      }
      if (what == What.tag && _oldTagIsTaken(farm, record, of)) throw FarmProblem.tagInUse;
    }
    return [
      Entry(
        record.kind,
        v: record.v,
        on: record.on,
        about: record.about,
        session: record.session,
        corrects: record.id,
        reason: reason,
      ),
      if (kept.isNotEmpty)
        Entry(
          'products-kept',
          changes: [
            for (final product in kept)
              for (final what in const [What.type, What.name, What.label])
                Change(product, what, farm.now(product, what)),
          ],
        ),
    ];
  }

  bool _oldTagIsTaken(Farm farm, Record record, String animal) {
    final old = farm.before(record, animal, What.tag) as String? ?? '';
    return old.isNotEmpty && farm.cattle.any((other) => other.id != animal && other.tag == old);
  }
}
