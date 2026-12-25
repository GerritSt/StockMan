import 'breed.dart';
import 'farm.dart';
import 'farm_book.dart';
import 'people.dart';
import 'problems.dart';
import 'record.dart';
import 'take_over.dart';
import 'sessions.dart';

/// One animal as it is now. Its [id] never changes, also when its tag does.
class Animal {
  Animal(Farm farm, this.id)
    : tag = farm.now(id, What.tag) as String? ?? '',
      colour = farm.now(id, What.colour) as String? ?? '',
      kind = farm.now(id, What.kind) as String? ?? '',
      group = farm.now(id, What.group) as String?,
      breed = Breed.fromData(farm.now(id, What.breed)),
      born = switch (farm.now(id, What.born)) {
        final String day => Day(day),
        _ => null,
      },
      left = farm.now(id, What.left) as String?,
      sex = farm.now(id, What.sex) as String?,
      mother = farm.now(id, What.mother) as String?,
      father = farm.now(id, What.father) as String?,
      missingSince = switch (farm.now(id, What.missing)) {
        final Data missing => Day(missing['since'] as String),
        _ => null,
      },
      noSlaughterUntil = _latest(farm, id);

  final String id;

  /// The number on the ear tag, exactly as it was typed. 0017 is not 17. Empty when it has no tag yet.
  final String tag;

  /// The colour of the tag, one of [Cattle.tagColours].
  final String colour;

  /// Cow, heifer, bull, steer or calf.
  final String kind;
  final String? group;

  /// Null when nobody filled it in.
  final Breed? breed;
  final Day? born;

  /// Whether it can have a calf.
  bool get canCalve => kind == 'cow' || kind == 'heifer';

  /// Why it is not in the herd any more: sold, died or same. Null while it is.
  final String? left;

  /// Of a calf that was born here: female or male, and the IDs of its parents when they are known.
  final String? sex, mother, father;

  /// It still belongs to the herd and to its group, but nobody knows where it is.
  final Day? missingSince;
  bool get isMissing => missingSince != null;

  /// The last day on which it may not be slaughtered, also when that day has passed.
  final Day? noSlaughterUntil;

  /// Whether a dose still keeps it from slaughter.
  bool mayNotBeSlaughtered(Day today) => noSlaughterUntil != null && !today.isAfter(noSlaughterUntil!);

  /// Of all doses that still count, the latest day.
  static Day? _latest(Farm farm, String id) {
    Day? latest;
    final doses = [id, ...farm.twins(id)].expand((one) => farm.changes(one, What.noSlaughterUntil));
    for (final standing in doses) {
      final until = Day(standing.to as String);
      if (farm.wasDiscarded(standing.record)) continue;
      if (latest == null || until.isAfter(latest)) latest = until;
    }
    return latest;
  }
}

/// An animal before it is saved.
class NewAnimal {
  const NewAnimal({
    required this.tag,
    required this.colour,
    required this.kind,
    this.group,
    this.breed,
    this.born,
  });

  final String tag, colour, kind;
  final String? group;
  final Breed? breed;
  final Day? born;
}

extension Cattle on Farm {
  /// The herd, in the order of the tags.
  List<Animal> get cattle => worked('cattle', () {
    return [for (final id in all(Type.animal)) Animal(this, id)]..sort((a, b) => compareTags(a.tag, b.tag));
  });

  /// Also an animal that left the herd, because old sessions still show its tag.
  Animal? animal(String id) => now(id, What.type) == Type.animal ? Animal(this, id) : null;

  /// Cattle that still have to be sorted.
  List<Animal> get withoutGroup => [
    for (final animal in cattle)
      if (animal.group == null) animal,
  ];

  /// Animals that were sold or died, the last one first. Their history stays.
  List<Animal> get gone => worked('gone', () {
    int place(String id) => records.indexOf(changes(id, What.left).last.record);
    return [
      for (final id in ever(Type.animal))
        if (const {'sold', 'died'}.contains(now(id, What.left))) Animal(this, id),
    ]..sort((a, b) => place(b.id).compareTo(place(a.id)));
  });

  /// Cattle that wait for a tag, such as one that lost its own when two phones used the same.
  List<Animal> get withoutTag => [
    for (final animal in cattle)
      if (animal.tag.isEmpty && now(animal.id, What.untagged) != true) animal,
  ];

  /// Animals whose tag has this text in it. The exact tag comes first. After those come the ones that had such
  /// a tag before, so that a number that someone else carries now never opens the wrong animal.
  List<Animal> find(String text) {
    final typed = text.trim(), exact = <Animal>[], part = <Animal>[], wasExact = <Animal>[], was = <Animal>[];
    for (final animal in cattle) {
      if (animal.tag.contains(typed)) {
        (animal.tag == typed ? exact : part).add(animal);
      } else if (foundBy(animal, typed) case final old?) {
        (old == typed ? wasExact : was).add(animal);
      }
    }
    return [...exact, ...part, ...wasExact, ...was];
  }

  /// The older tag that [find] knew this animal by. Null when its tag of now has the text in it.
  String? foundBy(Animal animal, String text) {
    final typed = text.trim();
    if (typed.isEmpty || animal.tag.contains(typed)) return null;
    final old = oldTags(animal.id).where((tag) => tag.contains(typed));
    return old.where((tag) => tag == typed).firstOrNull ?? old.firstOrNull;
  }

  bool tagInUse(String tag) => cattle.any((animal) => animal.tag == tag.trim());

  /// Whether this tag belonged to an animal that was sold or died. Nobody else gets it, so that two histories
  /// never mix.
  bool tagHasLeft(String tag) => gone.any((animal) => animal.tag == tag.trim());

  /// The tags that this animal had before, the last one first.
  List<String> oldTags(String animal) {
    final tags = {for (final one in changes(animal, What.tag).reversed) one.to as String};
    return [...tags]
      ..remove('')
      ..remove(now(animal, What.tag));
  }

  /// The colours to pick from: those every farm starts with, then those this farm added.
  List<String> get tagColours => {
    ...const ['blue', 'yellow', 'green', 'white'],
    for (final farm in all(Type.farm))
      for (final added in changes(farm, What.tagColour)) added.to as String,
  }.toList();

  /// The breeds in this herd, those with the most cattle first.
  List<String> get breeds => worked('breeds', () {
    final count = <String, int>{};
    for (final animal in cattle) {
      for (final part in animal.breed?.parts ?? const <BreedPart>[]) {
        if (part.name != null) count[part.name!] = (count[part.name!] ?? 0) + 1;
      }
    }
    return count.keys.toList()..sort((a, b) => count[b]!.compareTo(count[a]!));
  });
}

/// What an animal can be.
const animalKinds = ['cow', 'heifer', 'bull', 'steer', 'calf'];

/// The other colours that a farm can add.
const moreTagColours = ['orange', 'red', 'pink', 'purple', 'brown', 'black', 'grey'];

extension CattleActions on FarmBook {
  /// Adds animals in one go: all of them, or none when one tag is not free. Gives their IDs.
  Future<List<String>> addCattle(List<NewAnimal> animals) async {
    final record = await save(Act.changeHerd, (farm) => cattleEntry(farm, animals));
    return record.about;
  }

  /// Adds an animal with an unknown tag that turns up during a session. A worker may do this too.
  Future<String> addCattleInSession(String session, NewAnimal animal) async {
    final record = await save(Act.addTagInSession, (farm) {
      sessionToRecordIn(session);
      return cattleEntry(farm, [animal], session: session);
    });
    return record.about.single;
  }

  /// The record of new cattle that come in, as [kind] says. It refuses a tag that is not free.
  Entry cattleEntry(
    Farm farm,
    List<NewAnimal> animals, {
    String kind = 'cattle-added',
    Day? on,
    Data data = const {},
    String? session,
  }) {
    if (animals.isEmpty) throw FarmProblem.empty;
    final tags = <String>{};
    for (final animal in animals) {
      final tag = animal.tag.trim();
      if (tag.isEmpty) throw FarmProblem.empty;
      if (farm.tagInUse(tag) || !tags.add(tag)) throw FarmProblem.tagInUse;
      if (farm.tagHasLeft(tag)) throw FarmProblem.tagHasLeft;
      if (animal.group != null && !farm.has(animal.group!)) throw FarmProblem.gone;
    }
    final ids = [for (final _ in animals) newId()];
    return Entry(
      kind,
      on: on,
      about: ids,
      session: session,
      data: data,
      changes: [
        for (final (index, animal) in animals.indexed) ...[
          Change(ids[index], What.type, Type.animal),
          Change(ids[index], What.tag, animal.tag.trim()),
          Change(ids[index], What.colour, animal.colour),
          Change(ids[index], What.kind, animal.kind),
          if (animal.group != null) Change(ids[index], What.group, animal.group),
          if (animal.breed != null) Change(ids[index], What.breed, animal.breed!.toData()),
          if (animal.born != null) Change(ids[index], What.born, animal.born!.text),
        ],
        if (session != null) Change(session, What.animals, ids),
      ],
    );
  }

  /// Takes back the adding that this animal came with, so also the others that were added in one go. Only
  /// while nothing else was recorded for any of them.
  Future<void> undoAdding(String animal) {
    final session = farm.animal(animal) == null ? null : _adding(farm, animal).session;
    return save(session == null ? Act.changeHerd : Act.addTagInSession, (farm) {
      if (!farm.has(animal)) throw FarmProblem.gone;
      final added = _adding(farm, animal);
      for (final id in added.about) {
        final elsewhere = farm.sessions.any((one) => one.id != session && one.animals.contains(id));
        if (elsewhere || farm.history(id).length > 1) throw FarmProblem.inUse;
      }
      if (session != null) sessionToRecordIn(session);
      return Entry(added.kind, about: added.about, session: session, corrects: added.id);
    });
  }

  Record _adding(Farm farm, String animal) => farm.changes(animal, What.type).first.record;

  /// Puts animals in a group, wherever they were before. Without a [group] they are in none again.
  Future<Record> sortInto(String? group, List<String> animals) => save(Act.changeHerd, (farm) {
    if (animals.isEmpty) throw FarmProblem.empty;
    if (![?group, ...animals].every(farm.has)) throw FarmProblem.gone;
    return Entry(
      'cattle-sorted',
      about: [...animals, ?group],
      changes: [for (final animal in animals) Change(animal, What.group, group)],
    );
  });

  /// A breed can only be added where nobody knew it yet.
  Future<Record> addBreed(String animal, Breed breed) => save(Act.changeHerd, (farm) {
    if (!farm.has(animal)) throw FarmProblem.gone;
    final known = farm.animal(animal)!.breed;
    if (known != null && !known.isNotSure) throw FarmProblem.breedKnown;
    return Entry('breed-added', about: [animal], changes: [Change(animal, What.breed, breed.toData())]);
  });

  /// A new tag, or the first one of an animal without a tag. Its history stays with the animal.
  Future<Record> changeTag(String animal, {required String tag, required String colour, String? reason}) =>
      save(Act.recordWork, (farm) {
        final now = tag.trim();
        if (!farm.has(animal)) throw FarmProblem.gone;
        if (now.isEmpty) throw FarmProblem.empty;
        if (farm.cattle.any((other) => other.id != animal && other.tag == now)) throw FarmProblem.tagInUse;
        if (farm.tagHasLeft(now)) throw FarmProblem.tagHasLeft;
        return Entry(
          'tag-changed',
          about: [animal],
          changes: [Change(animal, What.tag, now), Change(animal, What.colour, colour)],
          reason: reason,
        );
      });

  /// Adds a colour to the ones to pick from. Once it is there, nothing more is saved. A
  /// worker may need one for an unknown tag.
  Future<void> addTagColour(String colour) async {
    if (farm.tagColours.contains(colour)) return;
    await save(
      Act.addTagInSession,
      (farm) => Entry('tag-colour-added', changes: [Change(me.farm, What.tagColour, colour)]),
    );
  }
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
