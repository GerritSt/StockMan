import '../../farm/checks.dart';
import '../../farm/record.dart';
import '../../words/words.dart';
import 'day_words.dart';

/// One short line for each check.
String checkWords(Check check) {
  final facts = check.facts;
  String day() => dayWords(Day(facts['on'] as String), today: Day(facts['today'] as String));
  return switch (check.about) {
    Looks.unusualWeight when facts.isEmpty => tr('That is very heavy. Read the scale again.'),
    Looks.unusualWeight => tr('Far from {number} kg. Read the scale again.', {
      'number': _number(facts['last']),
    }),
    Looks.doseForAnimal when facts.isEmpty => tr('No weight yet to work out the dose. Read the label.'),
    Looks.doseForAnimal => tr('{number} ml for {number2} kg, weighed {day}', {
      'number': _number(facts['dose']),
      'number2': _number(facts['grams']),
      'day': _inside(day()),
    }),
    Looks.unusualDose =>
      facts['more'] == true
          ? tr('Much more than the label. Type it again.')
          : tr('Much less than the label. Type it again.'),
    Looks.tooYoung when facts['months'] == null => tr('The label says from {months}. The age is not known.', {
      'months': _months(facts['youngest']),
    }),
    Looks.tooYoung => tr('The label says from {months}. This one is {age}.', {
      'months': _months(facts['youngest']),
      'age': facts['months'],
    }),
    Looks.givenBefore => tr('Already had {medicine} {day}', {
      'medicine': facts['product'],
      'day': _inside(day(), before: true),
    }),
    Looks.bottleExpired => tr('This bottle expired in {month}', {
      'month': monthWords(facts['expires'] as String),
    }),
    Looks.similarTag => switch (facts['tags'] as List) {
      [final one] => tr('{one} is also in the herd', {'one': one}),
      final tags => tr('{tags} are also in the herd', {'tags': tags.join(', ')}),
    },
  };
}

/// Grams as kg, or thousandths of a ml as ml: 348500 becomes 348.5 and 6000 becomes 6.
String _number(Object? thousandths) {
  final number = thousandths as int;
  return number % 1000 == 0 ? '${number ~/ 1000}' : '${number / 1000}';
}

String _months(Object? months) => months == 1 ? tr('1 month') : tr('{months} months', {'months': months});

/// A day in the middle of a sentence: today, yesterday, or on 14 Dec.
String _inside(String day, {bool before = false}) => switch (dayInside(day)) {
  final inside when inside != day || !before => inside,
  _ => tr('on {day}', {'day': day}),
};
