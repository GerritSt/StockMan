import '../farm/record.dart';
import '../farm/session_report.dart';
import '../words/words.dart';

/// The words of the app that stand in a file. They live in `screens/words/`, which files may not read,
/// so the screen gives them.
class FileWords {
  const FileWords({
    required this.jobTitle,
    required this.jobColumn,
    required this.jobDone,
    required this.ml,
    required this.picked,
    required this.groupTitle,
    required this.animal,
  });

  /// Each gets the name as it is saved, such as weigh, and gives what the farmer reads.
  final String Function(String job) jobTitle, jobColumn, jobDone;

  /// Gives such as "6.5 ml" for thousandths of a ml.
  final String Function(int thousandths) ml;

  /// Gives such as "Pregnant, due Jun 2027" for what was picked.
  final String Function(String job, Data picked) picked;
  final String Function(String name) groupTitle;

  /// Gives such as "Bonsmara cow".
  final String Function(String kind, String breed) animal;
}

/// What stands on the paper, as text. Word and print both draw this and nothing else, so they are the same.
class ReportTable {
  ReportTable(SessionReport report, FileWords words)
    : title = report.groups.isEmpty
          ? tr('Cattle')
          : listWords([for (final name in report.groups) words.groupTitle(name)]),
      farm = report.farm,
      day = _day(report.day),
      count = report.rows.length == 1 ? tr('1 animal') : tr('{n} cattle', {'n': report.rows.length}),
      camps = switch (report.camps) {
        [] => '',
        [final one] => tr('Camp {name}', {'name': one}),
        final more => tr('Camps {names}', {'names': listWords(more)}),
      },
      bottles = [for (final bottle in report.bottles) _bottle(report, bottle, words)],
      notDone = _notDone(report, words),
      columns = _columns(report, words),
      rows = [for (final row in report.rows) _row(report, row, words)],
      average = _average(report),
      onItsSide = report.jobs.length > 4,
      small = report.jobs.length > 7,
      recordedBy = tr('Recorded by {people}', {'people': listWords(report.people)});

  final String title, farm, day, count, camps, recordedBy;

  /// One line for each bottle that was used.
  final List<String> bottles;

  /// How much work is left, such as "Not done: Weight 1, Vaccine 2". Null when all was done or skipped.
  final String? notDone;
  final List<PaperColumn> columns;
  final List<PaperRow> rows;

  /// The last line. Null with fewer than two weights.
  final PaperAverage? average;

  /// Whether the page lies on its side. More than four jobs would be too narrow on a page that stands up.
  final bool onItsSide;

  /// Whether the letters in the table are smaller. With more than seven jobs a word such as Inspection would
  /// break in two.
  final bool small;
}

class PaperColumn {
  const PaperColumn(this.title, this.width, {this.isNumber = false});

  final String title;

  /// Its part of the width of the page, compared with the other columns.
  final int width;

  /// Numbers stand on the right, below each other.
  final bool isNumber;
}

/// One animal.
class PaperRow {
  const PaperRow(this.cells, {this.note});

  /// One for each column. The first is the tag.
  final List<PaperCell> cells;

  /// What was skipped, corrected or taken back, and why. It stands below the row.
  final String? note;
}

class PaperAverage {
  const PaperAverage(this.title, this.cells);

  /// Such as "Average of 5". It stands below the first two columns.
  final String title;

  /// One for each of the other columns, empty where there is nothing to say.
  final List<String> cells;
}

class PaperCell {
  const PaperCell(this.text, {this.noResult = false});

  final String text;

  /// Skipped or not done. It looks different, so that nobody reads it as a result.
  final bool noResult;
}

/// 348.5 and 312, never 312.0. What was picked is said in words.
String shownValue(ReportJob job, Object value, FileWords words) => switch (value) {
  final num number when number == number.roundToDouble() => '${number.round()}',
  final Data picked => words.picked(job.job, picked),
  _ => '$value',
};

List<PaperColumn> _columns(SessionReport report, FileWords words) => [
  PaperColumn(tr('Tag'), 11),
  PaperColumn(tr('Animal'), 23),
  if (_severalGroups(report)) PaperColumn(tr('Group'), 18),
  for (final (index, job) in report.jobs.indexed)
    PaperColumn(
      [words.jobColumn(job.job), ?job.unit].join(', '),
      17,
      isNumber: report.rows.any((row) => row.results[index].value is num),
    ),
];

PaperRow _row(SessionReport report, ReportRow row, FileWords words) {
  final notes = [
    for (final (index, result) in row.results.indexed) ?_note(report.jobs[index], result, words),
  ];
  return PaperRow([
    PaperCell(row.tag.isEmpty ? tr('No tag') : row.tag),
    PaperCell(words.animal(row.kind, row.breed)),
    if (_severalGroups(report)) PaperCell(row.group.isEmpty ? '' : words.groupTitle(row.group)),
    for (final (index, result) in row.results.indexed) _result(report, report.jobs[index], result, words),
  ], note: notes.isEmpty ? null : notes.join('. '));
}

bool _severalGroups(SessionReport report) => report.groups.length > 1;

PaperCell _result(SessionReport report, ReportJob job, ReportResult result, FileWords words) =>
    switch (result.outcome) {
      Outcome.left => PaperCell(tr('Not done'), noResult: true),
      Outcome.skipped => PaperCell(tr('Skipped'), noResult: true),
      Outcome.notAsked => const PaperCell('–', noResult: true),
      Outcome.done => PaperCell(switch ((result.value, result.bottle)) {
        (final value?, _) => shownValue(job, value, words),
        // With one bottle, the line above the table already says which.
        (_, final bottle?) when report.bottles.length > 1 => tr('{given}, batch {batch}', {
          'given': _given(job, result, words),
          'batch': bottle.batch,
        }),
        _ => _given(job, result, words),
      }),
    };

/// The dose when somebody typed it, such as 6.5 ml. Otherwise only that it was given.
String _given(ReportJob job, ReportResult result, FileWords words) =>
    result.given == null ? words.jobDone(job.job) : words.ml(result.given!);

/// Such as "Weight was 448 kg: Entered wrong". The reason stands as it was saved, because it can start
/// with a name.
String? _note(ReportJob job, ReportResult result, FileWords words) {
  final corrected = result.earlier.isNotEmpty;
  if (result.outcome != Outcome.skipped && !corrected && result.reason == null) return null;
  final before = [
    for (final value in result.earlier)
      if (value != null) [shownValue(job, value, words), ?job.unit].join(' '),
  ];
  final happened = [
    if (result.outcome != Outcome.done && corrected) tr('taken back'),
    if (result.outcome == Outcome.skipped) tr('skipped'),
    if (result.outcome == Outcome.done && corrected && before.isEmpty) tr('corrected'),
    if (before.isNotEmpty) tr('was {before}', {'before': before.join(tr(', then '))}),
  ].join(', ');
  final what = [words.jobColumn(job.job), if (happened.isNotEmpty) happened].join(' ');
  return result.reason == null ? what : '$what: ${said(result.reason!)}';
}

String? _notDone(SessionReport report, FileWords words) {
  final left = [
    for (final (index, job) in report.jobs.indexed)
      if (report.rows.where((row) => row.results[index].outcome == Outcome.left).length case final n
          when n > 0)
        '${words.jobColumn(job.job)} $n',
  ];
  return left.isEmpty ? null : tr('Not done: {jobs}', {'jobs': left.join(', ')});
}

/// Of the first job with numbers, which is the weight. Rounded to whole kg, as in the design.
PaperAverage? _average(SessionReport report) {
  for (var index = 0; index < report.jobs.length; index++) {
    final values = [
      for (final row in report.rows)
        if (row.results[index].value case final num value) value,
    ];
    if (values.length < 2) continue;
    final average = values.reduce((a, b) => a + b) / values.length;
    return PaperAverage(tr('Average of {n}', {'n': values.length}), [
      if (_severalGroups(report)) '',
      for (var other = 0; other < report.jobs.length; other++) other == index ? '${average.round()}' : '',
    ]);
  }
  return null;
}

String _bottle(SessionReport report, ReportBottle bottle, FileWords words) {
  final job = [
    for (final (index, job) in report.jobs.indexed)
      if (report.rows.any((row) => row.results[index].bottle == bottle)) words.jobColumn(job.job),
  ].firstOrNull;
  // A bottle that was picked and not used yet belongs to no result.
  return tr('{job}: {product}, batch {batch}, expires {month}', {
    'job': job ?? tr('Bottle'),
    'product': bottle.product,
    'batch': bottle.batch,
    'month': monthOnPaper(bottle.expires),
  });
}

String _day(Day day) => '${int.parse(day.text.substring(8))} ${monthOnPaper(day.text)}';

/// 2027-06 becomes June 2027. Paper has room for the whole name.
String monthOnPaper(String month) =>
    '${tr(_months[int.parse(month.substring(5, 7)) - 1])} ${month.substring(0, 4)}';

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];
