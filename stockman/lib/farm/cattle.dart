import 'farm.dart';
import 'farm_book.dart';
import 'people.dart';
import 'problems.dart';
import 'record.dart';

/// One animal as it is now. Its [id] never changes, also when its tag does.
class Animal {
  Animal(Farm farm, this.id)
    : tag = farm.now(id, What.tag) as String? ?? '',
      colour = farm.now(id, What.colour) as String? ?? '',
      kind = farm.now(id, What.kind) as String? ?? '',
      group = farm.now(id, What.group) as String?;

  final String id;

  /// The number on the ear tag, exactly as it was typed. 0017 is not 17.
  final String tag;
  final String colour, kind;
  final String? group;
}

/// An animal before it is saved.
class NewAnimal {
  const NewAnimal({required this.tag, required this.colour, required this.kind, this.group});

  final String tag, colour, kind;
  final String? group;
}

extension Cattle on Farm {
  /// The herd, in the order of the tags.
  List<Animal> get cattle => worked('cattle', () {
    return [for (final id in all(Type.animal)) Animal(this, id)]..sort((a, b) => compareTags(a.tag, b.tag));
  });

  Animal? animal(String id) => has(id) ? Animal(this, id) : null;

  /// Animals whose tag has this text in it. The exact tag comes first.
  List<Animal> find(String text) {
    final typed = text.trim();
    final found = [
      for (final animal in cattle)
        if (animal.tag.contains(typed)) animal,
    ];
    return [...found.where((a) => a.tag == typed), ...found.where((a) => a.tag != typed)];
  }

  bool tagInUse(String tag) => cattle.any((animal) => animal.tag == tag.trim());
}

extension CattleActions on FarmBook {
  /// Adds animals in one go: all of them, or none when one tag is not free.
  Future<void> addCattle(List<NewAnimal> animals) => save(Act.changeHerd, (farm) {
    final tags = <String>{};
    for (final animal in animals) {
      final tag = animal.tag.trim();
      if (tag.isEmpty) throw FarmProblem.empty;
      if (farm.tagInUse(tag) || !tags.add(tag)) throw FarmProblem.tagInUse;
    }
    final ids = [for (final _ in animals) newId()];
    return Entry(
      'cattle-added',
      about: ids,
      changes: [
        for (final (index, animal) in animals.indexed) ...[
          Change(ids[index], What.type, Type.animal),
          Change(ids[index], What.tag, animal.tag.trim()),
          Change(ids[index], What.colour, animal.colour),
          Change(ids[index], What.kind, animal.kind),
          if (animal.group != null) Change(ids[index], What.group, animal.group),
        ],
      ],
    );
  });
}

/// Tags in the order of their numbers, so 9 comes before 10. With the same number, 17 comes before 0017.
int compareTags(String a, String b) {
  final numbers = (int.tryParse(a), int.tryParse(b));
  final byNumber = switch (numbers) {
    (final x?, final y?) => x.compareTo(y),
    (null, null) => a.compareTo(b),
    (null, _) => 1,
    (_, null) => -1,
  };
  return byNumber != 0 ? byNumber : a.length.compareTo(b.length);
}
