import '../../farm/attention.dart';
import '../../farm/cattle.dart';
import '../../farm/details.dart';
import '../../farm/farm.dart';
import '../../farm/in_and_out.dart';
import '../../farm/list/loads.dart';
import '../../farm/list/old_weights.dart';
import '../../farm/photos.dart';
import '../../farm/record.dart';
import '../../farm/undo.dart';
import '../../farm/weaning.dart';
import 'animal_words.dart';
import 'count_words.dart';
import 'day_words.dart';
import 'detail_words.dart';
import 'group_words.dart';
import 'job_words.dart';
import 'vet_words.dart';

/// What a record of one of the other jobs says, as a title and small lines. Null for any other record.
///
/// In the history of an [animal] it doesn't name that animal. On the Work page and in the news it does,
/// and there is only one small line.
(String, List<String>)? eventWords(Farm farm, Record record, {String? animal, required Day today}) {
  if (_ofTheVet.contains(record.kind)) return visitWords(farm, record, animal: animal, today: today);
  if (!_kinds.contains(record.kind)) return null;
  final data = record.data, here = animal != null;
  final who = here ? '' : '${_who(farm, record)} ';
  Object? to(String what) => record.changes
      .where((change) => change.what == what && (animal == null || change.of == animal))
      .firstOrNull
      ?.to;
  String day(Object? on) => dayWords(Day(on! as String), today: today);
  // The price is that of all of them together, so the history of one animal says so.
  final many = record.about.where((id) => farm.now(id, What.type) == Type.animal).length;
  final forAll = here && many > 1 && data['cents'] != null ? ' for ${cattleWords(many)}' : '';
  final until = switch (data['noSlaughter']) {
    final int days when days > 0 => 'No slaughter ${lastDayWords(record.on.plus(days), today: today)}',
    _ => null,
  };

  final (title, lines) = switch (record.kind) {
    'treated' => (
      '${who}treated, ${_small('${data['problem']}')}',
      [
        data['name'] == null ? 'No medicine' : '${mlWords(data['given']! as int)} ${data['name']}',
        ?until,
        if (to(What.check) case final Data check) 'Check again ${_inside(day(check['on']))}',
        if (farm.movedFrom(record) case final from?) 'First put on ${_tag(farm, from.animal)} by mistake',
      ],
    ),
    'check-answered' => (
      '$who${_small('${data['why']}')}, ${checkAnswerWords('${data['now']}').toLowerCase()}',
      [if (to(What.check) case final Data check) 'Check again ${_inside(day(check['on']))}'],
    ),
    'missing' => (
      '${who}missing',
      [
        if (to(What.missing) case {'case': final String number}) 'Case $number',
        if (record.changes.any((change) => change.what == What.count)) 'Not seen at a count',
      ],
    ),
    'found' => ('${who}found', const <String>[]),
    'reminder-set' => switch (to(What.reminder)) {
      final Data reminder => (
        '${who}reminder set',
        ['${reminder['words']}, ${_inside(day(reminder['on']))}${_at(reminder['time'])}'],
      ),
      _ => ('${who}reminder set', const <String>[]),
    },
    'attention-done' => switch (data['what']) {
      'reminder' => ('${who}reminder done', ['${data['words'] ?? ''}']),
      'missing' => ('${who}still missing', const ['No more reminders']),
      _ => ('${who}stays without a tag', const <String>[]),
    },
    'details-fixed' => _fixed(farm, data, here: here, who: who),
    'died' => (
      '${who}died',
      ['${causeWords('${data['cause']}')}${data['note'] == null ? '' : ', ${data['note']}'}'],
    ),
    'sold' => (
      '${who}sold',
      [
        'To ${data['buyer']}${_price(data)}$forAll',
        if (data['early'] case final List<Object?> early when animal == null || early.contains(animal))
          'Before the slaughter date${animal == null ? ' of ${cattleWords(early.length)}' : ''}',
      ],
    ),
    'returned' => ('${who}put back in the herd', const <String>[]),
    photoAdded => ('${who}photo added', const <String>[]),
    'bought' => ('${who}bought', ['From ${data['from']}${_price(data)}$forAll']),
    'born' => _birth(farm, record, animal),
    'dipped' => (
      here ? 'dipped' : '${_list(_groups(farm, data['groups']))} dipped',
      [
        [if (!here) cattleWords(data['cattle']! as int), '${data['name']}'].join(', '),
        ?until,
        if (!here && data['notDipped'] is List)
          '${cattleWords((data['notDipped']! as List).length)} not dipped',
      ],
    ),
    'weaned' => _weaning(farm, record, animal),
    oldWeights => _oldWeight(farm, record, animal),
    // The animals say it themselves, each on the day of its weighing.
    weightsLoaded => (
      here || weightsIn(record) == 0 ? '' : '${oldWeightsWords(weightsIn(record))} loaded',
      ['From ${farm.fileOf(record)}, weighed on ${daysIn(record) == 1 ? '1 day' : '${daysIn(record)} days'}'],
    ),
    oldWeightWrong => (here ? '' : '${who}has a wrong old weight', [?record.reason]),
    'counted' => (
      '${_list(_groups(farm, record.about))} counted',
      [countWords(data['counted']! as int, data['expected']! as int)],
    ),
    _ => ('', const <String>[]),
  };
  return (_capital(title.trim()), lines.where((line) => line.isNotEmpty).toList());
}

const _ofTheVet = {'vet-visited', 'vet-report-added'};

const _kinds = {
  'treated', 'check-answered', 'missing', 'found', 'reminder-set', 'attention-done', 'died', 'sold', //
  'returned',
  'bought',
  'born',
  'dipped',
  'counted',
  'details-fixed',
  'weaned',
  photoAdded,
  oldWeights,
  weightsLoaded,
  oldWeightWrong,
};

(String, List<String>) _fixed(Farm farm, Data data, {required bool here, required String who}) {
  final detail = Detail.values.asNameMap()[data['detail']];
  // A newer app can put more details right than this one knows.
  if (detail == null) return (here ? 'details corrected' : '${who}corrected', const []);
  if (data['was'] == null) {
    return (
      '$who${here ? detailTitle(detail) : detailTitle(detail).toLowerCase()} added',
      [detailWords(farm, detail, data['now']) ?? ''],
    );
  }
  return (
    here ? 'details corrected' : '${who}corrected',
    [fixedWords(farm, detail, data['was'], data['now'])],
  );
}

(String, List<String>) _weaning(Farm farm, Record record, String? animal) {
  final data = record.data, groups = _groups(farm, {data['from'], data['to']}.toList());
  final where = groups.length == 1 ? 'In ${groups.first}' : '${groups.first} to ${groups.last}';
  if (animal == null) return ('${calvesWords(data['cattle']! as int)} weaned', [where]);
  final own = {animal, ...farm.twins(animal)};
  String kg(int? grams) => grams == null ? '' : '${numberWords(grams / 1000)} kg';
  final calves = [for (final one in own) ...weanedFrom(record, one)];
  if (calves.isNotEmpty) {
    return (
      '${calves.length == 1 ? 'calf' : 'calves'} ${_list([for (final calf in calves) _tag(farm, calf)])} weaned',
      [for (final calf in calves) kg(weightWhenWeaned(record, calf))],
    );
  }
  final kind = record.changes.where((one) => own.contains(one.of) && one.what == What.kind).firstOrNull?.to;
  final weight = own.map((one) => weightWhenWeaned(record, one)).nonNulls.firstOrNull;
  return ('weaned', [kg(weight), if (kind != null) 'Now a $kind', where]);
}

/// Nobody knows who weighed it, so it says where the weight comes from.
(String, List<String>) _oldWeight(Farm farm, Record record, String? animal) {
  if (animal == null) return ('', const []);
  final grams = [
    animal,
    ...farm.twins(animal),
  ].map((one) => weightFromList(record, one)).nonNulls.firstOrNull;
  if (grams == null) return ('', const []);
  return ('weighed', ['${numberWords(grams / 1000)} kg', 'From your list, ${farm.fileOf(record)}']);
}

(String, List<String>) _birth(Farm farm, Record record, String? animal) {
  final calves = (record.data['calves']! as List).cast<Data>(), mother = record.about.first;
  final note = record.data['note'] as String?;
  final own = calves.where((calf) => calf['animal'] == animal).firstOrNull;
  if (animal != null && own != null) {
    return (
      'born',
      [
        'Mother ${_tag(farm, mother)}',
        if (own['grams'] case final int grams) '${numberWords(grams / 1000)} kg',
      ],
    );
  }
  final told = [
    for (final calf in calves)
      [
        calfWords('${calf['sex']}'),
        if (calf['dead'] == true) 'born dead' else if (calf['animal'] case final String id) _tag(farm, id),
        if (calf['grams'] case final int grams) '${numberWords(grams / 1000)} kg',
      ].join(', '),
  ];
  return (
    animal != null
        ? 'gave birth'
        : '${calves.length == 1 ? 'Calf' : '${calves.length} calves'} of ${_tag(farm, mother)} born',
    [...told.map(_capital), ?note],
  );
}

/// A heifer calf or bull calf. [sex] is female or male.
String calfWords(String sex) => switch (sex) {
  'female' => 'heifer calf',
  'male' => 'bull calf',
  _ => 'calf',
};

/// Why an animal died, as it stands on its button.
String causeWords(String cause) => switch (cause) {
  'unknown' => 'Unknown',
  'illness' => 'Illness',
  'injury' => 'Injury',
  'calving' => 'Calving',
  'predator' => 'Predator',
  _ => _capital(cause),
};

/// How an animal is when it is looked at again.
String checkAnswerWords(String now) => switch (now) {
  'better' => 'Better',
  'same' => 'The same',
  'worse' => 'Worse',
  'none' => 'No check needed',
  _ => _capital(now),
};

/// All 14 are there, 14 counted and 2 short, or 1 too many.
String countWords(int counted, int expected) =>
    counted == expected ? 'All $counted are there' : '$counted counted, ${offWords(counted, expected)}';

/// How far a count is off, such as "2 short" or "1 too many".
String offWords(int counted, int expected) =>
    counted < expected ? '${expected - counted} short' : '${counted - expected} too many';

/// A count that waits for someone, on the page of its group: "14 counted today, 1 short".
String wrongCountWords(Count count, {required Day today}) =>
    '${count.counted} counted ${_inside(dayWords(count.on, today: today))}, '
    '${offWords(count.counted, count.expected)}';

/// One thing that waits for someone, such as "Lame, check today" or "Missing since 14 Dec".
String attentionWords(Attention one, {required Day today}) {
  final day = one.on == null ? '' : _inside(dayWords(one.on!, today: today));
  return switch (one.waits) {
    Waits.check => '${_capital(one.words)}, check $day',
    Waits.missing => 'Missing since $day',
    Waits.reminder => one.on == today && one.time == null ? one.words : '${one.words}, $day${_at(one.time)}',
    Waits.noTag => 'No tag yet',
    Waits.wrongCount => 'Counted $day',
  };
}

/// How an animal left the herd: "Died yesterday, illness" or "Sold 14 Dec, to Karoo Auctions".
String leftWords(Farm farm, Animal animal, {required Day today}) {
  final record = farm.changes(animal.id, What.left).last.record;
  final (title, lines) = eventWords(farm, record, animal: animal.id, today: today)!;
  return [
    '$title ${_inside(dayWords(record.on, today: today))}',
    if (lines.isNotEmpty) _small(lines.first),
  ].join(', ');
}

/// 0017 was sold to Karoo Auctions, but may not be slaughtered until 7 Jan. Of several animals that one dose
/// kept from slaughter, the buyers are all named.
String soldTooEarlyWords(Farm farm, List<SoldTooEarly> sold, {required Day today}) {
  final one = sold.length == 1, buyers = {for (final each in sold) '${each.sale.data['buyer']}'};
  return '${one ? _tag(farm, sold.single.animal) : cattleWords(sold.length)} ${one ? 'was' : 'were'} sold to '
      '${_list(buyers.toList())}, but may not be slaughtered '
      '${lastDayWords(sold.first.until, today: today)}. That was not known at the sale.';
}

/// The same as a title with a small line below it, for the list of everything that waits.
(String, String) attentionRow(Farm farm, Attention one, {required Day today}) {
  final day = one.on == null ? '' : _inside(dayWords(one.on!, today: today));
  switch (one.waits) {
    case Waits.check:
      return (_capital(one.words), 'Check $day');
    case Waits.missing:
      return ('Missing', 'Since $day');
    case Waits.reminder:
      return (one.words, 'Reminder, $day${_at(one.time)}');
    case Waits.noTag:
      final animal = farm.animal(one.of)!, before = farm.oldTags(one.of).firstOrNull;
      return (
        'No tag yet',
        [animalWords(animal.kind, animal.breed?.name ?? ''), if (before != null) 'was $before'].join(', '),
      );
    case Waits.wrongCount:
      final count = farm.countOf(one.of)!, short = count.counted < count.expected;
      final group = groupTitle(farm.now(one.of, What.name) as String? ?? '');
      return ('$group ${short ? 'is' : 'has'} ${offWords(count.counted, count.expected)}', 'Counted $day');
  }
}

/// Whole rand, or with cents when there are any: R 14 500 or R 14 500.50.
String priceWords(int cents) {
  final rand = '${cents ~/ 100}'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ' ');
  return cents % 100 == 0 ? 'R $rand' : 'R $rand.${'${cents % 100}'.padLeft(2, '0')}';
}

String _price(Data data) => data['cents'] == null ? '' : ', ${priceWords(data['cents']! as int)}';

/// 0017, or 3 cattle.
String _who(Farm farm, Record record) {
  final cattle = record.about.where((id) => farm.now(id, What.type) == Type.animal).toList();
  return cattle.length == 1 ? _tag(farm, cattle.single) : cattleWords(cattle.length);
}

String _tag(Farm farm, String animal) => switch (farm.animal(animal)?.tag) {
  null || '' => 'no tag yet',
  final tag => tag,
};

List<String> _groups(Farm farm, Object? groups) => [
  for (final id in (groups! as List).cast<String>())
    if (farm.now(id, What.type) == Type.group) groupTitle(farm.now(id, What.name) as String? ?? ''),
];

String _list(List<String> names) =>
    names.length < 2 ? names.join() : '${names.sublist(0, names.length - 1).join(', ')} and ${names.last}';

String _at(Object? time) => time == null ? '' : ' at $time';

/// A day in the middle of a sentence.
String _inside(String day) =>
    const {'Today', 'Yesterday', 'Tomorrow'}.contains(day) ? day.toLowerCase() : day;

String _small(String words) => words.isEmpty ? words : words[0].toLowerCase() + words.substring(1);
String _capital(String words) => words.isEmpty ? words : words[0].toUpperCase() + words.substring(1);
