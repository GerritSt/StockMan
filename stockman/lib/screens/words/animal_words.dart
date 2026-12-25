import '../../farm/breed.dart';
import '../../farm/cattle.dart';

/// What an animal is, in a few words: Cow, or Bonsmara × Angus cow. [breed] is its short name.
String animalWords(String kind, [String breed = '']) {
  if (breed.isEmpty) return kindWords(kind);
  return '$breed ${kind.isEmpty ? 'animal' : kind}';
}

/// Cow, Heifer, Bull, Steer or Calf.
String kindWords(String kind) => kind.isEmpty ? 'Animal' : '${kind[0].toUpperCase()}${kind.substring(1)}';

/// The whole breed with its shares: Bonsmara, or ⅝ Bonsmara, ⅜ Angus.
String breedWords(Breed breed) => switch (breed.parts) {
  [] || [BreedPart(name: null)] => 'Mixed, not sure',
  [final one] => one.name!,
  final parts => [
    for (final part in parts) '${shareWords(part.share, part.of)} ${part.name ?? 'not known'}',
  ].join(', '),
};

/// The share of one breed. A calf can have a sixteenth, which has no sign of its own.
String shareWords(int share, int of) =>
    const {
      '1/2': '½',
      '1/4': '¼',
      '3/4': '¾',
      '1/8': '⅛',
      '3/8': '⅜',
      '5/8': '⅝',
      '7/8': '⅞',
    }['$share/$of'] ??
    '$share/$of';

/// The tag in a sentence. An animal can be in the herd before it has one.
String tagWords(Animal animal) => animal.tag.isEmpty ? 'this animal' : animal.tag;
