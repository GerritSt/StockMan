import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/session_report.dart';
import 'package:stockman/output/session_excel.dart';

import 'known_answers.dart';

void main() {
  /// Reads the file back: a map for each row, with the headings as its keys. A number comes back as a number.
  List<Map<String, Object>> read(List<int> file) {
    final sheet = utf8.decode(ZipDecoder().decodeBytes(file).findFile('xl/worksheets/sheet1.xml')!.content);
    final rows = [
      for (final row in RegExp(r'<row [^>]*>(.*?)</row>').allMatches(sheet))
        [
          for (final cell in RegExp(r'<v>(.*?)</v>|<t [^>]*>(.*?)</t>').allMatches(row[1]!))
            cell[1] == null ? cell[2]! : num.parse(cell[1]!),
        ],
    ];
    return [
      for (final row in rows.skip(1))
        {for (final (index, heading) in rows.first.indexed) '$heading': row[index]},
    ];
  }

  test('the known answers of the rehearsal', () {
    final file = sessionExcel(knownAnswers, appWords);
    keepExample('known-answers.xlsx', file);
    final rows = read(file);
    expect(
      [
        for (final row in rows)
          [
            for (final heading in ['Tag', 'Job', 'Result', 'Unit', 'Status', 'Reason', 'Batch', 'Expires'])
              row[heading],
          ],
      ],
      [
        ['0017', 'Weigh', 348.5, 'kg', 'Done', '', '', ''],
        ['0017', 'Vaccinate', '', '', 'Done', '', '007', '2027-06'],
        ['17', 'Weigh', 312, 'kg', 'Done', '', '', ''],
        ['17', 'Vaccinate', '', '', 'Skipped', 'Needs review', '', ''],
      ],
    );
    expect(rows.first, containsPair('Camp', 'Hoë Kamp'));
    expect(rows.first, containsPair('Recorded by', 'Zoë'));
    expect(rows.first, containsPair('Date', '2027-01-04'));
  });

  test('100 cattle with what is left and what was corrected', () {
    final file = sessionExcel(manyCattle, appWords);
    keepExample('many-cattle.xlsx', file);
    final rows = read(file);
    expect(rows, hasLength(200));
    expect(rows.where((row) => row['Status'] == 'Not done'), hasLength(6));
    expect(rows.where((row) => row['Value before'] == 900.5).map((row) => row['Reason']).toSet(), {
      'Entered wrong',
    });
  });

  test('more than one older value, and a dose that was taken back', () {
    final rows = read(
      sessionExcel(
        oneAnimal(
          const ReportResult(Outcome.done, value: 348.5, earlier: [438.5, 338], reason: 'Misread, Again'),
          const ReportResult(Outcome.left, earlier: [null], reason: 'Not given'),
        ),
        appWords,
      ),
    );
    expect(rows.map((row) => row['Value before']), ['438.5, 338', 'Given']);
    expect(rows.map((row) => row['Status']), ['Done', 'Not done']);
  });

  test('seven jobs, without a row for a pregnancy check of the bull', () {
    final rows = read(sessionExcel(sevenJobs, appWords));
    expect(rows.where((row) => row['Tag'] == '0017'), hasLength(7));
    expect(rows.where((row) => row['Tag'] == '204'), hasLength(6));
    final doses = {
      for (final row in rows.where((row) => row['Tag'] == '0017')) row['Job']: (row['Result'], row['Unit']),
    };
    expect(doses['Deworm'], (6.5, 'ml'), reason: 'a number that can be added up');
    expect(doses['Vaccinate'], ('', ''), reason: 'nobody typed how much');
  });
}
