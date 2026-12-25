/// The words that farmers write in their lists, in Afrikaans and English.
library;

import '../breed.dart';
import '../record.dart';
import 'reading_plan.dart';

/// Small letters, no signs and no accents, so that "Oormerk-Nr." and "oormerk nr" are the same.
String plainWords(String text) {
  final plain = StringBuffer();
  for (final sign in text.toLowerCase().split('')) {
    plain.write(_accents[sign] ?? (_letter.hasMatch(sign) ? sign : ' '));
  }
  return '$plain'.trim().replaceAll(RegExp(' +'), ' ');
}

final _letter = RegExp('[a-z0-9%]');
const _accents = {
  'ê': 'e', 'ë': 'e', 'é': 'e', 'è': 'e', 'ô': 'o', 'ö': 'o', 'ó': 'o', 'û': 'u', 'ü': 'u', 'ú': 'u', //
  'î': 'i', 'ï': 'i', 'í': 'i', 'á': 'a', 'ä': 'a', 'â': 'a', "'": '', '’': '',
};

/// What a heading means. Null when it is not one of the words below.
ListField? fieldOfHeading(String heading) {
  final words = plainWords(heading);
  if (_headings[words] case final field?) return field;
  // Such as "Gewig 12/11" and "Weight (kg)": the first word says it and the rest is a date or a unit.
  return _weightWords.contains(words.split(' ').first) ? ListField.weight : null;
}

const _weightWords = {
  'gewig',
  'gewigte',
  'weight',
  'weights',
  'massa',
  'mass',
  'speengewig',
  'kg',
  'weeg',
  'geweeg',
  'weighed', //
};

/// Whether this is what a calf weighed at birth. That is no weighing, so it stays in the farmer's words.
bool isBirthWeight(String heading) => plainWords(heading).startsWith(_birthWeight);
final _birthWeight = RegExp(r'(geboorte ?(gewig|massa)|birth ?(weight|mass))');

/// Whether a heading is only a day, such as Datum. Beside a weight it is the day of the weighing.
bool isAnyDay(String heading) =>
    const {'datum', 'date', 'dag', 'day', 'datums', 'dates'}.contains(plainWords(heading));

/// Whether a heading can also mean something else, such as Nr. A clearer heading then wins.
bool isVagueHeading(String heading) => _vague.contains(plainWords(heading));
const _vague = {'nr', 'no', 'number', 'nommer', 'id', 'merk', 'nota', 'dam', 'groep nr'};

final _headings = {
  for (final MapEntry(key: field, value: words) in _headingWords.entries)
    for (final word in words.split(',')) word.trim(): field,
};

const _headingWords = {
  ListField.tag:
      'tag, tags, tag no, tag nr, tag number, tagno, tag id, ear tag, eartag, ear tag no, ear tag nr, '
      'ear tag number, animal, animal id, animal no, animal nr, animal number, cow no, cow nr, cow number, '
      'cow id, visual id, visual tag, oormerk, oormerke, oormerk nr, oormerk no, oormerk nommer, '
      'oormerknommer, oorplaatjie, oorplaatjie nr, oorplaatjie nommer, oorplaatjienommer, plaatjie, '
      'plaatjie nr, plaatjie nommer, plaatjienommer, dier, dier nr, dier no, dier id, diernommer, '
      'dier nommer, koei nr, koei no, koei nommer, koeinommer, bees nr, bees nommer, beesnommer, '
      'nr, no, number, nommer, id, merk',
  ListField.colour:
      'kleur, tag colour, tag color, colour, color, colour of tag, oormerk kleur, oormerkkleur, '
      'plaatjie kleur, plaatjiekleur, kleur plaatjie, kleur oormerk, ear tag colour',
  ListField.breed: 'ras, breed, rasse, breeds, ras tipe',
  ListField.kind:
      'geslag, soort, tipe, type, sex, gender, kind, klas, class, category, kategorie, tipe dier, '
      'soort dier, animal type, cow bull or calf',
  ListField.born:
      'gebore, geboorte, geboortedatum, geboorte datum, gebore op, geb datum, gebdatum, geb, dob, d o b, '
      'date of birth, birth date, birthdate, born, birthday, geboortejaar, geboorte jaar, birth year, '
      'year born, year of birth, jaar gebore',
  ListField.mother:
      'moer, moer nr, moer nommer, moer no, moernommer, ma, moeder, mother, mother tag, mother no, '
      'mother nr, mother id, dam, dam id, dam no, dam nr, dam tag, ma nr, ma se nommer',
  ListField.weight:
      'laaste gewig, last weight, speen gewig, weaning weight, live weight, lewende gewig, lewende massa',
  ListField.weighedOn:
      'weighed on, weigh date, weighing date, weight date, date weighed, day weighed, date of weighing, '
      'geweeg op, weegdatum, weeg datum, weegdag, datum geweeg, dag geweeg, gewig datum, gewigdatum, '
      'datum van weeg',
  ListField.gone:
      'status, sold, dead, sold or dead, verkoop, verkoop dood, verkoop of dood, dood, uit, uit kudde, left',
  ListField.group: 'groep, groepe, group, herd group, trop, troep, mob, groep nr, group no, group name',
  ListField.official:
      'amptelike nommer, amptelike nr, official number, official no, official id, lits, lits nr, lits no, '
      'lits nommer, lits number, rmis, rmis nr, rmis no, eid, rfid, elektroniese nommer, electronic id, '
      'stoetnommer, stoet nr, studbook number, stud book number, registrasie nommer, registrasienommer, '
      'registration number, reg nr, reg no',
  ListField.oldTag:
      'ou nommer, ou nr, ou no, ou oormerk, ou oormerk nr, ou plaatjie, vorige nommer, vorige oormerk, '
      'old tag, old number, old no, old tag number, old tag no, previous tag, previous number',
  ListField.note:
      'nota, notas, opmerking, opmerkings, kommentaar, note, notes, remark, remarks, comment, comments',
};

/// Cow, heifer, bull, steer or calf. Null when it is another word. A word for only the sex, such as
/// Female, is not enough to know the kind.
String? kindOf(String text) => _kinds[plainWords(text)];
final _kinds = _turned(const {
  'cow': 'koei, koeie, cow, cows, melkkoei, soogkoei',
  'heifer': 'vers, verse, versie, versies, heifer, heifers, dragtige vers',
  'bull': 'bul, bulle, bull, bulls, stoetbul',
  'steer': 'os, osse, tollie, tollies, steer, steers, ox, oxen',
  'calf':
      'kalf, kalwers, kalfie, kalfies, calf, calves, verskalf, verskalwers, bulkalf, bulkalwers, '
      'vers kalf, bul kalf, heifer calf, bull calf, speenkalf, speenkalwers, weaner, weaners',
});

/// One of the colours that a tag can have. Null when it is another word.
String? colourOf(String text) => _colours[plainWords(text)];
final _colours = _turned(const {
  'blue': 'blou, blue',
  'yellow': 'geel, yellow',
  'green': 'groen, green',
  'white': 'wit, white',
  'orange': 'oranje, orange',
  'red': 'rooi, red',
  'pink': 'pienk, pink',
  'purple': 'pers, purple',
  'brown': 'bruin, brown',
  'black': 'swart, black',
  'grey': 'grys, grey, gray',
});

/// Whether this says that the animal is not on the farm any more.
bool isGone(String text) => plainWords(text).split(' ').any(_gone.contains);
const _gone = {
  'verkoop', 'verkoopte', 'verkog', 'sold', 'dood', 'dead', 'died', 'vrek', 'gevrek', 'geslag', 'slag', //
  'slaughtered', 'weg', 'gesteel', 'stolen', 'uitskot', 'culled',
};

/// Whether this stands in a row with a total below the list.
bool isTotal(String text) => _totals.contains(plainWords(text).split(' ').first);
const _totals = {
  'totaal',
  'total',
  'totale',
  'subtotaal',
  'subtotal',
  'aantal',
  'som',
  'sum',
  'gemiddeld',
  'average',
};

/// A breed of one name, with the name that the app uses for it. "Kruis" is a mix that nobody can say. Null
/// when the shares are not clear, such as in "Bonsmara x Angus".
Breed? breedOf(String text) {
  if (_ownBreed(text) case final own?) return own;
  final words = plainWords(text);
  if (const {
    'kruis',
    'kruising',
    'gemeng',
    'baster',
    'cross',
    'crossbred',
    'x',
    'mixed',
    'mix',
  }.contains(words)) {
    return Breed.notSure;
  }
  if (_breeds[words] case final name?) return Breed.pure(name);
  final several =
      RegExp(r'[/+&%0-9]').hasMatch(text) || words.split(' ').any(const {'x', 'kruis', 'cross'}.contains);
  if (words.isEmpty || several) return null;
  final name = text.trim();
  return Breed.pure(name[0].toUpperCase() + name.substring(1));
}

/// A breed as StockMan writes it in its own file, in either language, such as ⅝ Bonsmara, ⅜ Angus. Null for any other words.
Breed? _ownBreed(String text) {
  if (const {'Mixed, not sure', 'Kruis, nie seker nie'}.contains(text.trim())) return Breed.notSure;
  final parts = <BreedPart>[];
  for (final written in text.split(', ')) {
    final match = RegExp(r'^([½¼¾⅛⅜⅝⅞]|\d+/\d+) (.+)$').firstMatch(written.trim());
    if (match == null) return null;
    final [share, of] = [
      for (final number in (_shares[match[1]!] ?? match[1]!).split('/')) int.parse(number),
    ];
    if (share == 0 || of == 0) return null;
    parts.add(
      BreedPart(const {'not known', 'nie bekend nie'}.contains(match[2]) ? null : match[2], share, of),
    );
  }
  try {
    return Breed(parts);
  } on ArgumentError {
    // Someone changed the shares, and they are no whole any more.
    return null;
  }
}

const _shares = {'½': '1/2', '¼': '1/4', '¾': '3/4', '⅛': '1/8', '⅜': '3/8', '⅝': '5/8', '⅞': '7/8'};

/// Headings of StockMan's own file that say nothing for a list of cattle, because they belong to the work.
bool isOwnHeading(String heading) => _ownHeadings.contains(plainWords(heading));
const _ownHeadings = {
  'camp',
  'status since',
  'since last',
  'by',
  'since last kg',
  'no slaughter until',
  'no slaughter up to and including',
  'kamp',
  'status sedert',
  'sedert laas',
  'sedert laas kg',
  'deur',
  'mag nie geslag word nie tot en met',
};

/// Whether the app knows this breed by name.
bool isKnownBreed(String text) => _breeds.containsKey(plainWords(text));
final _breeds = _turned(const {
  'Afrikaner': 'afrikaner, afrikaner bees, africander, afr',
  'Angus': 'angus, black angus, red angus, swart angus, rooi angus',
  'Beefmaster': 'beefmaster, beef master',
  'Bonsmara': 'bonsmara, bonsmaras, bons, bonsmarra',
  'Boran': 'boran',
  'Brahman': 'brahman, brahmaan, grey brahman, red brahman, bra',
  'Brangus': 'brangus',
  'Charolais': 'charolais, charolaise, char',
  'Drakensberger': 'drakensberger, drakies',
  'Hereford': 'hereford',
  'Limousin': 'limousin, limousine',
  'Nguni': 'nguni, ngunis',
  'Santa Gertrudis': 'santa gertrudis, santa',
  'Simbra': 'simbra',
  'Simmentaler': 'simmentaler, simmental, simmentaal, simm',
  'Sussex': 'sussex',
  'Tuli': 'tuli',
  'Wagyu': 'wagyu',
});

/// The day in the text, or null when it is not a whole day. The day stands before the month, unless
/// [monthFirst]. A day that does not exist, such as 31/02/2024, gives null too.
Day? dayOf(String text, {bool monthFirst = false}) {
  final written = text.trim();
  if (_yearFirst.firstMatch(written) case final match?) return _day(match[1]!, match[2]!, match[3]!);
  if (_numbers.firstMatch(written) case final match?) {
    final (day, month) = monthFirst ? (match[2]!, match[1]!) : (match[1]!, match[2]!);
    return _day(match[3]!, month, day);
  }
  if (_named.firstMatch(plainWords(written)) case final match?) {
    final month = _months.indexWhere((names) => names.contains(match[2]!.substring(0, 3)));
    if (month >= 0) return _day(match[3]!, '${month + 1}', match[1]!);
  }
  return null;
}

/// Whether these dates put the month first, as some programs do. Only a day above 12 can show it.
bool putsMonthFirst(Iterable<String> dates) {
  var monthFirst = false;
  for (final date in dates) {
    final match = _numbers.firstMatch(date.trim());
    if (match == null) continue;
    if (int.parse(match[1]!) > 12) return false;
    if (int.parse(match[2]!) > 12) monthFirst = true;
  }
  return monthFirst;
}

/// What a heading such as "Gewig 12/11/2025" says about the day of the weighing.
///
/// Without a whole day it says what is missing, and [near] is where the farmer starts to look: the last such
/// day that has passed, or the month. The app never fills it in by itself.
({Day? day, Day? near, DayMisses? misses}) dayInHeading(
  String heading, {
  required Day today,
  bool monthFirst = false,
}) {
  final year = int.parse(today.text.substring(0, 4));
  ({Day? day, Day? near, DayMisses? misses}) whole(Day day) => day.isAfter(today)
      ? (day: null, near: today, misses: DayMisses.passed)
      : (day: day, near: day, misses: null);
  // The last such day or month that has passed.
  Day? last(int month, int date) {
    for (final from in [year, year - 1, year - 2, year - 3, year - 4]) {
      final day = _day('$from', '$month', '$date');
      if (day != null && !day.isAfter(today)) return day;
    }
    return null;
  }

  ({Day? day, Day? near, DayMisses? misses}) onlyMonth(int? month, String? of) {
    if (month == null || month < 1 || month > 12) return (day: null, near: null, misses: DayMisses.all);
    final day = of == null ? last(month, 1) : _day(of, '$month', '1');
    return (day: null, near: day == null || day.isAfter(today) ? null : day, misses: DayMisses.date);
  }

  final numbers = RegExp(r'\d+').allMatches(heading).map((match) => match[0]!).toList();
  final words = plainWords(heading);
  if (dayOf(writtenDay(heading) ?? '', monthFirst: monthFirst) case final day?) return whole(day);
  if (_namedInside.allMatches(words).where((one) => _monthOf(one[2]!) != null).firstOrNull
      case final match?) {
    final month = _monthOf(match[2]!)!;
    if (match[3] == null) {
      final near = last(month, int.parse(match[1]!));
      if (near != null) return (day: null, near: near, misses: DayMisses.year);
    } else if (_day(match[3]!, '$month', match[1]!) case final day?) {
      return whole(day);
    }
  }
  if (_monthInside.allMatches(words).where((one) => _monthOf(one[1]!) != null).firstOrNull
      case final match?) {
    return onlyMonth(_monthOf(match[1]!), match[2]);
  }
  if (_twoInside.firstMatch(heading) case final match?) {
    final [first, second] = [int.parse(match[1]!), int.parse(match[2]!)];
    if (match[2]!.length == 4) return onlyMonth(first, match[2]);
    final (date, month) = monthFirst ? (second, first) : (first, second);
    final near = month > 12 || month < 1 ? null : last(month, date);
    if (near != null) return (day: null, near: near, misses: DayMisses.year);
    return onlyMonth(first, match[2]!.length == 2 ? match[2] : null);
  }
  final only = numbers.where(isYear).firstOrNull;
  if (only != null) {
    final day = _day(only, '1', '1')!;
    return (day: null, near: day.isAfter(today) ? null : day, misses: DayMisses.month);
  }
  return (day: null, near: null, misses: DayMisses.all);
}

/// The day in a heading, as the farmer wrote it. Null when it says no whole day.
String? writtenDay(String heading) => _wholeInside.firstMatch(heading)?[0]?.replaceAll(' ', '/');

/// What a heading leaves out of the day.
enum DayMisses {
  /// 12/11 says no year, Mrt 2026 no date and 2026 no month.
  year,
  date,
  month,
  all,

  /// The day is still to come, so it can't be right.
  passed,
}

final _wholeInside = RegExp(
  r'(?<!\d)(\d{4}[-/.]\d{1,2}[-/.]\d{1,2}|\d{1,2}([-/. ])\d{1,2}\2(\d{4}|\d{2}))(?!\d)',
);
final _twoInside = RegExp(r'(?<!\d)(\d{1,2})[-/.](\d{4}|\d{1,2})(?!\d)');
final _namedInside = RegExp(r'(?<!\d)(\d{1,2}) ?([a-z]{3,})(?: (\d{4}|\d{2})(?!\d))?');
final _monthInside = RegExp(r'(?<![a-z])([a-z]{3,})(?: (\d{4}|\d{2})(?!\d))?');

int? _monthOf(String word) {
  final at = _monthNames.indexWhere(
    (names) => names.split(' ').any((name) => name.startsWith(word) || name == word),
  );
  return at < 0 ? null : at + 1;
}

const _monthNames = [
  'januarie january', 'februarie february', 'maart march mrt', 'april', 'mei may', 'junie june', //
  'julie july', 'augustus august', 'september sept', 'oktober october', 'november', 'desember december',
];

/// Whole grams of a weight such as 348, 348,5 or 348.5 kg. Null for anything else, such as "siek", a dash or
/// zero. 1.234 is no weight either, because nobody can say whether it means 1234.
int? gramsOf(String text) {
  final match = _kilos.firstMatch(text.trim());
  if (match == null || match[2]?.length == 3) return null;
  // Excel can show more parts than a scale has. They are smaller than a gram.
  final part = double.parse('0.${match[2] ?? 0}');
  final grams = int.parse(match[1]!) * 1000 + (part * 1000).round();
  return grams == 0 ? null : grams;
}

final _kilos = RegExp(r'^(\d{1,4})(?:[.,](\d+))? ?(?:kg)?$', caseSensitive: false);

/// Whether this can be a birth date, also when it is only a year.
bool isDate(String text) => dayOf(text) != null || dayOf(text, monthFirst: true) != null || isYear(text);
bool isYear(String text) => RegExp(r'^(19[89]|20[0-4])\d$').hasMatch(text.trim());

final _yearFirst = RegExp(r'^(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})(?:[T ].*)?$');
final _numbers = RegExp(r'^(\d{1,2})[-/. ](\d{1,2})[-/. ](\d{4}|\d{2})(?: .*)?$');
final _named = RegExp(r'^(\d{1,2}) ([a-z]{3,}) (\d{4}|\d{2})$');
const _months = [
  {'jan'}, {'feb'}, {'mar', 'mrt', 'maa'}, {'apr'}, {'may', 'mei'}, {'jun'}, {'jul'}, {'aug'}, {'sep'}, //
  {'oct', 'okt'}, {'nov'}, {'dec', 'des'},
];

Day? _day(String year, String month, String day) {
  final full = year.length == 2 ? '20$year' : year;
  final text = '$full-${month.padLeft(2, '0')}-${day.padLeft(2, '0')}';
  final date = DateTime.tryParse('${text}T00:00:00Z');
  // Dart turns 31 February into 2 March.
  return date != null && Day.of(date).text == text ? Day(text) : null;
}

Map<String, String> _turned(Map<String, String> words) => {
  for (final MapEntry(key: meaning, value: all) in words.entries)
    for (final word in all.split(',')) word.trim(): meaning,
};
