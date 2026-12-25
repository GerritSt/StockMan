import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/session_report.dart';
import 'package:stockman/output/report_table.dart';

import 'known_answers.dart';

void main() {
  List<List<String>> cellsOf(ReportTable table) => [
    for (final row in table.rows) [for (final cell in row.cells) cell.text],
  ];

  test('the known answers of the rehearsal', () {
    final table = ReportTable(knownAnswers, appWords);
    expect(
      [table.title, table.farm, table.day, table.count, table.camps, table.recordedBy],
      ['Group 1', 'Môreson', '4 January 2027', '2 cattle', 'Camp Hoë Kamp', 'Recorded by Zoë'],
    );
    expect(table.bottles, ['Vaccine: Sample, batch 007, expires June 2027']);
    expect(table.columns.map((column) => column.title), ['Tag', 'Animal', 'Weight, kg', 'Vaccine']);
    expect(cellsOf(table), [
      ['0017', 'Bonsmara cow', '348.5', 'Given'],
      ['17', 'Angus heifer', '312', 'Skipped'],
    ]);
    expect(table.rows.map((row) => row.note), [null, 'Vaccine skipped: Needs review']);
    expect([table.average!.title, ...table.average!.cells], ['Average of 2', '330', '']);
    expect(table.notDone, null);
  });

  /// The two cells and the note of one animal.
  (String, String, String?) shown(ReportResult weight, ReportResult dose) {
    final row = ReportTable(oneAnimal(weight, dose), appWords).rows.single;
    return (row.cells[2].text, row.cells[3].text, row.note);
  }

  test('a note says what was corrected, taken back or skipped, and why', () {
    const given = ReportResult(Outcome.done, bottle: sample);
    expect(
      shown(const ReportResult(Outcome.done, value: 438, earlier: [448], reason: 'Entered wrong'), given),
      ('438', 'Given', 'Weight was 448 kg: Entered wrong'),
    );
    expect(
      shown(const ReportResult(Outcome.done, value: 1, earlier: [3, 2.5], reason: 'Misread, Again'), given),
      ('1', 'Given', 'Weight was 3 kg, then 2.5 kg: Misread, Again'),
    );
    expect(shown(const ReportResult(Outcome.left, earlier: [448], reason: 'Wrong animal'), given), (
      'Not done',
      'Given',
      'Weight taken back, was 448 kg: Wrong animal',
    ));
    const weight = ReportResult(Outcome.done, value: 438);
    expect(shown(weight, const ReportResult(Outcome.left, earlier: [null], reason: 'Not given')), (
      '438',
      'Not done',
      'Vaccine taken back: Not given',
    ));
    expect(shown(weight, const ReportResult(Outcome.skipped, earlier: [null], reason: 'Not given, Sick')), (
      '438',
      'Skipped',
      'Vaccine taken back, skipped: Not given, Sick',
    ));
    expect(
      shown(
        weight,
        const ReportResult(Outcome.done, bottle: sample, earlier: [null], reason: 'Other bottle'),
      ),
      ('438', 'Given', 'Vaccine corrected: Other bottle'),
    );
  });

  test('a dose says how much, and only that it was given when nobody typed it', () {
    const weight = ReportResult(Outcome.done, value: 438);
    String dose(ReportResult result) => shown(weight, result).$2;
    expect(dose(const ReportResult(Outcome.done, bottle: sample, given: 6000)), '6 ml');
    expect(dose(const ReportResult(Outcome.done, bottle: sample, given: 6500)), '6.5 ml');
    expect(dose(const ReportResult(Outcome.done, bottle: sample)), 'Given');
    expect(dose(const ReportResult(Outcome.skipped, reason: 'Sick')), 'Skipped');
  });

  test('two notes of one animal stand after each other', () {
    const skipped = ReportResult(Outcome.skipped, reason: 'Lame');
    expect(shown(skipped, skipped).$3, 'Weight skipped: Lame. Vaccine skipped: Lame');
  });

  test('work that is left is said on top', () {
    expect(ReportTable(manyCattle, appWords).notDone, 'Not done: Weight 3, Vaccine 3');
    const done = ReportResult(Outcome.done, value: 1);
    expect(
      ReportTable(oneAnimal(done, const ReportResult(Outcome.left)), appWords).notDone,
      'Not done: Vaccine 1',
    );
  });

  test('with more than one group, every animal has its group', () {
    final table = ReportTable(manyCattle, appWords);
    expect((table.title, table.camps), ('Group 1 and Speenkalwers', 'Camps Hill and Valley'));
    expect(table.columns[2].title, 'Group');
    expect(cellsOf(table).first, ['0001', 'Bonsmara × Angus cow', 'Speenkalwers', '301', 'Given']);
    expect([table.average!.title, ...table.average!.cells], ['Average of 97', '', '349', '']);
    expect(table.rows.every((row) => row.cells.length == table.columns.length), true);
  });

  test('with more than one bottle, every dose has its batch', () {
    const next = ReportBottle(product: 'Sample', batch: '8', expires: '2028-01');
    final table = ReportTable(
      oneAnimal(
        const ReportResult(Outcome.done, value: 300),
        const ReportResult(Outcome.done, bottle: next),
        bottles: const [sample, next],
      ),
      appWords,
    );
    final typed = ReportTable(
      oneAnimal(
        const ReportResult(Outcome.done, value: 300),
        const ReportResult(Outcome.done, bottle: next, given: 6500),
        bottles: const [sample, next],
      ),
      appWords,
    );
    expect(typed.rows.single.cells.last.text, '6.5 ml, batch 8');
    expect(table.rows.single.cells.last.text, 'Given, batch 8');
    expect(table.bottles.last, 'Vaccine: Sample, batch 8, expires January 2028');
  });

  test('what is not known leaves no hole', () {
    final table = ReportTable(
      SessionReport(
        farm: 'Sample Farm',
        day: Day('2027-12-31'),
        groups: const [],
        people: const ['Anna', 'Ben', 'Carl'],
        jobs: const [ReportJob('a new job')],
        rows: const [
          ReportRow(tag: '', colour: '', results: [ReportResult(Outcome.done)]),
        ],
      ),
      appWords,
    );
    expect(
      [table.title, table.day, table.count, table.camps],
      ['Cattle', '31 December 2027', '1 animal', ''],
    );
    expect(cellsOf(table).single, ['No tag', 'Animal', 'Done']);
    expect((table.average, table.recordedBy), (null, 'Recorded by Anna, Ben and Carl'));
  });
}
