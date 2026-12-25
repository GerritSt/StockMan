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
import 'animal_words.dart';
import 'count_words.dart';
import 'group_words.dart';
import 'job_words.dart';

/// The words around loading a farmer's own list.

/// What a column holds.
String useWords(ColumnUse use) =>
    use.ownName ??
    switch (use.field) {
      ListField.tag => 'Tag number',
      ListField.colour => 'Tag colour',
      ListField.breed => 'Breed',
      ListField.kind => 'Cow, bull or calf',
      ListField.born => 'Born',
      ListField.mother => 'Mother',
      ListField.weight => 'Weight',
      ListField.weighedOn => 'Weighed on',
      ListField.gone => 'Sold or dead',
      ListField.group => 'Group',
      ListField.official => 'Official number',
      ListField.oldTag => 'Old tag number',
      ListField.note => 'Note',
      null => 'Leave it out',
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
  return '$date ${_months[month - 1]} $year';
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// Such as "Nguni cow, green tag, born 2021".
String rowWords(ListAnimal row) {
  final born = row.born == null ? row.details[Kept.born] : bornWords(row.born!);
  return [
    animalWords(row.kind, row.breed?.name ?? ''),
    if (row.colour.isNotEmpty) '${row.colour} tag',
    if (born != null) 'born $born',
  ].join(', ');
}

String questionTitle(ListQuestion question) => switch (question.about) {
  Asks.struck =>
    question.rows.length == 1 ? '1 row is crossed out' : '${question.rows.length} rows are crossed out',
  Asks.twice =>
    '${question.rows.first.tag} is in the file ${question.rows.length == 2 ? 'twice' : '${question.rows.length} times'}',
  Asks.noTag => 'No tag in row ${question.rows.single.row}',
  Asks.day => 'When was ${question.weights.first.heading} weighed?',
  Asks.oddWeight => 'Did ${_whose(question)} weigh ${question.weights.single.text.trim()}${_kg(question)}?',
  Asks.sameDay =>
    '${_whose(question)} has ${question.weights.length == 2 ? 'two' : '${question.weights.length}'} weights '
        'on ${bornWords(question.day!)}',
  Asks.notInHerd => switch (_tagsIn(question)) {
    [final tag] => '$tag is not in your herd',
    final tags => '${tags.length} tags are not in your herd',
  },
};

/// The tag of the animal, or its place in the list when it has none.
String _whose(ListQuestion question) => switch (question.weights.first) {
  final weight when weight.tag.isEmpty => 'row ${weight.row}',
  final weight => weight.tag,
};

/// Some farmers write kg in the cell itself.
String _kg(ListQuestion question) => question.weights.single.text.toLowerCase().contains('kg') ? '' : ' kg';

List<String> _tagsIn(ListQuestion question) => {for (final one in question.weights) one.tag}.toList();

/// Rows 4 and 12 of Weeg 2024, or Koeie row 4 and Weeg 2024 row 12.
String _rowsOf(List<ListWeight> weights) => {for (final one in weights) one.sheet}.length == 1
    ? 'Rows ${[for (final one in weights) one.row].join(' and ')} of ${weights.first.sheet}'
    : [for (final one in weights) '${one.sheet} row ${one.row}'].join(' and ');

/// Such as "24 weights, such as 431, 322, 359. Your list gives only the month."
String dayQuestionLine(ListQuestion question, {required Day today, bool monthFirst = false}) {
  final weights = question.weights, some = {for (final one in weights) one.text}.take(3).join(', ');
  final says = switch (dayInHeading(weights.first.heading, today: today, monthFirst: monthFirst).misses) {
    DayMisses.year => 'gives no year',
    DayMisses.date => 'gives only the month',
    DayMisses.month => 'gives only the year',
    DayMisses.passed => 'gives a day that is still to come',
    _ => 'gives no day',
  };
  return '${weightsWords(weights.length)}, such as $some. Your list $says.';
}

/// The small line below it, which says which rows are meant.
String questionLine(ListQuestion question, {required Day today, bool monthFirst = false}) {
  final rows = question.rows;
  final sheets = {for (final row in rows) row.sheet}.length;
  return switch (question.about) {
    Asks.struck => [for (final row in rows) row.tag.isEmpty ? 'row ${row.row}' : row.tag].join(', '),
    // The same row number can be on two sheets.
    Asks.twice => [
      for (final row in rows) sheets == 1 ? 'row ${row.row}' : '${row.sheet} row ${row.row}',
    ].join(' and '),
    Asks.noTag => '${animalWords(rows.single.kind, rows.single.breed?.name ?? '')}, ${rows.single.sheet}',
    Asks.day => dayQuestionLine(question, today: today, monthFirst: monthFirst),
    Asks.oddWeight =>
      question.around.length < 2
          ? 'That is very heavy, on ${bornWords(question.day!)}'
          : 'Far from its other weights',
    Asks.sameDay => '${_rowsOf(question.weights)}. Which is right?',
    Asks.notInHerd =>
      '${weightsWords(question.weights.length)} ${question.weights.length == 1 ? 'waits' : 'wait'}'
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
  Asks.struck when question.rows.length == 1 => const [
    (says: Says.leaveOut, title: 'It is gone', line: 'Leave it out'),
    (says: Says.load, title: 'It is still here', line: 'Load it'),
  ],
  Asks.struck => const [
    (says: Says.leaveOut, title: 'They are gone', line: 'Leave them out'),
    (says: Says.load, title: 'They are still here', line: 'Load them'),
  ],
  Asks.twice => [
    (
      says: Says.bothAreRight,
      title: question.rows.length == 2
          ? 'Two different animals'
          : '${question.rows.length} different animals',
      line:
          '${question.rows.first.tag} goes to row ${question.rows.first.row}. '
          '${question.rows.length == 2 ? 'The other one gets' : 'The others get'} a new tag later.',
    ),
    for (final row in question.rows)
      (says: row.id, title: 'One animal, row ${row.row} is right', line: rowWords(row)),
  ],
  Asks.noTag => [
    (says: Says.load, title: 'Load it without a tag', line: rowWords(question.rows.single)),
    (says: Says.leaveOut, title: 'Leave it out', line: 'It stays in your file'),
  ],
  Asks.day => [
    if (dayInHeading(question.weights.first.heading, today: today, monthFirst: monthFirst) case (
      :final near?,
      misses: DayMisses.year,
      day: _,
    ))
      (says: near.text, title: bornWords(near), line: 'The last one that has passed'),
    (says: null, title: 'Pick the day', line: 'They load as weights of that day'),
    (says: Says.note, title: 'Keep as a note', line: 'In your own words on each animal, not as a weighing'),
    const (says: Says.leaveOut, title: 'Leave these out', line: 'They stay in your file'),
  ],
  Asks.oddWeight => const [
    (says: Says.leaveOut, title: 'Leave it out', line: 'It stays in your file'),
    (says: Says.load, title: 'Load it as it is', line: 'StockMan changes no number itself'),
  ],
  Asks.sameDay => [
    for (final one in question.weights)
      (says: one.id, title: gramsWords(one.grams!), line: 'Row ${one.row} of ${one.sheet}'),
    const (says: Says.leaveOut, title: 'Neither', line: 'They stay in your file'),
  ],
  Asks.notInHerd => [
    if (_tagsIn(question) case [final tag]) ...[
      (says: Says.leaveOut, title: 'Leave its weights out', line: 'They stay in your file'),
      (says: Says.load, title: 'Add $tag as an animal', line: 'With its weights, and only its tag'),
    ] else ...const [
      (says: Says.leaveOut, title: 'Leave their weights out', line: 'They stay in your file'),
      (says: Says.load, title: 'Add them as cattle', line: 'With their weights, and only their tags'),
    ],
  ],
};

/// Whole grams as kg, such as 348.5 kg.
String gramsWords(int grams) => '${numberWords(grams / 1000)} kg';

/// The answer that was given, in a word or two.
String answerGiven(ListQuestion question, String answer) => switch ((question.about, answer)) {
  (Asks.struck, Says.load) => 'Still here',
  (Asks.twice, Says.bothAreRight) => question.rows.length == 2 ? 'Two animals' : 'All different',
  (Asks.twice, _) => 'Kept row ${question.rows.where((row) => row.id == answer).firstOrNull?.row}',
  (_, Says.note) => 'A note',
  (Asks.day, != Says.leaveOut) => bornWords(Day(answer)),
  (Asks.sameDay, != Says.leaveOut) => switch (question.weights.where((one) => one.id == answer).firstOrNull) {
    final one? => gramsWords(one.grams!),
    _ => 'Answered',
  },
  (Asks.notInHerd, Says.load) => 'Added',
  (_, Says.load) => 'Loaded',
  _ => 'Left out',
};

/// The weights that stay out, by why, for the page before loading. The first ones are named.
List<(String, String)> weightsOutWords(WeightCheck weights) => [
  for (final (why, title) in const [
    (StaysOut.notAWeight, 'Not a weight'),
    (StaysOut.noDay, 'No day in the row'),
    (StaysOut.toCome, 'On a day still to come'),
    (StaysOut.beforeBirth, 'Before it was born'),
    (StaysOut.byFarmer, 'Left out by you'),
    (StaysOut.known, 'Already in StockMan'),
    (StaysOut.otherThatDay, 'StockMan has another weight of that day'),
    (StaysOut.sameTwice, 'The same weight twice, loaded once'),
    (StaysOut.cattleOut, 'Of cattle that stay out'),
    (StaysOut.crossedOut, 'Crossed out'),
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
    'This is a PDF',
    'StockMan reads Excel and CSV. Ask whoever made it for the Excel file, or type the tags.',
  ),
  ListProblem.oldExcel => (
    'This is an older Excel file',
    'Open it in Excel, choose Save as, and pick Excel Workbook (.xlsx). Then choose that one.',
  ),
  ListProblem.locked => (
    'This file has a password',
    'Save it in Excel without the password, and choose it again.',
  ),
  ListProblem.empty => ('This file is empty', 'There are no rows in it.'),
  ListProblem.tooBig => ('This file is too large', 'Save only the sheets with cattle in a new file.'),
  ListProblem.damaged => (
    'This file can\'t be read',
    'A part of it is damaged. Save it again in Excel, and choose it again.',
  ),
  _ => ('StockMan can\'t read this file', 'It reads Excel files (.xlsx) and CSV files.'),
};

/// Cows, Heifers and so on, for a number of them.
String kindsWords(String kind, int n) => switch ((kind, n)) {
  ('', _) => 'Other animals',
  (_, 1) => kindWords(kind),
  ('calf', _) => 'Calves',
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
