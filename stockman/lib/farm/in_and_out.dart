import 'breed.dart';
import 'cattle.dart';
import 'farm.dart';
import 'farm_book.dart';
import 'people.dart';
import 'problems.dart';
import 'record.dart';
import 'sessions.dart';

/// A calf before it is saved.
class NewCalf {
  const NewCalf({required this.sex, this.bornDead = false, this.tag = '', this.colour = '', this.grams});

  /// A calf that was castrated is no bull any more, but still a calf.
  static const female = 'female', male = 'male', steer = 'steer';

  /// [female] or [male].
  final String sex;
  final bool bornDead;

  /// Empty when it has none yet.
  final String tag;
  final String colour;

  /// The weight at birth, in whole grams.
  final int? grams;
}

/// How cattle join and leave the herd, besides typing the tags of those that were always there.
extension InAndOut on FarmBook {
  /// Calves join the group of their mother. [breed] is what the farmer sees and can change. Without it a calf
  /// gets half of each parent.
  Future<Record> recordBirth(
    String mother,
    List<NewCalf> calves, {
    String? father,
    Breed? breed,
    String note = '',
    Day? on,
  }) => save(Act.recordWork, (farm) {
    if (![mother, ?father].every(farm.has)) throw FarmProblem.gone;
    if (calves.isEmpty) throw FarmProblem.empty;
    final cow = farm.animal(mother)!, day = on ?? today;
    final tags = <String>{};
    for (final tag in calves.where((calf) => !calf.bornDead).map((calf) => calf.tag.trim())) {
      if (tag.isEmpty) continue;
      if (farm.tagInUse(tag) || !tags.add(tag)) throw FarmProblem.tagInUse;
      if (farm.tagHasLeft(tag)) throw FarmProblem.tagHasLeft;
    }
    final ids = [for (final calf in calves) calf.bornDead ? null : newId()];
    final mixed = breed ?? Breed.ofCalf(cow.breed, father == null ? null : farm.animal(father)!.breed);
    return Entry(
      'born',
      on: day,
      about: [mother, ...ids.nonNulls],
      data: {
        'calves': [
          for (final (index, calf) in calves.indexed)
            {
              'sex': calf.sex,
              'animal': ?ids[index],
              if (calf.bornDead) 'dead': true,
              if (!calf.bornDead) 'grams': ?calf.grams,
            },
        ],
        if (note.trim().isNotEmpty) 'note': note.trim(),
      },
      changes: [
        // With her first calf she is a cow, also when it was born dead.
        if (cow.kind == 'heifer') Change(mother, What.kind, 'cow'),
        for (final (index, calf) in calves.indexed)
          if (ids[index] case final id?) ...[
            Change(id, What.type, Type.animal),
            if (calf.tag.trim().isNotEmpty) Change(id, What.tag, calf.tag.trim()),
            Change(id, What.colour, calf.colour.isEmpty ? cow.colour : calf.colour),
            Change(id, What.kind, 'calf'),
            Change(id, What.sex, calf.sex),
            if (cow.group != null) Change(id, What.group, cow.group),
            if (mixed != null) Change(id, What.breed, mixed.toData()),
            Change(id, What.born, day.text),
            Change(id, What.mother, mother),
            if (father != null) Change(id, What.father, father),
          ],
      ],
    );
  });

  /// [cents] is the price of all of them together, in whole cents.
  Future<Record> buyCattle(List<NewAnimal> animals, {required String from, int? cents, Day? on}) => save(
    Act.changeHerd,
    (farm) {
      if (from.trim().isEmpty) throw FarmProblem.empty;
      return cattleEntry(farm, animals, kind: 'bought', on: on, data: {'from': from.trim(), 'cents': ?cents});
    },
  );

  /// [to] is farmer, auction or abattoir. Whoever may not be slaughtered yet on that day is named in the
  /// record.
  Future<Record> sellCattle(
    List<String> animals, {
    required String to,
    required String buyer,
    int? cents,
    Day? on,
  }) => save(Act.changeHerd, (farm) {
    if (buyer.trim().isEmpty) throw FarmProblem.empty;
    final day = on ?? today;
    return _leaves(
      farm,
      'sold',
      animals,
      on: day,
      data: {
        'to': to,
        'buyer': buyer.trim(),
        'cents': ?cents,
        if (farm.notForSlaughter(animals, day) case final early when early.isNotEmpty) 'early': early,
      },
      reason: 'Sold',
    );
  });

  Future<Record> recordDeath(String animal, {required String cause, String note = '', Day? on}) => save(
    Act.changeHerd,
    (farm) => _leaves(
      farm,
      'died',
      [animal],
      on: on ?? today,
      data: {'cause': cause, if (note.trim().isNotEmpty) 'note': note.trim()},
      reason: 'Died',
    ),
  );

  Entry _leaves(
    Farm farm,
    String how,
    List<String> animals, {
    required Day on,
    required Data data,
    required String reason,
  }) {
    if (animals.isEmpty) throw FarmProblem.empty;
    if (!animals.every(farm.has)) throw FarmProblem.gone;
    final skips = farm.skipsFor(animals);
    return Entry(
      how,
      on: on,
      about: [...animals, ...skips.about],
      data: {...data, ...skips.data},
      changes: [for (final animal in animals) Change(animal, What.left, how)],
      // It stands beside the jobs that are skipped in an open session.
      reason: reason,
    );
  }

  /// It was not sold or dead after all. Everything it had is still there.
  Future<Record> returnToHerd(String animal) => save(Act.changeHerd, (farm) {
    final now = farm.animal(animal);
    if (now == null || !farm.gone.any((one) => one.id == animal)) throw FarmProblem.alreadyDone;
    final groupIsGone = now.group != null && !farm.has(now.group!);
    return Entry(
      'returned',
      about: [animal],
      changes: [Change(animal, What.left, null), if (groupIsGone) Change(animal, What.group, null)],
    );
  });
}

/// An animal that was sold while a dose still kept it from slaughter, and nobody knew that at the sale.
typedef SoldTooEarly = ({String animal, Record sale, Record dose, Day until});

extension SlaughterDates on Farm {
  /// The dose came from another phone after the sale. What the seller did know stands in the sale itself.
  List<SoldTooEarly> get soldTooEarly => worked('soldTooEarly', () {
    final found = <SoldTooEarly>[];
    for (final animal in gone.where((one) => one.left == 'sold')) {
      final sale = changes(animal.id, What.left).last.record;
      final known = (sale.data['early'] as List? ?? const []).contains(animal.id);
      if (known || !animal.mayNotBeSlaughtered(sale.on)) continue;
      final until = animal.noSlaughterUntil!;
      final dose = [animal.id, ...twins(animal.id)]
          .expand((one) => changes(one, What.noSlaughterUntil))
          .firstWhere((one) => one.to == until.text && !wasDiscarded(one.record));
      found.add((animal: animal.id, sale: sale, dose: dose.record, until: until));
    }
    return found;
  });

  /// Those of [animals] that a dose, a treatment or a dip still keeps from slaughter on that day.
  List<String> notForSlaughter(List<String> animals, Day on) => [
    for (final id in animals)
      if (animal(id)?.mayNotBeSlaughtered(on) ?? false) id,
  ];
}
