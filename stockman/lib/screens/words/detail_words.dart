import '../../farm/breed.dart';
import '../../farm/cattle.dart';
import '../../farm/details.dart';
import '../../farm/farm.dart';
import '../../farm/record.dart';
import 'animal_words.dart';
import 'day_words.dart';
import 'list_words.dart';

String detailTitle(Detail detail) => switch (detail) {
  Detail.kind => 'Kind',
  Detail.breed => 'Breed',
  Detail.born => 'Born',
  Detail.mother => 'Mother',
  Detail.father => 'Father',
  Detail.colour => 'Tag colour',
};

/// What is known, such as Heifer calf, ⅝ Bonsmara, ⅜ Angus, or Sep 2021. Null when nobody knows it.
String? detailWords(Farm farm, Detail detail, Object? value) => switch ((detail, value)) {
  (_, null || '') => null,
  (Detail.breed, final breed) => breedWords(Breed.fromData(breed)!),
  (Detail.born, final String born) => _born(born),
  (Detail.mother || Detail.father, final String parent) => _tag(farm, parent),
  (_, final String word) => '${word[0].toUpperCase()}${word.substring(1)}',
  _ => '$value',
};

/// A day, a month, a year, or what a list said.
String _born(String born) {
  if (RegExp(r'^\d{4}-\d\d-\d\d$').hasMatch(born)) return bornWords(Day(born));
  return RegExp(r'^\d{4}-\d\d$').hasMatch(born) ? monthWords(born) : born;
}

String _tag(Farm farm, String animal) => switch (farm.animal(animal)?.tag) {
  null || '' => 'No tag yet',
  final tag => tag,
};

/// Breed was Angus, now Bonsmara.
String fixedWords(Farm farm, Detail detail, Object? was, Object? now) {
  final before = detailWords(farm, detail, was), after = detailWords(farm, detail, now);
  return '${detailTitle(detail)} was ${before ?? 'not known'}, now ${after ?? 'not known'}';
}

/// What the button saves, in a whole sentence: 0017 is a cow.
String sayDetail(Farm farm, String who, Detail detail, Object? to) {
  final words = detailWords(farm, detail, to);
  if (words == null) return '${detailTitle(detail)} of $who is not known';
  return switch (detail) {
    Detail.kind => '$who is a ${words.toLowerCase()}',
    Detail.breed when Breed.fromData(to)!.isNotSure => 'The breed of $who is mixed, not sure',
    Detail.breed => '$who is $words',
    Detail.born => '$who was born ${(to! as String).length == 10 ? 'on' : 'in'} $words',
    Detail.mother => '$words is the mother of $who',
    Detail.father => '$words is the father of $who',
    Detail.colour => '$who has a ${words.toLowerCase()} tag',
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
      return [if (!fits.contains(to)) 'It is the ${wasMother ? 'mother' : 'father'} of $calfTags'];
    case Detail.mother || Detail.father when to != null:
      final own = born(animal), parent = born(to);
      return [
        if (own != null && parent != null && before(own, parent))
          '${_tag(farm, to as String)} was born later',
      ];
    case Detail.born when to != null:
      final day = to as String;
      return [
        for (final parent in [farm.now(animal, What.mother), farm.now(animal, What.father)].nonNulls)
          if (born(parent) case final older? when before(day, older))
            '${_tag(farm, parent as String)} was born later',
        for (final calf in calves)
          if (born(calf) case final young? when before(young, day))
            'Its calf ${_tag(farm, calf)} was born earlier',
      ];
    default:
      return const [];
  }
}
