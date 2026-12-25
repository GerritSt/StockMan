import '../farm.dart';
import '../jobs/weigh.dart';
import '../record.dart';
import '../sessions.dart';
import 'list_check.dart';
import 'list_weight.dart';

/// A weight above this is asked about, in grams. It is the same number as for a first weight at the crush.
const _heaviest = 1500000;

/// So is a weight below this part of the one before it. Gerrit saw this rule on 25 December 2026. It was not
/// tried on real herds.
const _leastOfBefore = 0.5;

/// Why an old weight stays out without a question.
enum StaysOut {
  notAWeight,

  /// The cell with the day is empty, or says no whole day.
  noDay,
  toCome,
  beforeBirth,

  /// The same animal, day and weight, twice in the list.
  sameTwice,

  /// StockMan has this weight already, or another one of that day.
  known,
  otherThatDay,

  /// Its animal stays out, such as one that was sold.
  cattleOut,
  crossedOut,

  /// The farmer said so.
  byFarmer,
}

/// One weight that can be loaded. The [animal] is an ID, or a row of the list that becomes an animal.
typedef ReadyWeight = ({String animal, Day on, int grams, ListWeight weight});

/// One weight that waits. The [animal] is null when its tag is the question.
typedef WaitingWeight = ({String? animal, ListWeight weight});

/// One weight in a question, with the others of that animal around it.
typedef WeightAround = ({Day on, int grams, bool asked});

/// Sorts the old weights of a list: what loads, what waits for an answer, and what stays out and why. It
/// changes nothing, and no number in it was changed.
class WeightCheck {
  WeightCheck(this._farm, this._answers);

  final Farm _farm;
  final Map<String, String> _answers;

  final ready = <ReadyWeight>[];

  /// These wait for an answer. Those [withTheirRow] wait for an answer about the row that they stand in.
  final waiting = <WaitingWeight>[], withTheirRow = <ListWeight>[];
  final out = <StaysOut, List<ListWeight>>{};

  /// What stays on the animal in the farmer's own words, by animal and then by heading.
  final notes = <String, Map<String, String>>{};
  final questions = <ListQuestion>[];

  Set<Day> get days => {for (final weight in ready) weight.on};

  /// The columns without a day, with their weights.
  final _columns = <String, List<ListWeight>>{};
  final _byAnimal = <String, List<ReadyWeight>>{};

  void leaveOut(ListWeight weight, StaysOut why) => (out[why] ??= []).add(weight);

  /// Takes in one weight of an [animal]. Null when its row is still a question.
  void take(ListWeight weight, String? animal, {Day? born}) {
    final grams = weight.grams;
    if (grams == null) return leaveOut(weight, StaysOut.notAWeight);
    if (weight.misses case final misses?) {
      return leaveOut(weight, misses == CellMisses.day ? StaysOut.noDay : StaysOut.toCome);
    }
    final key = dayQuestion(weight.column), answer = _answers[key];
    if (weight.on == null) (_columns[weight.column] ??= []).add(weight);
    if (animal == null) return withTheirRow.add(weight);
    final on = switch (answer) {
      null => weight.on,
      Says.leaveOut => null,
      Says.note => null,
      final day => Day(day),
    };
    switch (answer) {
      case Says.leaveOut:
        return leaveOut(weight, StaysOut.byFarmer);
      case Says.note:
        (notes[animal] ??= {})[weight.heading] = weight.text;
        return;
      case null when on == null:
        return waiting.add((animal: animal, weight: weight));
    }
    if (born != null && born.isAfter(on!)) return leaveOut(weight, StaysOut.beforeBirth);
    (_byAnimal[animal] ??= []).add((animal: animal, on: on!, grams: grams, weight: weight));
  }

  /// Asks what is not clear, after every weight was taken in.
  void finish() {
    for (final MapEntry(key: column, value: weights) in _columns.entries) {
      questions.add(ListQuestion(Asks.day, dayQuestion(column), const [], weights: weights));
    }
    for (final MapEntry(key: animal, value: weights) in _byAnimal.entries) {
      _sortOut(animal, weights);
    }
  }

  void _sortOut(String animal, List<ReadyWeight> weights) {
    final known = {
      if (_farm.has(animal))
        for (final result in _farm.results(animal, const Weigh()))
          result.latest.on: result.data[Weigh.grams]! as int,
    };
    final byDay = <Day, List<ReadyWeight>>{};
    for (final one in weights) {
      final same = byDay[one.on] ??= [];
      if (known[one.on] case final grams?) {
        leaveOut(one.weight, grams == one.grams ? StaysOut.known : StaysOut.otherThatDay);
      } else if (same.any((other) => other.grams == one.grams)) {
        leaveOut(one.weight, StaysOut.sameTwice);
      } else {
        same.add(one);
      }
    }

    final all = <Day, int>{...known}, clear = <ReadyWeight>[];
    for (final MapEntry(key: day, value: same) in byDay.entries) {
      if (same.length < 2) {
        clear.addAll(same);
        continue;
      }
      final question = ListQuestion(
        Asks.sameDay,
        'same-day:$animal:${day.text}',
        const [],
        weights: [for (final one in same) one.weight],
        day: day,
      );
      questions.add(question);
      final answer = _answers[question.key];
      for (final one in same) {
        if (answer == null) {
          waiting.add((animal: animal, weight: one.weight));
        } else if (one.weight.id == answer) {
          clear.add(one);
        } else {
          leaveOut(one.weight, StaysOut.byFarmer);
        }
      }
    }

    for (final one in clear) {
      all[one.on] = one.grams;
    }
    clear.sort((a, b) => a.on.text.compareTo(b.on.text));
    int? before;
    final days = all.keys.toList()..sort((a, b) => a.text.compareTo(b.text));
    final odd = <Day>{};
    for (final day in days) {
      final grams = all[day]!;
      if (grams > _heaviest || before != null && grams < before * _leastOfBefore) {
        odd.add(day);
      } else {
        // An odd weight says nothing about the next one.
        before = grams;
      }
    }
    for (final one in clear) {
      if (!odd.contains(one.on)) {
        ready.add(one);
        continue;
      }
      final question = ListQuestion(
        Asks.oddWeight,
        'odd:${one.weight.id}',
        const [],
        weights: [one.weight],
        day: one.on,
        around: [for (final day in days) (on: day, grams: all[day]!, asked: day == one.on)],
      );
      questions.add(question);
      switch (_answers[question.key]) {
        case Says.load:
          ready.add(one);
        case Says.leaveOut:
          leaveOut(one.weight, StaysOut.byFarmer);
        default:
          waiting.add((animal: animal, weight: one.weight));
      }
    }
  }
}

/// Under this the answer about the day of a column is kept: a day, [Says.note] or [Says.leaveOut].
String dayQuestion(String column) => 'day:$column';
