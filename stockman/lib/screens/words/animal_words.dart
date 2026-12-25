import '../../farm/breed.dart';
import '../../farm/cattle.dart';
import '../../words/words.dart';

/// What an animal is, in a few words: Cow, or Bonsmara × Angus cow. [breed] is its short name.
String animalWords(String kind, [String breed = '']) {
  if (breed.isEmpty) return kindWords(kind);
  return tr('{breed} {kind}', {'breed': breedName(breed), 'kind': kind.isEmpty ? tr('animal') : tr(kind)});
}

/// Cow, Heifer, Bull, Steer or Calf.
String kindWords(String kind) => kind.isEmpty ? tr('Animal') : capital(tr(kind));

/// A breed as it stands in a list: Bonsmara, Bonsmara × Angus, or Mixed.
String breedName(String name) => switch (name) {
  'Mixed' => tr(name),
  _ when name.endsWith(' cross') => tr('{breed} cross', {'breed': name.substring(0, name.length - 6)}),
  _ when name.contains('not known') => name.replaceAll('not known', tr('not known')),
  _ => name,
};

/// The whole breed with its shares: Bonsmara, or ⅝ Bonsmara, ⅜ Angus.
String breedWords(Breed breed) => switch (breed.parts) {
  [] || [BreedPart(name: null)] => tr('Mixed, not sure'),
  [final one] => one.name!,
  final parts => [
    for (final part in parts) '${shareWords(part.share, part.of)} ${part.name ?? tr('not known')}',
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
String tagWords(Animal animal) => animal.tag.isEmpty ? tr('this animal') : animal.tag;
