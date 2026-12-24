import '../cattle.dart';
import '../farm.dart';
import '../record.dart';
import 'list_animal.dart';
import 'loads.dart';

/// What a farmer has to say about some rows. The other rows can be loaded without it.
class ListQuestion {
  const ListQuestion(this.about, this.key, this.rows);

  final Asks about;

  /// Under this the answer is kept.
  final String key;
  final List<ListAnimal> rows;
}

enum Asks {
  /// Rows are crossed out. Are those cattle gone?
  struck,

  /// A tag stands in the list twice. One animal or two?
  twice,

  /// A row has no tag.
  noTag,
}

/// The answers. To a tag that is there twice, the ID of the row that is right is an answer too.
abstract final class Says {
  static const load = 'load', leaveOut = 'leave-out', bothAreRight = 'both';
}

/// Sorts the rows of a list before anything is saved: what can be loaded, what waits for an answer, and
/// what stays out and why. It changes nothing.
class ListCheck {
  ListCheck(Farm farm, List<ListAnimal> rows, {this.answers = const {}}) {
    final inHerdNow = {for (final animal in farm.cattle) sameTag(animal.tag)};
    final left = {for (final tag in farm.tagsThatLeft) sameTag(tag)};
    final loaded = _known(rows, farm.loadedRows), putAway = _known(rows, farm.leftOutRows);

    final open = <ListAnimal>[], struck = <ListAnimal>[];
    for (final row in rows) {
      final tag = sameTag(row.tag);
      if (!row.isAnimal) {
        noAnimal.add(row);
      } else if (row.gone) {
        gone.add(row);
      } else if (tag.isNotEmpty ? inHerdNow.contains(tag) : loaded.contains(row.id)) {
        inHerd.add(row);
      } else if (tag.isNotEmpty && left.contains(tag)) {
        leftHerd.add(row);
      } else if (putAway.contains(row.id)) {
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
    final place = {for (final (at, row) in rows.indexed) row.id: at};
    for (final list in [ready, waiting, leftOut]) {
      list.sort((a, b) => place[a.id]!.compareTo(place[b.id]!));
    }
  }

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

/// The IDs of the [rows] that are the same as one of the [earlier] rows. Each earlier row counts for one row:
/// the one in the same place, or else another one with the same in it, because a list gets new rows.
Set<String> _known(List<ListAnimal> rows, List<RowMark> earlier) {
  final left = [...earlier], known = <String>{};
  for (final samePlace in [true, false]) {
    for (final row in rows) {
      if (left.isEmpty || known.contains(row.id)) continue;
      final at = left.indexWhere((one) => one.mark == row.mark && (!samePlace || one.id == row.id));
      if (at < 0) continue;
      left.removeAt(at);
      known.add(row.id);
    }
  }
  return known;
}

extension TagsThatLeft on Farm {
  /// The tags of cattle that were sold, died or left in another way. A list can still have them.
  Set<String> get tagsThatLeft => worked('tags that left', () {
    final tags = <String>{};
    for (final record in records) {
      for (final change in record.changes) {
        if (change.what != What.left || now(change.of, What.type) != Type.animal || has(change.of)) continue;
        tags.add(now(change.of, What.tag) as String? ?? '');
      }
    }
    return tags..remove('');
  });
}
