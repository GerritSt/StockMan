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
import '../../words/words.dart';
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
  final forAll = here && many > 1 && data['cents'] != null
      ? tr(' for {cattle}', {'cattle': cattleWords(many)})
      : '';
  final until = switch (data['noSlaughter']) {
    final int days when days > 0 => tr('No slaughter {day}', {
      'day': lastDayWords(record.on.plus(days), today: today),
    }),
    _ => null,
  };

  final (title, lines) = switch (record.kind) {
    'treated' => (
      tr('{who}treated, {small}', {'who': who, 'small': small(said('${data['problem']}'))}),
      [
        data['name'] == null ? tr('No medicine') : '${mlWords(data['given']! as int)} ${data['name']}',
        ?until,
        if (to(What.check) case final Data check)
          tr('Check again {day}', {'day': dayInside(day(check['on']))}),
        if (farm.movedFrom(record) case final from?)
          tr('First put on {tag} by mistake', {'tag': _tag(farm, from.animal)}),
      ],
    ),
    'check-answered' => (
      '$who${small(said('${data['why']}'))}, ${checkAnswerWords('${data['now']}').toLowerCase()}',
      [
        if (to(What.check) case final Data check)
          tr('Check again {day}', {'day': dayInside(day(check['on']))}),
      ],
    ),
    'missing' => (
      tr('{who}missing', {'who': who}),
      [
        if (to(What.missing) case {'case': final String number}) tr('Case {number}', {'number': number}),
        if (record.changes.any((change) => change.what == What.count)) tr('Not seen at a count'),
      ],
    ),
    'found' => (tr('{who}found', {'who': who}), const <String>[]),
    'reminder-set' => switch (to(What.reminder)) {
      final Data reminder => (
        tr('{who}reminder set', {'who': who}),
        ['${reminder['words']}, ${dayInside(day(reminder['on']))}${_at(reminder['time'])}'],
      ),
      _ => (tr('{who}reminder set', {'who': who}), const <String>[]),
    },
    'attention-done' => switch (data['what']) {
      'reminder' => (tr('{who}reminder done', {'who': who}), ['${data['words'] ?? ''}']),
      'missing' => (tr('{who}still missing', {'who': who}), [tr('No more reminders')]),
      _ => (tr('{who}stays without a tag', {'who': who}), const <String>[]),
    },
    'details-fixed' => _fixed(farm, data, here: here, who: who),
    'died' => (
      tr('{who}died', {'who': who}),
      ['${causeWords('${data['cause']}')}${data['note'] == null ? '' : ', ${data['note']}'}'],
    ),
    'sold' => (
      tr('{who}sold', {'who': who}),
      [
        tr('To {buyer}{price}{forAll}', {'buyer': data['buyer'], 'price': _price(data), 'forAll': forAll}),
        if (data['early'] case final List<Object?> early when animal == null || early.contains(animal))
          animal == null
              ? tr('Before the slaughter date of {cattle}', {'cattle': cattleWords(early.length)})
              : tr('Before the slaughter date'),
      ],
    ),
    'returned' => (tr('{who}put back in the herd', {'who': who}), const <String>[]),
    'bought' => (
      tr('{who}bought', {'who': who}),
      [
        tr('From {seller}{price}{forAll}', {'seller': data['from'], 'price': _price(data), 'forAll': forAll}),
      ],
    ),
    photoAdded => (tr('{who}photo added', {'who': who}), const <String>[]),
    'born' => _birth(farm, record, animal),
    'dipped' => (
      here ? tr('dipped') : tr('{groups} dipped', {'groups': listWords(_groups(farm, data['groups']))}),
      [
        [if (!here) cattleWords(data['cattle']! as int), '${data['name']}'].join(', '),
        ?until,
        if (!here && data['notDipped'] is List)
          tr('{cattle} not dipped', {'cattle': cattleWords((data['notDipped']! as List).length)}),
      ],
    ),
    'weaned' => _weaning(farm, record, animal),
    oldWeights => _oldWeight(farm, record, animal),
    // The animals say it themselves, each on the day of its weighing.
    weightsLoaded => (
      here || weightsIn(record) == 0
          ? ''
          : tr('{oldWeights} loaded', {'oldWeights': oldWeightsWords(weightsIn(record))}),
      [
        daysIn(record) == 1
            ? tr('From {file}, weighed on 1 day', {'file': farm.fileOf(record)})
            : tr('From {file}, weighed on {n} days', {'file': farm.fileOf(record), 'n': daysIn(record)}),
      ],
    ),
    oldWeightWrong => (here ? '' : tr('{who}has a wrong old weight', {'who': who}), [?_reason(record)]),
    'counted' => (
      tr('{groups} counted', {'groups': listWords(_groups(farm, record.about))}),
      [countWords(data['counted']! as int, data['expected']! as int)],
    ),
    _ => ('', const <String>[]),
  };
  return (capital(title.trim()), lines.where((line) => line.isNotEmpty).toList());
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
  if (detail == null) return (here ? tr('details corrected') : tr('{who}corrected', {'who': who}), const []);
  if (data['was'] == null) {
    return (
      tr('{who}{detail} added', {
        'who': who,
        'detail': here ? detailTitle(detail) : detailTitle(detail).toLowerCase(),
      }),
      [detailWords(farm, detail, data['now']) ?? ''],
    );
  }
  return (
    here ? tr('details corrected') : tr('{who}corrected', {'who': who}),
    [fixedWords(farm, detail, data['was'], data['now'])],
  );
}

(String, List<String>) _weaning(Farm farm, Record record, String? animal) {
  final data = record.data, groups = _groups(farm, {data['from'], data['to']}.toList());
  final where = groups.length == 1
      ? tr('In {first}', {'first': groups.first})
      : tr('{first} to {last}', {'first': groups.first, 'last': groups.last});
  if (animal == null) {
    return (tr('{calves} weaned', {'calves': calvesWords(data['cattle']! as int)}), [where]);
  }
  final own = {animal, ...farm.twins(animal)};
  String kg(int? grams) => grams == null ? '' : '${numberWords(grams / 1000)} kg';
  final calves = [for (final one in own) ...weanedFrom(record, one)];
  if (calves.isNotEmpty) {
    return (
      tr(calves.length == 1 ? 'calf {tags} weaned' : 'calves {tags} weaned', {
        'tags': listWords([for (final calf in calves) _tag(farm, calf)]),
      }),
      [for (final calf in calves) kg(weightWhenWeaned(record, calf))],
    );
  }
  final kind = record.changes.where((one) => own.contains(one.of) && one.what == What.kind).firstOrNull?.to;
  final weight = own.map((one) => weightWhenWeaned(record, one)).nonNulls.firstOrNull;
  return (
    tr('weaned'),
    [
      kg(weight),
      if (kind != null) tr('Now a {kind}', {'kind': tr('$kind')}),
      where,
    ],
  );
}

/// Nobody knows who weighed it, so it says where the weight comes from.
(String, List<String>) _oldWeight(Farm farm, Record record, String? animal) {
  if (animal == null) return ('', const []);
  final grams = [
    animal,
    ...farm.twins(animal),
  ].map((one) => weightFromList(record, one)).nonNulls.firstOrNull;
  if (grams == null) return ('', const []);
  return (
    tr('weighed'),
    [
      '${numberWords(grams / 1000)} kg',
      tr('From your list, {file}', {'file': farm.fileOf(record)}),
    ],
  );
}

(String, List<String>) _birth(Farm farm, Record record, String? animal) {
  final calves = (record.data['calves']! as List).cast<Data>(), mother = record.about.first;
  final note = record.data['note'] as String?;
  final own = calves.where((calf) => calf['animal'] == animal).firstOrNull;
  if (animal != null && own != null) {
    return (
      tr('born'),
      [
        tr('Mother {tag}', {'tag': _tag(farm, mother)}),
        if (own['grams'] case final int grams) '${numberWords(grams / 1000)} kg',
      ],
    );
  }
  final told = [
    for (final calf in calves)
      [
        calfWords('${calf['sex']}'),
        if (calf['dead'] == true)
          tr('born dead')
        else if (calf['animal'] case final String id)
          _tag(farm, id),
        if (calf['grams'] case final int grams) '${numberWords(grams / 1000)} kg',
      ].join(', '),
  ];
  return (
    animal != null
        ? tr('gave birth')
        : calves.length == 1
        ? tr('Calf of {tag} born', {'tag': _tag(farm, mother)})
        : tr('{calves} of {tag} born', {'calves': calvesWords(calves.length), 'tag': _tag(farm, mother)}),
    [...told.map(capital), ?note],
  );
}

/// A heifer calf or bull calf. [sex] is female or male.
String calfWords(String sex) => switch (sex) {
  'female' => tr('heifer calf'),
  'male' => tr('bull calf'),
  _ => tr('calf'),
};

/// Why an animal died, as it stands on its button.
String causeWords(String cause) => switch (cause) {
  'unknown' => tr('Unknown'),
  'illness' => tr('Illness'),
  'injury' => tr('Injury'),
  'calving' => tr('Calving'),
  'predator' => tr('Predator'),
  _ => capital(cause),
};

/// How an animal is when it is looked at again.
String checkAnswerWords(String now) => switch (now) {
  'better' => tr('Better'),
  'same' => tr('The same'),
  'worse' => tr('Worse'),
  'none' => tr('No check needed'),
  _ => capital(now),
};

/// All 14 are there, 14 counted and 2 short, or 1 too many.
String countWords(int counted, int expected) => counted == expected
    ? tr('All {counted} are there', {'counted': counted})
    : tr('{counted} counted, {off}', {'counted': counted, 'off': offWords(counted, expected)});

/// How far a count is off, such as "2 short" or "1 too many".
String offWords(int counted, int expected) => counted < expected
    ? tr('{n} short', {'n': expected - counted})
    : tr('{n} too many', {'n': counted - expected});

/// A count that waits for someone, on the page of its group: "14 counted today, 1 short".
String wrongCountWords(Count count, {required Day today}) => tr('{counted} counted {day}, {off}', {
  'counted': count.counted,
  'day': dayInside(dayWords(count.on, today: today)),
  'off': offWords(count.counted, count.expected),
});

/// One thing that waits for someone, such as "Lame, check today" or "Missing since 14 Dec".
String attentionWords(Attention one, {required Day today}) {
  final day = one.on == null ? '' : dayInside(dayWords(one.on!, today: today));
  return switch (one.waits) {
    Waits.check => tr('{problem}, check {day}', {'problem': capital(said(one.words)), 'day': day}),
    Waits.missing => tr('Missing since {day}', {'day': day}),
    Waits.reminder => one.on == today && one.time == null ? one.words : '${one.words}, $day${_at(one.time)}',
    Waits.noTag => tr('No tag yet'),
    Waits.wrongCount => tr('Counted {day}', {'day': day}),
  };
}

/// How an animal left the herd: "Died yesterday, illness" or "Sold 14 Dec, to Karoo Auctions".
String leftWords(Farm farm, Animal animal, {required Day today}) {
  final record = farm.changes(animal.id, What.left).last.record;
  final (title, lines) = eventWords(farm, record, animal: animal.id, today: today)!;
  return [
    '$title ${dayInside(dayWords(record.on, today: today))}',
    if (lines.isNotEmpty) small(lines.first),
  ].join(', ');
}

/// 0017 was sold to Karoo Auctions, but may not be slaughtered until 7 Jan. Of several animals that one dose
/// kept from slaughter, the buyers are all named.
String soldTooEarlyWords(Farm farm, List<SoldTooEarly> sold, {required Day today}) {
  final one = sold.length == 1, buyers = {for (final each in sold) '${each.sale.data['buyer']}'};
  return tr(
    one
        ? '{who} was sold to {buyers}, but may not be slaughtered {day}. That was not known at the sale.'
        : '{who} were sold to {buyers}, but may not be slaughtered {day}. That was not known at the sale.',
    {
      'who': one ? _tag(farm, sold.single.animal) : cattleWords(sold.length),
      'buyers': listWords(buyers),
      'day': lastDayWords(sold.first.until, today: today),
    },
  );
}

/// The same as a title with a small line below it, for the list of everything that waits.
(String, String) attentionRow(Farm farm, Attention one, {required Day today}) {
  final day = one.on == null ? '' : dayInside(dayWords(one.on!, today: today));
  switch (one.waits) {
    case Waits.check:
      return (capital(said(one.words)), tr('Check {day}', {'day': day}));
    case Waits.missing:
      return (tr('Missing'), tr('Since {day}', {'day': day}));
    case Waits.reminder:
      return (one.words, tr('Reminder, {day}{at}', {'day': day, 'at': _at(one.time)}));
    case Waits.noTag:
      final animal = farm.animal(one.of)!, before = farm.oldTags(one.of).firstOrNull;
      return (
        tr('No tag yet'),
        [
          animalWords(animal.kind, animal.breed?.name ?? ''),
          if (before != null) tr('was {before}', {'before': before}),
        ].join(', '),
      );
    case Waits.wrongCount:
      final count = farm.countOf(one.of)!, short = count.counted < count.expected;
      final group = groupTitle(farm.now(one.of, What.name) as String? ?? '');
      return (
        tr(short ? '{group} is {off}' : '{group} has {off}', {
          'group': group,
          'off': offWords(count.counted, count.expected),
        }),
        tr('Counted {day}', {'day': day}),
      );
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
  null || '' => tr('no tag yet'),
  final tag => tag,
};

List<String> _groups(Farm farm, Object? groups) => [
  for (final id in (groups! as List).cast<String>())
    if (farm.now(id, What.type) == Type.group) groupTitle(farm.now(id, What.name) as String? ?? ''),
];

String _at(Object? time) => time == null ? '' : tr(' at {time}', {'time': time});

String? _reason(Record record) => record.reason == null ? null : said(record.reason!);
