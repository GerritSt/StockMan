import 'cattle.dart';
import 'farm.dart';
import 'farm_book.dart';
import 'medicine.dart';
import 'people.dart';
import 'problems.dart';
import 'record.dart';

extension WholeGroups on Farm {
  /// The cattle of these groups that should be there, so without the missing ones.
  List<Animal> cattleIn(Iterable<String> groups) => [
    for (final animal in cattle)
      if (!animal.isMissing && groups.contains(animal.group)) animal,
  ];
}

/// Work that is done with whole groups at once. Moving a group stands in `groups.dart`.
extension WholeGroupActions on FarmBook {
  /// Everyone in the [groups] was dipped, except those in [notDipped] and the missing ones.
  Future<Record> dip(
    List<String> groups, {
    required String medicine,
    required int noSlaughter,
    List<String> notDipped = const [],
    Day? on,
  }) => save(Act.recordWork, (farm) {
    if (!groups.every(farm.has)) throw FarmProblem.gone;
    final day = on ?? today;
    final dipped = [
      for (final animal in farm.cattleIn(groups))
        if (!notDipped.contains(animal.id)) animal.id,
    ];
    if (dipped.isEmpty) throw FarmProblem.empty;
    final product = productCalled(farm, medicine, use: Use.dip, noSlaughter: noSlaughter);
    return Entry(
      'dipped',
      on: day,
      about: [...groups, product.id, ...dipped],
      data: {
        'groups': groups,
        'cattle': dipped.length,
        usedProduct: product.id,
        'name': medicine.trim(),
        'noSlaughter': noSlaughter,
        if (notDipped.isNotEmpty) 'notDipped': notDipped,
      },
      changes: [
        ...product.changes,
        if (noSlaughter > 0)
          for (final animal in dipped) Change(animal, What.noSlaughterUntil, day.plus(noSlaughter).text),
      ],
    );
  });

  /// Writes down how many were counted, and never changes the herd. The record says how many should have
  /// been there, and only a wrong count waits for someone.
  Future<Record> countGroup(String group, int counted) => save(Act.recordWork, (farm) {
    if (!farm.has(group)) throw FarmProblem.gone;
    return _count(farm, group, counted, farm.cattleIn([group]).length);
  });

  /// Everyone was ticked by tag, so the count was wrong and the list is right.
  Future<Record> allAreThere(String group) => save(Act.recordWork, (farm) {
    final all = farm.cattleIn([group]).length;
    return _count(farm, group, all, all, byTag: true);
  });

  Entry _count(Farm farm, String group, int counted, int expected, {bool byTag = false}) => Entry(
    'counted',
    about: [group],
    data: {'counted': counted, 'expected': expected, if (byTag) 'byTag': true},
    changes: [
      if (counted != expected)
        Change(group, What.count, {'counted': counted, 'expected': expected, 'on': today.text})
      else if (farm.now(group, What.count) != null)
        Change(group, What.count, null),
    ],
  );

  /// Puts the animals that were too many in the group where they were counted, which solves that count. One
  /// that was missing is found by that, also when it belongs to this group already.
  Future<Record> keepWhereCounted(String group, List<String> animals) => save(Act.changeHerd, (farm) {
    if (animals.isEmpty) throw FarmProblem.empty;
    if (![group, ...animals].every(farm.has)) throw FarmProblem.gone;
    final moved = [
      for (final animal in animals)
        if (farm.now(animal, What.group) != group) animal,
    ];
    return Entry(
      // Nobody moved when they all belong here. They were only missing.
      moved.isEmpty ? 'found' : 'cattle-sorted',
      about: [...animals, group],
      changes: [
        for (final animal in moved) Change(animal, What.group, group),
        for (final animal in animals)
          if (farm.now(animal, What.missing) != null) Change(animal, What.missing, null),
        Change(group, What.count, null),
      ],
    );
  });
}
