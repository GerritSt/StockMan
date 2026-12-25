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
  final first = words.split(' ').first;
  if (const {'gewig', 'weight', 'massa', 'mass', 'speengewig', 'geboortegewig'}.contains(first)) {
    return ListField.weight;
  }
  return null;
}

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
      'kg, laaste gewig, last weight, speen gewig, weaning weight, birth weight, geboorte gewig',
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

/// A breed as StockMan writes it in its own file, such as ⅝ Bonsmara, ⅜ Angus. Null for any other words.
Breed? _ownBreed(String text) {
  if (text.trim() == 'Mixed, not sure') return Breed.notSure;
  final parts = <BreedPart>[];
  for (final written in text.split(', ')) {
    final match = RegExp(r'^([½¼¾⅛⅜⅝⅞]|\d+/\d+) (.+)$').firstMatch(written.trim());
    if (match == null) return null;
    final [share, of] = [
      for (final number in (_shares[match[1]!] ?? match[1]!).split('/')) int.parse(number),
    ];
    if (share == 0 || of == 0) return null;
    parts.add(BreedPart(match[2] == 'not known' ? null : match[2], share, of));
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
  'weighed on',
  'no slaughter until',
  'no slaughter up to and including',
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
