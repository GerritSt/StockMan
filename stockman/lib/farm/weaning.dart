import 'cattle.dart';
import 'farm.dart';
import 'farm_book.dart';
import 'in_and_out.dart';
import 'people.dart';
import 'problems.dart';
import 'record.dart';
import 'whole_group.dart';

/// A calf that is taken from its mother.
class WeanedCalf {
  const WeanedCalf(this.animal, {this.sex, this.grams});

  final String animal;

  /// [NewCalf.female], [NewCalf.male] or [NewCalf.steer]. Only needed when nobody filled it in yet.
  final String? sex;

  /// What it weighed that day, in whole grams. It counts as any other weight.
  final int? grams;
}

const _weaned = 'weaned', _weights = 'weights';

/// The mother of each calf on that day, by the ID of the calf.
const _mothers = 'mothers';

/// What this animal weighed when it was weaned in this record, in grams.
int? weightWhenWeaned(Record record, String animal) =>
    record.kind == _weaned ? ((record.data[_weights] as Data?)?[animal] as int?) : null;

/// The calves of this mother that were weaned in this record. Empty for any other record.
List<String> weanedFrom(Record record, String mother) => [
  for (final MapEntry(key: calf, value: one) in (record.data[_mothers] as Data? ?? const {}).entries)
    if (one == mother) calf,
];

extension Weaning on Farm {
  /// The calves of this group that should be there, in the order of the tags.
  List<Animal> calvesIn(String group) => [
    for (final animal in cattleIn([group]))
      if (animal.kind == 'calf') animal,
  ];
}

extension WeaningActions on FarmBook {
  /// Calves of one group become heifers, bulls or steers, and go to the group [to]. That can be the group
  /// they are in. It is one record for all of them, so it is taken back for all of them too.
  Future<Record> wean(List<WeanedCalf> calves, {required String from, required String to, Day? on}) =>
      save(Act.changeHerd, (farm) {
        if (calves.isEmpty) throw FarmProblem.empty;
        if (![from, to].every(farm.has)) throw FarmProblem.gone;
        final here = {for (final calf in farm.calvesIn(from)) calf.id: calf};
        // Another phone can have weaned, moved or sold one meanwhile.
        if (!calves.every((calf) => here.containsKey(calf.animal))) throw FarmProblem.gone;
        String sexOf(WeanedCalf calf) => here[calf.animal]!.sex ?? calf.sex ?? (throw FarmProblem.empty);
        final ids = {for (final calf in calves) calf.animal};
        final mothers = {
          for (final id in ids)
            if (here[id]!.mother case final mother?) id: mother,
        };
        final weights = {
          for (final calf in calves)
            if (calf.grams case final grams?) calf.animal: grams,
        };
        return Entry(
          _weaned,
          on: on,
          about: {from, to, ...ids, ...mothers.values}.toList(),
          data: {
            'from': from,
            'to': to,
            'cattle': ids.length,
            if (weights.isNotEmpty) _weights: weights,
            if (mothers.isNotEmpty) _mothers: mothers,
          },
          changes: [
            for (final calf in calves) ...[
              Change(calf.animal, What.kind, _grown[sexOf(calf)]),
              if (here[calf.animal]!.sex == null) Change(calf.animal, What.sex, sexOf(calf)),
              if (from != to) Change(calf.animal, What.group, to),
            ],
          ],
        );
      });

  static const _grown = {NewCalf.female: 'heifer', NewCalf.male: 'bull', NewCalf.steer: 'steer'};
}
