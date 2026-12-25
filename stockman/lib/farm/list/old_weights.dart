import '../farm.dart';
import '../farm_book.dart';
import '../people.dart';
import '../problems.dart';
import '../record.dart';

/// The kinds of record with old weights from a list. One [weightsLoaded] says how many came in and what still
/// waits. Each [oldWeights] has the weights of one day, and its own day is the day of that weighing.
const weightsLoaded = 'weights-loaded', oldWeights = 'old-weights';

/// One of those weights is wrong. It is a record of its own, so that two phones without signal can each find
/// another one.
const oldWeightWrong = 'old-weight-wrong';

const _weights = 'weights', _of = 'of';

/// What stands in a record with old weights for this animal, in grams, also when it was found wrong later.
int? weightFromList(Record record, String animal) {
  if (record.kind != oldWeights) return null;
  return (record.data[_weights] as Data?)?[animal] as int?;
}

/// How many old weights came in together, and on how many days they were weighed. Zero for any other record.
int weightsIn(Record record) => (record.data['list'] as Data?)?['weights'] as int? ?? 0;
int daysIn(Record record) => (record.data['list'] as Data?)?['days'] as int? ?? 0;

extension OldWeights on Farm {
  /// What this animal weighed by a record with old weights, in grams. Null for any other record, and when it
  /// was found wrong.
  int? oldWeightIn(Record record, String animal) {
    final grams = weightFromList(record, animal);
    return grams == null || oldWeightFoundWrong(record, animal) != null ? null : grams;
  }

  /// The weights in a record that count, by the ID of the animal.
  Map<String, int> oldWeightsIn(Record record) => {
    if (record.kind == oldWeights)
      for (final animal in (record.data[_weights] as Data? ?? const {}).keys)
        animal: ?oldWeightIn(record, animal),
  };

  /// The record that says that this one weight is wrong, with the reason.
  Record? oldWeightFoundWrong(Record record, String animal) => worked('wrong old weights', () {
    return {
      for (final one in records)
        if (one.kind == oldWeightWrong && one.corrects == null && !wasTakenBack(one))
          (one.data[_of], one.about.single): one,
    };
  })[(original(record).id, _idIn(record, animal))];

  /// Two phones may have added the same animal. Its weight stands under one of the two IDs.
  String _idIn(Record record, String animal) =>
      twins(animal).firstWhere((one) => weightFromList(original(record), one) != null, orElse: () => animal);
}

extension OldWeightActions on FarmBook {
  /// Takes one old weight back that was wrong in the list. The others of that day stay.
  Future<Record> takeBackOldWeight(Record record, String animal, {required String reason}) => save(
    Act.changeHerd,
    (farm) {
      if (reason.trim().isEmpty) throw FarmProblem.empty;
      final id = farm._idIn(record, animal);
      if (farm.wasTakenBack(record) || farm.oldWeightIn(record, id) == null) throw FarmProblem.alreadyDone;
      return Entry(oldWeightWrong, about: [id], data: {_of: farm.original(record).id}, reason: reason.trim());
    },
  );
}
