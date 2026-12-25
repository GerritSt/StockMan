import 'cattle.dart';
import 'farm.dart';
import 'farm_book.dart';
import 'in_and_out.dart';
import 'list/list_animal.dart';
import 'list/loads.dart';
import 'people.dart';
import 'problems.dart';
import 'record.dart';

/// What an animal is and where it comes from, in the order of its card. Each can be put right later.
enum Detail { kind, breed, born, mother, father, colour }

/// What can be picked for [Detail.kind]. A calf is a heifer calf, a bull calf, or a steer calf when it
/// was castrated.
const heiferCalf = 'heifer calf', bullCalf = 'bull calf', steerCalf = 'steer calf';
const kindsToPick = ['cow', 'heifer', 'bull', 'steer', heiferCalf, bullCalf, steerCalf];

/// A birth date as far as the farmer knows it: 2021, 2021-09 or 2021-09-03.
extension type const Born(String text) {
  bool get isWholeDay => text.length == 10;
}

extension Details on Farm {
  /// What is known, in one word that a record can keep: a kind of [kindsToPick] or a calf, the data of a
  /// breed, the text of a [Born], the ID of a parent, or a colour. Null when nobody knows it.
  Object? detail(String animal, Detail detail) => switch (detail) {
    Detail.kind => _kind(animal),
    Detail.breed => now(animal, What.breed),
    Detail.born => now(animal, What.born) ?? _bornInWords(animal),
    Detail.mother => now(animal, What.mother),
    Detail.father => now(animal, What.father),
    Detail.colour => now(animal, What.colour),
  };

  String? _kind(String animal) => switch ((now(animal, What.kind), now(animal, What.sex))) {
    (null || '', _) => null,
    ('calf', NewCalf.female) => heiferCalf,
    ('calf', NewCalf.male) => bullCalf,
    ('calf', NewCalf.steer) => steerCalf,
    (final kind, _) => kind as String,
  };

  /// A year or month stands with the farmer's own words from a list, because it is no day.
  String? _bornInWords(String animal) => detailsOf(animal)[Kept.born];

  /// The cattle that can be its mother or its father: never itself, nor one that came from it.
  List<Animal> parentsFor(String animal, Detail parent) => [
    for (final one in cattle)
      if (_canBe(one, parent) && !_comesFrom(one.id, animal)) one,
  ];

  bool _canBe(Animal one, Detail parent) => parent == Detail.mother ? one.canCalve : one.kind == 'bull';

  bool _comesFrom(String one, String animal, [int deep = 0]) =>
      one == animal ||
      deep < 20 &&
          [
            now(one, What.mother),
            now(one, What.father),
          ].nonNulls.any((parent) => _comesFrom(parent as String, animal, deep + 1));

  /// Its calves, as mother or as father.
  List<String> calvesOf(String animal) => [
    for (final one in ever(Type.animal))
      if (now(one, What.mother) == animal || now(one, What.father) == animal) one,
  ];
}

extension DetailActions on FarmBook {
  /// Puts one detail of an animal right. [to] is what [Details.detail] gives, or null when nobody knows it. What it
  /// was stays in the record.
  Future<Record> fixDetail(String animal, Detail detail, Object? to) => save(Act.changeHerd, (farm) {
    if (!farm.has(animal)) throw FarmProblem.gone;
    final was = farm.detail(animal, detail);
    // A breed is a list of parts, so it is compared by what it says.
    if ('$was' == '$to') throw FarmProblem.alreadyDone;
    final changes = switch (detail) {
      Detail.kind => _kind(farm, animal, to as String? ?? (throw FarmProblem.empty)),
      Detail.breed => [Change(animal, What.breed, to)],
      Detail.born => _born(farm, animal, to == null ? null : Born(to as String)),
      Detail.mother || Detail.father => _parent(farm, animal, detail, to as String?),
      Detail.colour => [Change(animal, What.colour, to ?? (throw FarmProblem.empty))],
    };
    return Entry(
      'details-fixed',
      about: [animal],
      data: {'detail': detail.name, 'was': ?was, 'now': ?to},
      changes: changes,
    );
  });

  List<Change> _kind(Farm farm, String animal, String to) {
    final sex = switch (to) {
      'cow' || 'heifer' || heiferCalf => NewCalf.female,
      'steer' || steerCalf => NewCalf.steer,
      _ => NewCalf.male,
    };
    return [
      Change(animal, What.kind, const {heiferCalf, bullCalf, steerCalf}.contains(to) ? 'calf' : to),
      if (farm.now(animal, What.sex) != sex) Change(animal, What.sex, sex),
    ];
  }

  List<Change> _born(Farm farm, String animal, Born? to) {
    final day = to != null && to.isWholeDay ? to.text : null, words = day == null ? to?.text : null;
    if ((day ?? words ?? '').compareTo(today.text) > 0) throw FarmProblem.empty;
    final details = {...farm.detailsOf(animal)}..remove(Kept.born);
    if (words != null) details[Kept.born] = words;
    return [
      if (farm.now(animal, What.born) != day) Change(animal, What.born, day),
      if (farm.detailsOf(animal)[Kept.born] != words) Change(animal, What.details, details),
    ];
  }

  List<Change> _parent(Farm farm, String animal, Detail parent, String? to) {
    if (to != null && !farm.parentsFor(animal, parent).any((one) => one.id == to)) throw FarmProblem.gone;
    final inWords = parent == Detail.mother && farm.detailsOf(animal).containsKey(Kept.mother);
    return [
      Change(animal, parent == Detail.mother ? What.mother : What.father, to),
      // The list named a mother that the app didn't know. Now it does.
      if (inWords) Change(animal, What.details, {...farm.detailsOf(animal)}..remove(Kept.mother)),
    ];
  }
}
