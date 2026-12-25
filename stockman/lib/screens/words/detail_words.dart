import '../../farm/breed.dart';
import '../../farm/cattle.dart';
import '../../farm/details.dart';
import '../../farm/farm.dart';
import '../../farm/record.dart';
import '../../words/words.dart';
import 'animal_words.dart';
import 'day_words.dart';
import 'list_words.dart';

String detailTitle(Detail detail) => switch (detail) {
  Detail.kind => tr('Kind'),
  Detail.breed => tr('Breed'),
  Detail.born => tr('Born'),
  Detail.mother => tr('Mother'),
  Detail.father => tr('Father'),
  Detail.colour => tr('Tag colour'),
};

/// What is known, such as Heifer calf, ⅝ Bonsmara, ⅜ Angus, or Sep 2021. Null when nobody knows it.
String? detailWords(Farm farm, Detail detail, Object? value) => switch ((detail, value)) {
  (_, null || '') => null,
  (Detail.breed, final breed) => breedWords(Breed.fromData(breed)!),
  (Detail.born, final String born) => _born(born),
  (Detail.mother || Detail.father, final String parent) => _tag(farm, parent),
  (_, final String word) => capital(tr(word)),
  _ => '$value',
};

/// A day, a month, a year, or what a list said.
String _born(String born) {
  if (RegExp(r'^\d{4}-\d\d-\d\d$').hasMatch(born)) return bornWords(Day(born));
  return RegExp(r'^\d{4}-\d\d$').hasMatch(born) ? monthWords(born) : born;
}

String _tag(Farm farm, String animal) => switch (farm.animal(animal)?.tag) {
  null || '' => tr('No tag yet'),
  final tag => tag,
};

/// Breed was Angus, now Bonsmara.
String fixedWords(Farm farm, Detail detail, Object? was, Object? now) {
  final before = detailWords(farm, detail, was), after = detailWords(farm, detail, now);
  return tr('{detail} was {before}, now {after}', {
    'detail': detailTitle(detail),
    'before': before ?? tr('not known'),
    'after': after ?? tr('not known'),
  });
}

/// What the button saves, in a whole sentence: 0017 is a cow.
String sayDetail(Farm farm, String who, Detail detail, Object? to) {
  final words = detailWords(farm, detail, to);
  if (words == null) return tr('{detail} of {who} is not known', {'detail': detailTitle(detail), 'who': who});
  return switch (detail) {
    Detail.kind => tr('{who} is a {kind}', {'who': who, 'kind': words.toLowerCase()}),
    Detail.breed when Breed.fromData(to)!.isNotSure => tr('The breed of {who} is mixed, not sure', {
      'who': who,
    }),
    Detail.breed => tr('{who} is {breed}', {'who': who, 'breed': words}),
    Detail.born =>
      (to! as String).length == 10
          ? tr('{who} was born on {day}', {'who': who, 'day': words})
          : tr('{who} was born in {month}', {'who': who, 'month': words}),
    Detail.mother => tr('{parent} is the mother of {who}', {'parent': words, 'who': who}),
    Detail.father => tr('{parent} is the father of {who}', {'parent': words, 'who': who}),
    Detail.colour => tr('{who} has a {colour} tag', {'who': who, 'colour': words.toLowerCase()}),
  };
}

/// What makes this odd next to what else is known. Empty when nothing does. It warns and stops nothing.
List<String> oddDetails(Farm farm, String animal, Detail detail, Object? to) {
  String? born(Object? of) => switch (of == null ? null : farm.detail(of as String, Detail.born)) {
    final String day when RegExp(r'^\d{4}').hasMatch(day) => day,
    _ => null,
  };
  bool before(String one, String other) {
    // A year is compared with a year, because the rest is not known.
    final both = one.length < other.length ? one.length : other.length;
    return one.substring(0, both).compareTo(other.substring(0, both)) < 0;
  }

  final calves = farm.calvesOf(animal);
  final calfTags = [for (final calf in calves) _tag(farm, calf)].join(', ');
  switch (detail) {
    case Detail.kind when calves.isNotEmpty:
      final wasMother = calves.any((calf) => farm.now(calf, What.mother) == animal);
      final fits = wasMother ? const {'cow', 'heifer'} : const {'bull'};
      return [
        if (!fits.contains(to))
          wasMother
              ? tr('It is the mother of {calves}', {'calves': calfTags})
              : tr('It is the father of {calves}', {'calves': calfTags}),
      ];
    case Detail.mother || Detail.father when to != null:
      final own = born(animal), parent = born(to);
      return [
        if (own != null && parent != null && before(own, parent))
          tr('{tag} was born later', {'tag': _tag(farm, to as String)}),
      ];
    case Detail.born when to != null:
      final day = to as String;
      return [
        for (final parent in [farm.now(animal, What.mother), farm.now(animal, What.father)].nonNulls)
          if (born(parent) case final older? when before(day, older))
            tr('{tag} was born later', {'tag': _tag(farm, parent as String)}),
        for (final calf in calves)
          if (born(calf) case final young? when before(young, day))
            tr('Its calf {tag} was born earlier', {'tag': _tag(farm, calf)}),
      ];
    default:
      return const [];
  }
}
