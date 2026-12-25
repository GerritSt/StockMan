import '../../farm/checks.dart';
import '../../farm/record.dart';
import 'day_words.dart';

/// One short line for each check.
String checkWords(Check check) {
  final facts = check.facts;
  String day() => dayWords(Day(facts['on'] as String), today: Day(facts['today'] as String));
  return switch (check.about) {
    Looks.unusualWeight when facts.isEmpty => 'That is very heavy. Read the scale again.',
    Looks.unusualWeight => 'Far from ${_number(facts['last'])} kg. Read the scale again.',
    Looks.doseForAnimal when facts.isEmpty => 'No weight yet to work out the dose. Read the label.',
    Looks.doseForAnimal =>
      '${_number(facts['dose'])} ml for ${_number(facts['grams'])} kg, weighed ${_inside(day())}',
    Looks.unusualDose =>
      '${facts['more'] == true ? 'Much more' : 'Much less'} than the label. Type it again.',
    Looks.tooYoung when facts['months'] == null =>
      'The label says from ${_months(facts['youngest'])}. The age is not known.',
    Looks.tooYoung => 'The label says from ${_months(facts['youngest'])}. This one is ${facts['months']}.',
    Looks.givenBefore => 'Already had ${facts['product']} ${_inside(day(), 'on ')}',
    Looks.bottleExpired => 'This bottle expired in ${monthWords(facts['expires'] as String)}',
    Looks.similarTag => switch (facts['tags'] as List) {
      [final one] => '$one is also in the herd',
      final tags => '${tags.join(', ')} are also in the herd',
    },
  };
}

/// Grams as kg, or thousandths of a ml as ml: 348500 becomes 348.5 and 6000 becomes 6.
String _number(Object? thousandths) {
  final number = thousandths as int;
  return number % 1000 == 0 ? '${number ~/ 1000}' : '${number / 1000}';
}

String _months(Object? months) => months == 1 ? '1 month' : '$months months';

/// A day in the middle of a sentence: today, yesterday, or on 14 Dec.
String _inside(String day, [String before = '']) =>
    day == 'Today' || day == 'Yesterday' ? day.toLowerCase() : '$before$day';
