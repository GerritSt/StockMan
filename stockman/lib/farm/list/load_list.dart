import '../cattle.dart';
import '../farm.dart';
import '../farm_book.dart';
import '../people.dart';
import '../problems.dart';
import '../record.dart';
import 'list_animal.dart';
import 'list_check.dart';
import 'list_groups.dart';
import 'loads.dart';
import 'old_weights.dart';
import 'reading_plan.dart';
import 'weight_check.dart';

/// Cattle that come from a list are saved in parts of this many, because a record can't be too large to
/// send to another phone.
const _inOneRecord = 250;

/// So many weights that wait for an answer stand in one record.
const _waitingInOneRecord = 2000;

extension LoadActions on FarmBook {
  /// Loads the rows and the old weights of a list that are ready, and keeps the others with their questions.
  /// All of it is saved, or nothing. Gives the ID of the load.
  Future<String> loadList(
    List<ListAnimal> rows, {
    required String file,
    required ReadingPlan plan,
    Map<String, String> answers = const {},
  }) async {
    final load = newId();
    await saveTogether((draft) async {
      // The herd can have changed since the farmer looked, so the rows are sorted again.
      final check = ListCheck(draft.farm, rows, answers: answers);
      await draft._add(load, check, {
        'file': file,
        'plan': plan.toData(),
        if (check.waiting.isNotEmpty) 'waiting': [for (final row in check.waiting) row.toData()],
      });
    });
    return load;
  }

  /// Answers a question that was left open, and loads what it is about. Gives how much came in.
  Future<({int cattle, int weights})> answerList(String load, ListQuestion question, String answer) async {
    var added = (cattle: 0, weights: 0);
    await saveTogether((draft) async {
      final now = draft.farm.loads.where((one) => one.id == load).firstOrNull;
      if (now == null) throw FarmProblem.gone;
      // The other phone can have answered it first.
      final before = now.check;
      if (!before.unanswered.any((one) => one.key == question.key)) throw FarmProblem.alreadyDone;
      final check = ListCheck(
        draft.farm,
        now.waitingRows,
        weights: now.waitingWeights,
        answers: {...now.answers, question.key: answer},
      );
      // What was clear already was loaded, or taken back since.
      final clear = {for (final one in before.weights.ready) one.weight.id};
      check.weights.ready.removeWhere((one) => clear.contains(one.weight.id));
      check.weights.notes.removeWhere((animal, _) => before.weights.notes.containsKey(animal));
      added = (cattle: check.ready.length, weights: check.weights.ready.length);
      final waited = {for (final one in now.waitingWeights) one.id};
      check.weights.waiting.removeWhere((one) => waited.contains(one.weight.id));
      await draft._add(load, check, {
        'answers': {question.key: answer},
      });
    });
    return added;
  }

  Future<void> _add(String load, ListCheck check, Data receipt) async {
    final rows = check.ready, weights = check.weights, isNew = receipt['file'] != null;
    // The first record has the receipt: that of the cattle, or of the weights when no cattle come in.
    final onlyWeights = rows.isEmpty && (weights.ready.isNotEmpty || weights.notes.isNotEmpty);
    if (rows.isEmpty && !onlyWeights) {
      if (isNew) throw FarmProblem.empty;
      await save(
        Act.changeHerd,
        (_) => Entry(
          'list-answered',
          data: {
            listPart: {'load': load, ..._outOf(check), ...receipt},
          },
        ),
      );
      return;
    }
    final ids = {for (final row in rows) row.id: newId()};
    await _addCattle(load, check, ids, receipt);
    if (onlyWeights || weights.ready.isNotEmpty || weights.notes.isNotEmpty || weights.waiting.isNotEmpty) {
      await _addWeights(load, weights, ids, onlyWeights ? {..._outOf(check), ...receipt} : const {});
    }
  }

  Future<void> _addCattle(String load, ListCheck check, Map<String, String> ids, Data receipt) async {
    final rows = check.ready;
    final mothers = _mothers(farm, check, ids);
    for (var at = 0; at < rows.length; at += _inOneRecord) {
      final some = rows.skip(at).take(_inOneRecord).toList();
      await save(Act.changeHerd, (farm) {
        final groups = ListGroups(farm, newId), first = at == 0;
        final changes = [
          for (final row in some)
            ..._changesOf(row, ids[row.id]!, groups.idOf(row.group), mothers[row.id], check),
        ];
        final colours = {for (final row in some) row.colour}.difference({...farm.tagColours, ''});
        return Entry(
          'cattle-added',
          about: [for (final row in some) ids[row.id]!],
          data: {
            listPart: {
              'load': load,
              'rows': {
                for (final row in some)
                  ids[row.id]!: {'sheet': row.sheet, 'row': row.row, if (row.tag.isEmpty) 'mark': row.mark},
              },
              if (first) ...{..._outOf(check), ...receipt},
            },
          },
          changes: [
            ...groups.made,
            for (final colour in colours) Change(me.farm, What.tagColour, colour),
            ...changes,
          ],
        );
      });
    }
  }

  /// Saves the old weights: first one record that says how many there are and what waits, and then one for each
  /// day on which was weighed. Only those count as weighings, and none names a person, because nobody knows who
  /// weighed.
  Future<void> _addWeights(String load, WeightCheck weights, Map<String, String> ids, Data receipt) async {
    String idOf(String animal) => ids[animal] ?? animal;
    final wait = weights.waiting;
    for (var at = 0; at == 0 || at < wait.length; at += _waitingInOneRecord) {
      final some = wait.skip(at).take(_waitingInOneRecord);
      await save(
        Act.changeHerd,
        (farm) => Entry(
          weightsLoaded,
          about: at > 0 ? const [] : [for (final animal in weights.notes.keys) idOf(animal)],
          data: {
            listPart: {
              'load': load,
              if (at == 0) ...{'weights': weights.ready.length, 'days': weights.days.length, ...receipt},
              if (some.isNotEmpty)
                'waitingWeights': [
                  for (final (:animal, :weight) in some)
                    (animal == null ? weight : weight.of(idOf(animal))).toData(),
                ],
            },
          },
          changes: [
            if (at == 0)
              for (final MapEntry(key: animal, value: notes) in weights.notes.entries)
                Change(idOf(animal), What.details, {...farm.detailsOf(idOf(animal)), ...notes}),
          ],
        ),
      );
    }

    final byDay = <Day, List<ReadyWeight>>{};
    for (final one in weights.ready) {
      (byDay[one.on] ??= []).add(one);
    }
    for (final day in byDay.keys.toList()..sort((a, b) => a.text.compareTo(b.text))) {
      final all = byDay[day]!;
      for (var at = 0; at < all.length; at += _inOneRecord) {
        final grams = {for (final one in all.skip(at).take(_inOneRecord)) idOf(one.animal): one.grams};
        await save(
          Act.changeHerd,
          (_) => Entry(
            oldWeights,
            on: day,
            about: grams.keys.toList(),
            data: {
              listPart: {'load': load},
              'weights': grams,
            },
          ),
        );
      }
    }
  }

  Data _outOf(ListCheck check) => {
    if (check.leftOut.isNotEmpty)
      'out': [
        for (final row in check.leftOut) {'id': row.id, 'mark': row.mark},
      ],
    if (check.answers.isNotEmpty) 'answers': check.answers,
  };

  List<Change> _changesOf(ListAnimal row, String id, String? group, String? mother, ListCheck check) {
    final noTag = check.withoutTag.contains(row.id);
    final details = {
      ...row.details,
      if (row.mother.isNotEmpty && mother == null) Kept.mother: row.mother,
      if (noTag) Kept.tag: row.tag,
    };
    return [
      Change(id, What.type, Type.animal),
      Change(id, What.tag, noTag ? '' : row.tag),
      Change(id, What.colour, row.colour),
      Change(id, What.kind, row.kind),
      if (group != null) Change(id, What.group, group),
      if (row.breed != null) Change(id, What.breed, row.breed!.toData()),
      if (row.born != null) Change(id, What.born, row.born!.text),
      if (mother != null) Change(id, What.mother, mother),
      if (details.isNotEmpty) Change(id, What.details, details),
    ];
  }

  /// Takes a whole load back, with everything that its answers added. Its cattle leave the herd again. A
  /// group that was made for them goes too, unless it is used for something else by now.
  Future<void> takeBackLoad(String load) => saveTogether((draft) async {
    final now = draft.farm.loads.where((one) => one.id == load).firstOrNull;
    if (now == null) throw FarmProblem.gone;
    if (!now.canTakeBack) throw FarmProblem.inUse;
    final used = {...now.groupsMade.where(now.isUsedNow)};
    for (final record in now.records) {
      await draft._back(record, keeps: used);
    }
  });

  /// Takes only the old weights of a load back, at any time. Its cattle stay, and so does every weight that was
  /// typed in the app.
  Future<void> takeBackWeights(String load) => saveTogether((draft) async {
    final now = draft.farm.loads.where((one) => one.id == load).firstOrNull;
    if (now == null) throw FarmProblem.gone;
    if (now.weightRecords.isEmpty) throw FarmProblem.alreadyDone;
    for (final record in now.weightRecords) {
      await draft._back(record);
    }
  });

  Future<Record> _back(Record record, {Set<String> keeps = const {}}) => save(
    Act.changeHerd,
    (_) => Entry(
      record.kind,
      about: record.about,
      corrects: record.id,
      changes: [
        for (final change in record.changes)
          if (keeps.contains(change.of)) change,
      ],
    ),
  );
}

/// The ID of the mother of each row, when her tag is in the same load or in the herd. Only an exact tag
/// counts.
Map<String, String> _mothers(Farm farm, ListCheck check, Map<String, String> ids) {
  final byTag = <String, String>{
    for (final animal in farm.cattle)
      if (animal.tag.isNotEmpty) animal.tag: animal.id,
    for (final row in check.ready)
      if (row.tag.isNotEmpty && !check.withoutTag.contains(row.id)) row.tag: ids[row.id]!,
  };
  return {
    for (final row in check.ready)
      if (byTag[row.mother] case final mother? when mother != ids[row.id]) row.id: mother,
  };
}
