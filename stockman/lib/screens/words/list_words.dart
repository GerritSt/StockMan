import '../../farm/farm.dart';
import '../../farm/list/farm_list.dart';
import '../../farm/list/farmer_words.dart';
import '../../farm/list/list_animal.dart';
import '../../farm/list/list_check.dart';
import '../../farm/list/list_groups.dart';
import '../../farm/list/list_weight.dart';
import '../../farm/list/reading_plan.dart';
import '../../farm/list/weight_check.dart';
import '../../farm/record.dart';
import '../../words/words.dart';
import 'animal_words.dart';
import 'count_words.dart';
import 'day_words.dart';
import 'group_words.dart';
import 'job_words.dart';

/// The words around loading a farmer's own list.

/// What a column holds.
String useWords(ColumnUse use) =>
    use.ownName ??
    switch (use.field) {
      ListField.tag => tr('Tag number'),
      ListField.colour => tr('Tag colour'),
      ListField.breed => tr('Breed'),
      ListField.kind => tr('Cow, bull or calf'),
      ListField.born => tr('Born'),
      ListField.mother => tr('Mother'),
      ListField.weight => tr('Weight'),
      ListField.weighedOn => tr('Weighed on'),
      ListField.gone => tr('Sold or dead'),
      ListField.group => tr('Group'),
      ListField.official => tr('Official number'),
      ListField.oldTag => tr('Old tag number'),
      ListField.note => tr('Note'),
      null => tr('Leave it out'),
    };

/// A cell the way the app reads it. A date gets the name of its month, so that a wrong day and month is
/// seen at once.
String cellWords(String cell, ColumnUse use, {bool monthFirst = false}) {
  final isDate =
      use.field == ListField.born ||
      use.field == ListField.weighedOn ||
      RegExp(r'^\d{4}-\d\d-\d\d$').hasMatch(cell);
  final day = isDate ? dayOf(cell, monthFirst: monthFirst) : null;
  return day == null ? cell : bornWords(day);
}

/// The day with the year, such as 5 Mar 2024.
String bornWords(Day day) {
  final [year, month, date] = [for (final part in day.text.split('-')) int.parse(part)];
  return '$date ${shortMonth(month)} $year';
}

/// Such as "Nguni cow, green tag, born 2021".
String rowWords(ListAnimal row) {
  final born = row.born == null ? row.details[Kept.born] : bornWords(row.born!);
  return [
    animalWords(row.kind, row.breed?.name ?? ''),
    if (row.colour.isNotEmpty) tr('{colour} tag', {'colour': tr(row.colour)}),
    if (born != null) tr('born {born}', {'born': born}),
  ].join(', ');
}

String questionTitle(ListQuestion question) => switch (question.about) {
  Asks.struck =>
    question.rows.length == 1
        ? tr('1 row is crossed out')
        : tr('{n} rows are crossed out', {'n': question.rows.length}),
  Asks.twice =>
    question.rows.length == 2
        ? tr('{tag} is in the file twice', {'tag': question.rows.first.tag})
        : tr('{tag} is in the file {n} times', {'tag': question.rows.first.tag, 'n': question.rows.length}),
  Asks.noTag => tr('No tag in row {row}', {'row': question.rows.single.row}),
  Asks.day => tr('When was {heading} weighed?', {'heading': question.weights.first.heading}),
  Asks.oddWeight => tr('Did {whose} weigh {weight}{kg}?', {
    'whose': _whose(question),
    'weight': question.weights.single.text.trim(),
    'kg': _kg(question),
  }),
  Asks.sameDay => tr('{whose} has {n} weights on {day}', {
    'whose': _whose(question),
    'n': question.weights.length == 2 ? tr('two') : '${question.weights.length}',
    'day': bornWords(question.day!),
  }),
  Asks.notInHerd => switch (_tagsIn(question)) {
    [final tag] => tr('{tag} is not in your herd', {'tag': tag}),
    final tags => tr('{n} tags are not in your herd', {'n': tags.length}),
  },
};

/// The tag of the animal, or its place in the list when it has none.
String _whose(ListQuestion question) => switch (question.weights.first) {
  final weight when weight.tag.isEmpty => tr('row {row}', {'row': weight.row}),
  final weight => weight.tag,
};

/// Some farmers write kg in the cell itself.
String _kg(ListQuestion question) => question.weights.single.text.toLowerCase().contains('kg') ? '' : ' kg';

List<String> _tagsIn(ListQuestion question) => {for (final one in question.weights) one.tag}.toList();

/// Rows 4 and 12 of Weeg 2024, or Koeie row 4 and Weeg 2024 row 12.
String _rowsOf(List<ListWeight> weights) => {for (final one in weights) one.sheet}.length == 1
    ? tr('Rows {rows} of {sheet}', {
        'rows': listWords([for (final one in weights) '${one.row}']),
        'sheet': weights.first.sheet,
      })
    : listWords([
        for (final one in weights) tr('{sheet} row {row}', {'sheet': one.sheet, 'row': one.row}),
      ]);

/// Such as "24 weights, such as 431, 322, 359. Your list gives only the month."
String dayQuestionLine(ListQuestion question, {required Day today, bool monthFirst = false}) {
  final weights = question.weights, some = {for (final one in weights) one.text}.take(3).join(', ');
  final says = switch (dayInHeading(weights.first.heading, today: today, monthFirst: monthFirst).misses) {
    DayMisses.year => tr('gives no year'),
    DayMisses.date => tr('gives only the month'),
    DayMisses.month => tr('gives only the year'),
    DayMisses.passed => tr('gives a day that is still to come'),
    _ => tr('gives no day'),
  };
  return tr('{weights}, such as {some}. Your list {says}.', {
    'weights': weightsWords(weights.length),
    'some': some,
    'says': says,
  });
}

/// The small line below it, which says which rows are meant.
String questionLine(ListQuestion question, {required Day today, bool monthFirst = false}) {
  final rows = question.rows;
  final sheets = {for (final row in rows) row.sheet}.length;
  return switch (question.about) {
    Asks.struck => [
      for (final row in rows) row.tag.isEmpty ? tr('row {row}', {'row': row.row}) : row.tag,
    ].join(', '),
    // The same row number can be on two sheets.
    Asks.twice => listWords([
      for (final row in rows)
        sheets == 1
            ? tr('row {row}', {'row': row.row})
            : tr('{sheet} row {row}', {'sheet': row.sheet, 'row': row.row}),
    ]),
    Asks.noTag => '${animalWords(rows.single.kind, rows.single.breed?.name ?? '')}, ${rows.single.sheet}',
    Asks.day => dayQuestionLine(question, today: today, monthFirst: monthFirst),
    Asks.oddWeight =>
      question.around.length < 2
          ? tr('That is very heavy, on {day}', {'day': bornWords(question.day!)})
          : tr('Far from its other weights'),
    Asks.sameDay => tr('{rowsOf}. Which is right?', {'rowsOf': _rowsOf(question.weights)}),
    Asks.notInHerd =>
      '${weightsWords(question.weights.length)} ${question.weights.length == 1 ? tr('waits') : tr('wait')}'
          '${_tagsIn(question).length == 1 ? '' : ': ${_tagsIn(question).join(', ')}'}',
  };
}

/// The answers to pick from: what is kept, what the farmer reads, and what it means. The one that keeps
/// nothing yet opens a calendar.
List<({String? says, String title, String line})> answersTo(
  ListQuestion question, {
  required Day today,
  bool monthFirst = false,
}) => switch (question.about) {
  Asks.struck when question.rows.length == 1 => [
    (says: Says.leaveOut, title: tr('It is gone'), line: tr('Leave it out')),
    (says: Says.load, title: tr('It is still here'), line: tr('Load it')),
  ],
  Asks.struck => [
    (says: Says.leaveOut, title: tr('They are gone'), line: tr('Leave them out')),
    (says: Says.load, title: tr('They are still here'), line: tr('Load them')),
  ],
  Asks.twice => [
    (
      says: Says.bothAreRight,
      title: question.rows.length == 2
          ? tr('Two different animals')
          : tr('{n} different animals', {'n': question.rows.length}),
      line: tr(
        question.rows.length == 2
            ? '{tag} goes to row {row}. The other one gets a new tag later.'
            : '{tag} goes to row {row}. The others get a new tag later.',
        {'tag': question.rows.first.tag, 'row': question.rows.first.row},
      ),
    ),
    for (final row in question.rows)
      (says: row.id, title: tr('One animal, row {row} is right', {'row': row.row}), line: rowWords(row)),
  ],
  Asks.noTag => [
    (says: Says.load, title: tr('Load it without a tag'), line: rowWords(question.rows.single)),
    (says: Says.leaveOut, title: tr('Leave it out'), line: tr('It stays in your file')),
  ],
  Asks.day => [
    if (dayInHeading(question.weights.first.heading, today: today, monthFirst: monthFirst) case (
      :final near?,
      misses: DayMisses.year,
      day: _,
    ))
      (says: near.text, title: bornWords(near), line: tr('The last one that has passed')),
    (says: null, title: tr('Pick the day'), line: tr('They load as weights of that day')),
    (
      says: Says.note,
      title: tr('Keep as a note'),
      line: tr('In your own words on each animal, not as a weighing'),
    ),
    (says: Says.leaveOut, title: tr('Leave these out'), line: tr('They stay in your file')),
  ],
  Asks.oddWeight => [
    (says: Says.leaveOut, title: tr('Leave it out'), line: tr('It stays in your file')),
    (says: Says.load, title: tr('Load it as it is'), line: tr('StockMan changes no number itself')),
  ],
  Asks.sameDay => [
    for (final one in question.weights)
      (
        says: one.id,
        title: gramsWords(one.grams!),
        line: tr('Row {row} of {sheet}', {'row': one.row, 'sheet': one.sheet}),
      ),
    (says: Says.leaveOut, title: tr('Neither'), line: tr('They stay in your file')),
  ],
  Asks.notInHerd => [
    if (_tagsIn(question) case [final tag]) ...[
      (says: Says.leaveOut, title: tr('Leave its weights out'), line: tr('They stay in your file')),
      (
        says: Says.load,
        title: tr('Add {tag} as an animal', {'tag': tag}),
        line: tr('With its weights, and only its tag'),
      ),
    ] else ...[
      (says: Says.leaveOut, title: tr('Leave their weights out'), line: tr('They stay in your file')),
      (says: Says.load, title: tr('Add them as cattle'), line: tr('With their weights, and only their tags')),
    ],
  ],
};

/// Whole grams as kg, such as 348.5 kg.
String gramsWords(int grams) => '${numberWords(grams / 1000)} kg';

/// The answer that was given, in a word or two.
String answerGiven(ListQuestion question, String answer) => switch ((question.about, answer)) {
  (Asks.struck, Says.load) => tr('Still here'),
  (Asks.twice, Says.bothAreRight) => question.rows.length == 2 ? tr('Two animals') : tr('All different'),
  (Asks.twice, _) => tr('Kept row {where}', {
    'where': question.rows.where((row) => row.id == answer).firstOrNull?.row,
  }),
  (_, Says.note) => tr('A note'),
  (Asks.day, != Says.leaveOut) => bornWords(Day(answer)),
  (Asks.sameDay, != Says.leaveOut) => switch (question.weights.where((one) => one.id == answer).firstOrNull) {
    final one? => gramsWords(one.grams!),
    _ => tr('Answered'),
  },
  (Asks.notInHerd, Says.load) => tr('Added'),
  (_, Says.load) => tr('Loaded'),
  _ => tr('Left out'),
};

/// The weights that stay out, by why, for the page before loading. The first ones are named.
List<(String, String)> weightsOutWords(WeightCheck weights) => [
  for (final (why, title) in [
    (StaysOut.notAWeight, tr('Not a weight')),
    (StaysOut.noDay, tr('No day in the row')),
    (StaysOut.toCome, tr('On a day still to come')),
    (StaysOut.beforeBirth, tr('Before it was born')),
    (StaysOut.byFarmer, tr('Left out by you')),
    (StaysOut.known, tr('Already in StockMan')),
    (StaysOut.otherThatDay, tr('StockMan has another weight of that day')),
    (StaysOut.sameTwice, tr('The same weight twice, loaded once')),
    (StaysOut.cattleOut, tr('Of cattle that stay out')),
    (StaysOut.crossedOut, tr('Crossed out')),
  ])
    if (weights.out[why] case final out?)
      (
        title,
        out.length > 2 || out.any((one) => one.tag.isEmpty)
            ? '${out.length}'
            : [for (final one in out) '${one.tag}, ${one.text}'].join('\n'),
      ),
];

/// Why a file can't be read, and what helps.
(String title, String line) listProblemWords(Object problem) => switch (problem) {
  ListProblem.pdf => (
    tr('This is a PDF'),
    tr('StockMan reads Excel and CSV. Ask whoever made it for the Excel file, or type the tags.'),
  ),
  ListProblem.oldExcel => (
    tr('This is an older Excel file'),
    tr('Open it in Excel, choose Save as, and pick Excel Workbook (.xlsx). Then choose that one.'),
  ),
  ListProblem.locked => (
    tr('This file has a password'),
    tr('Save it in Excel without the password, and choose it again.'),
  ),
  ListProblem.empty => (tr('This file is empty'), tr('There are no rows in it.')),
  ListProblem.tooBig => (tr('This file is too large'), tr('Save only the sheets with cattle in a new file.')),
  ListProblem.damaged => (
    tr('This file can\'t be read'),
    tr('A part of it is damaged. Save it again in Excel, and choose it again.'),
  ),
  _ => (tr('StockMan can\'t read this file'), tr('It reads Excel files (.xlsx) and CSV files.')),
};

/// Cows, Heifers and so on, for a number of them.
String kindsWords(String kind, int n) => switch ((kind, n)) {
  ('', _) => tr('Other animals'),
  (_, 1) => kindWords(kind),
  ('calf', _) => tr('Calves'),
  _ => '${kindWords(kind)}s',
};

/// Group 2, or Weaners, for a name as it stands in the list.
String groupWordsOf(String written) => groupTitle(groupNameOf(written));

/// Whether a birth date is only a year, such as 2016.
bool isOnlyYear(String? born) => born != null && isYear(born);

/// The tag of the mother, or what stood in the list when she is not in the herd.
String? motherWords(Farm farm, String animal) => switch (farm.now(animal, What.mother)) {
  final String mother when farm.has(mother) => farm.now(mother, What.tag) as String?,
  _ => null,
};
