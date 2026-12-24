import 'dart:io';

import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/session_report.dart';
import 'package:stockman/output/report_table.dart';
import 'package:stockman/screens/words/animal_words.dart';
import 'package:stockman/screens/words/group_words.dart';
import 'package:stockman/screens/words/job_words.dart';

/// Reports that were filled in by hand, so a mistake in the farm can't hide a mistake in a file.

/// The words that the app gives to its files.
const appWords = FileWords(
  jobTitle: jobTitle,
  jobColumn: jobResult,
  jobDone: jobDone,
  picked: pickedWords,
  groupTitle: groupTitle,
  animal: animalWords,
);

const sample = ReportBottle(product: 'Sample', batch: '007', expires: '2027-06');
const weighAndVaccinate = [ReportJob('weigh', unit: 'kg'), ReportJob('vaccinate')];

/// The rehearsal of docs/design/brief.md: two weights, one dose, one skip with a reason, nothing left.
final knownAnswers = SessionReport(
  farm: 'Môreson',
  day: Day('2027-01-04'),
  groups: const ['1'],
  camps: const ['Hoë Kamp'],
  people: const ['Zoë'],
  jobs: weighAndVaccinate,
  bottles: const [sample],
  rows: const [
    ReportRow(
      tag: '0017',
      colour: 'blue',
      kind: 'cow',
      breed: 'Bonsmara',
      group: '1',
      camp: 'Hoë Kamp',
      results: [
        ReportResult(Outcome.done, value: 348.5),
        ReportResult(Outcome.done, bottle: sample),
      ],
    ),
    ReportRow(
      tag: '17',
      colour: 'yellow',
      kind: 'heifer',
      breed: 'Angus',
      group: '1',
      camp: 'Hoë Kamp',
      results: [
        ReportResult(Outcome.done, value: 312.0),
        ReportResult(Outcome.skipped, reason: 'Needs review'),
      ],
    ),
  ],
);

/// One animal with these two results, and nothing else around it.
SessionReport oneAnimal(
  ReportResult weight,
  ReportResult dose, {
  List<ReportBottle> bottles = const [sample],
}) => SessionReport(
  farm: 'Sample Farm',
  day: Day('2027-01-04'),
  groups: const ['1'],
  people: const ['Anna'],
  jobs: weighAndVaccinate,
  bottles: bottles,
  rows: [
    ReportRow(tag: '0017', colour: 'blue', kind: 'cow', group: '1', results: [weight, dose]),
  ],
);

/// 100 cattle in two groups, enough for several pages. Every tenth has a note. The last three are not done.
final manyCattle = SessionReport(
  farm: 'Sample Farm',
  day: Day('2027-01-04'),
  groups: const ['1', 'Speenkalwers'],
  camps: const ['Hill', 'Valley'],
  people: const ['Anna', 'Ben'],
  jobs: weighAndVaccinate,
  bottles: const [sample],
  rows: [
    for (var i = 1; i <= 100; i++)
      ReportRow(
        tag: '$i'.padLeft(4, '0'),
        colour: 'blue',
        kind: 'cow',
        breed: 'Bonsmara × Angus',
        group: i.isEven ? '1' : 'Speenkalwers',
        camp: i.isEven ? 'Hill' : 'Valley',
        results: i > 97
            ? const [ReportResult(Outcome.left), ReportResult(Outcome.left)]
            : [
                ReportResult(
                  Outcome.done,
                  value: 300 + i,
                  reason: i % 10 == 0 ? 'Entered wrong' : null,
                  earlier: [if (i % 10 == 0) 900.5],
                ),
                const ReportResult(Outcome.done, bottle: sample),
              ],
      ),
  ],
);

/// Keeps a file for test/read_files.py, when STOCKMAN_EXAMPLE_FILES names a folder for it.
void keepExample(String name, List<int> bytes) {
  final folder = Platform.environment['STOCKMAN_EXAMPLE_FILES'];
  if (folder == null) return;
  File('$folder/$name')
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes);
}
