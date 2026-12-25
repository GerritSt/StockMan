import '../cattle.dart';
import '../farm.dart';
import '../record.dart';
import 'list_animal.dart';
import 'list_weight.dart';
import 'loads.dart';
import 'weight_check.dart';

/// What a farmer has to say about some rows. The other rows can be loaded without it.
class ListQuestion {
  const ListQuestion(
    this.about,
    this.key,
    this.rows, {
    this.weights = const [],
    this.day,
    this.around = const [],
  });

  final Asks about;

  /// Under this the answer is kept.
  final String key;
  final List<ListAnimal> rows;

  /// The old weights that it is about.
  final List<ListWeight> weights;

  /// The day of the weighing, when that is known.
  final Day? day;

  /// Every weight of that animal by day, when one of them is odd.
  final List<WeightAround> around;

  bool get isAboutWeights => weights.isNotEmpty;
}

enum Asks {
  /// Rows are crossed out. Are those cattle gone?
  struck,

  /// A tag stands in the list twice. One animal or two?
  twice,

  /// A row has no tag.
  noTag,

  /// A column with weights says no day.
  day,

  /// A weight is far from the others of that animal.
  oddWeight,

  /// An animal has two different weights on one day.
  sameDay,

  /// Weights of tags that are not in the herd, and nowhere else in the list.
  notInHerd,
}

/// The answers. To a tag that is there twice, the ID of the row that is right is an answer too. For two weights
/// on one day it is the ID of the right weight, and for a column without a day the day itself.
abstract final class Says {
  static const load = 'load', leaveOut = 'leave-out', bothAreRight = 'both';

  /// The weights stay on the animal in the farmer's own words.
  static const note = 'note';
}

/// Sorts the rows of a list before anything is saved: what can be loaded, what waits for an answer, and
/// what stays out and why. It changes nothing.
class ListCheck {
  /// [weights] are old weights that waited since an earlier look, without their row.
  ListCheck(Farm farm, List<ListAnimal> rows, {this.answers = const {}, List<ListWeight> weights = const []})
    : weights = WeightCheck(farm, answers) {
    final inHerdNow = {for (final animal in farm.cattle) sameTag(animal.tag)};
    final left = {for (final animal in farm.gone) sameTag(animal.tag)};
    final loaded = _known(rows, farm.loadedRows), putAway = _known(rows, farm.leftOutRows);

    final open = <ListAnimal>[], struck = <ListAnimal>[], weighings = <ListAnimal>[];
    for (final row in rows) {
      final tag = sameTag(row.tag);
      if (!row.isAnimal) {
        noAnimal.add(row);
      } else if (row.isWeighing) {
        weighings.add(row);
      } else if (row.gone) {
        gone.add(row);
      } else if (tag.isNotEmpty ? inHerdNow.contains(tag) : loaded.containsKey(row.id)) {
        inHerd.add(row);
      } else if (tag.isNotEmpty && left.contains(tag)) {
        leftHerd.add(row);
      } else if (putAway.containsKey(row.id)) {
        leftOutBefore.add(row);
      } else {
        (row.struck ? struck : open).add(row);
      }
    }

    if (struck.isNotEmpty) {
      final question = ListQuestion(Asks.struck, 'struck', struck), answer = answers[question.key];
      questions.add(question);
      (switch (answer) {
        Says.load => open,
        Says.leaveOut => leftOut,
        _ => waiting,
      }).addAll(struck);
      // They go back to their place between the others.
      if (answer == Says.load) open.sort((a, b) => rows.indexOf(a).compareTo(rows.indexOf(b)));
    }

    final byTag = <String, List<ListAnimal>>{}, noTag = <ListAnimal>[];
    for (final row in open) {
      row.tag.isEmpty ? noTag.add(row) : (byTag[sameTag(row.tag)] ??= []).add(row);
    }
    for (final MapEntry(key: tag, value: same) in byTag.entries) {
      if (same.length == 1) {
        ready.add(same.single);
        continue;
      }
      final question = ListQuestion(Asks.twice, 'twice:$tag', same), answer = answers[question.key];
      questions.add(question);
      if (answer == Says.bothAreRight) {
        ready.addAll(same);
        withoutTag.addAll([for (final row in same.skip(1)) row.id]);
      } else if (same.any((row) => row.id == answer)) {
        ready.add(same.firstWhere((row) => row.id == answer));
        leftOut.addAll(same.where((row) => row.id != answer));
      } else {
        waiting.addAll(same);
      }
    }
    for (final row in noTag) {
      final question = ListQuestion(Asks.noTag, 'no-tag:${row.id}', [row]);
      questions.add(question);
      (switch (answers[question.key]) {
        Says.load => ready,
        Says.leaveOut => leftOut,
        _ => waiting,
      }).add(row);
    }
    _weigh(farm, weighings, weights, loaded, left);
    final place = {for (final (at, row) in rows.indexed) row.id: at};
    for (final list in [ready, waiting, leftOut]) {
      list.sort((a, b) => place[a.id]!.compareTo(place[b.id]!));
    }
  }

  /// Finds the animal of each old weight, and then sorts the weights.
  void _weigh(
    Farm farm,
    List<ListAnimal> weighings,
    List<ListWeight> waited,
    Map<String, RowMark> loaded,
    Set<String> left,
  ) {
    final herd = <String, Animal>{};
    for (final animal in farm.cattle) {
      if (animal.tag.isNotEmpty) herd.putIfAbsent(sameTag(animal.tag), () => animal);
    }
    final byTag = {
      for (final row in ready.reversed)
        if (row.tag.isNotEmpty) sameTag(row.tag): row,
    };
    final stillAsked = {
      for (final row in waiting)
        if (row.tag.isNotEmpty) sameTag(row.tag),
    };
    final stayOut = {
      ...left,
      for (final row in [...gone, ...leftOut, ...leftOutBefore])
        if (row.tag.isNotEmpty) sameTag(row.tag),
    };

    // Weights of a tag that is nowhere else are one question for all those tags.
    final loose = [
      for (final row in weighings)
        for (final weight in row.weights) (weight, row.struck),
      for (final weight in waited)
        if (weight.animal == null) (weight, false),
    ];
    final unknown = <String, List<ListWeight>>{};
    for (final (weight, struck) in loose) {
      final tag = sameTag(weight.tag);
      if (struck || weight.grams == null) continue;
      if (herd.containsKey(tag) || byTag.containsKey(tag)) continue;
      if (stillAsked.contains(tag) || stayOut.contains(tag)) continue;
      (unknown[tag] ??= []).add(weight);
    }
    final unknownAnswer = answers[Asks.notInHerd.name];
    if (unknown.isNotEmpty) {
      questions.add(
        ListQuestion(
          Asks.notInHerd,
          Asks.notInHerd.name,
          const [],
          weights: [for (final weights in unknown.values) ...weights],
        ),
      );
      if (unknownAnswer == Says.load) {
        for (final MapEntry(key: tag, value: weights) in unknown.entries) {
          final first = weights.first;
          final row = ListAnimal(sheet: first.sheet, row: first.row, tag: first.tag);
          ready.add(row);
          byTag[tag] = row;
        }
      }
    }

    for (final row in ready) {
      for (final weight in row.weights) {
        weights.take(weight, row.id, born: row.born);
      }
    }
    for (final row in inHerd) {
      final animal = row.tag.isEmpty ? farm.animal(loaded[row.id]?.animal ?? '') : herd[sameTag(row.tag)];
      for (final weight in row.weights) {
        animal == null
            ? weights.leaveOut(weight, StaysOut.cattleOut)
            : weights.take(weight, animal.id, born: animal.born);
      }
    }
    for (final row in waiting) {
      for (final weight in row.weights) {
        weights.take(weight, null);
      }
    }
    for (final row in [...gone, ...leftHerd, ...leftOut, ...leftOutBefore]) {
      for (final weight in row.weights) {
        weights.leaveOut(weight, StaysOut.cattleOut);
      }
    }
    for (final weight in waited) {
      if (weight.animal case final id?) {
        farm.has(id)
            ? weights.take(weight, id, born: farm.animal(id)?.born)
            : weights.leaveOut(weight, StaysOut.cattleOut);
      }
    }
    for (final (weight, struck) in loose) {
      final tag = sameTag(weight.tag), animal = herd[tag], row = byTag[tag];
      if (struck) {
        weights.leaveOut(weight, StaysOut.crossedOut);
      } else if (animal != null) {
        weights.take(weight, animal.id, born: animal.born);
      } else if (row != null) {
        weights.take(weight, row.id, born: row.born);
      } else if (weight.grams == null) {
        weights.leaveOut(weight, StaysOut.notAWeight);
      } else if (stillAsked.contains(tag)) {
        weights.waiting.add((animal: null, weight: weight));
      } else if (stayOut.contains(tag)) {
        weights.leaveOut(weight, StaysOut.cattleOut);
      } else if (unknownAnswer == Says.leaveOut) {
        weights.leaveOut(weight, StaysOut.byFarmer);
      } else {
        weights.waiting.add((animal: null, weight: weight));
      }
    }
    weights.finish();
    // The day of a column comes before what stands in one cell.
    questions.addAll(weights.questions);
  }

  /// The old weights in the list.
  final WeightCheck weights;

  /// By the key of each question.
  final Map<String, String> answers;

  final ready = <ListAnimal>[], waiting = <ListAnimal>[];

  /// The farmer said to leave these out.
  final leftOut = <ListAnimal>[];

  /// The farmer said so when an earlier list was loaded.
  final leftOutBefore = <ListAnimal>[];

  /// These stay out by themselves: already in the herd, once in the herd, sold or dead by the list, and
  /// rows that are no animal.
  final inHerd = <ListAnimal>[], leftHerd = <ListAnimal>[], gone = <ListAnimal>[], noAnimal = <ListAnimal>[];

  /// The rows that are loaded without a tag, because another animal has the same one. A tag belongs to one
  /// animal, so the farmer gives this one another tag later.
  final withoutTag = <String>{};

  /// Every question, also those that have an answer.
  final questions = <ListQuestion>[];
  Iterable<ListQuestion> get unanswered => questions.where((question) => !answers.containsKey(question.key));
}

/// Which of the [earlier] rows each of the [rows] is, by the ID of the row. Each earlier row counts for one row:
/// the one in the same place, or else another one with the same in it, because a list gets new rows.
Map<String, RowMark> _known(List<ListAnimal> rows, List<RowMark> earlier) {
  final left = [...earlier], known = <String, RowMark>{};
  for (final samePlace in [true, false]) {
    for (final row in rows) {
      if (left.isEmpty || known.containsKey(row.id)) continue;
      final at = left.indexWhere((one) => one.mark == row.mark && (!samePlace || one.id == row.id));
      if (at >= 0) known[row.id] = left.removeAt(at);
    }
  }
  return known;
}
