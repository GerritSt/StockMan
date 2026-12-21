import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/src/features/activities/activity_book.dart';
import 'package:stockman/src/features/activities/journal.dart';
import 'package:stockman/src/features/activities/workbook.dart';
import 'package:stockman/src/models/cattle_profile.dart';

/// Rows of the sheet as written. Text cells are strings, numeric cells numbers.
List<List<Object>> _rows(List<int> bytes) {
  final sheet = utf8.decode(
    ZipDecoder()
        .decodeBytes(bytes, verify: true)
        .findFile('xl/worksheets/sheet1.xml')!
        .content,
  );
  return [
    for (final row in RegExp(r'<row [^>]*>(.*?)</row>').allMatches(sheet))
      [
        for (final cell in RegExp(
          r'<c [^>]*>(?:<v>(.*?)</v>|<is><t[^>]*>(.*?)</t></is>)</c>',
        ).allMatches(row[1]!))
          cell[1] == null ? cell[2]! : num.parse(cell[1]!),
      ],
  ];
}

void main() {
  test(
    'both rehearsal workbooks match the known answers after a restart',
    () async {
      final dir = await Directory.systemTemp.createTemp('stockman-restart-');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/book.jsonl');
      Future<ActivityBook> reopen() =>
          ActivityBook.open('sample', PhoneJournal(file));

      final animals = [
        for (final (id, tag) in [('Ridge-a', '0017'), ('Ridge-b', '17')])
          Cattle(id: id, tagNumber: tag, farmId: 'north', campId: 'Ridge'),
      ];
      final first = await reopen();
      final id = (await first.start(
        (
          farmId: 'north',
          campId: 'Ridge',
          label: 'Sample Farm / Ridge',
          load: () async => animals,
        ),
        animals,
        [
          ActivityJob(first.templates.firstWhere((t) => t.id == 'weight')),
          ActivityJob(
            first.templates.firstWhere((t) => t.id == 'vaccine'),
            product: 'Sample',
            batch: '007',
          ),
        ],
      )).id;
      await first.record(id, 'Ridge-a', 'weight', raw: '348,5');

      // Closed after one weight. Nothing may turn into a dose.
      final second = await reopen();
      var s = second.sessions.single;
      expect(s.id, id);
      expect(s.history.single.value, 348500);
      expect(s.result('Ridge-a', 'vaccine'), isNull);
      expect(s.outstanding, 2);
      await second.record(id, 'Ridge-b', 'weight', raw: '312');
      await second.record(id, 'Ridge-b', 'vaccine', skip: 'Needs review');

      final original = File('${dir.path}/before.xlsx');
      await original.writeAsBytes(resultWorkbook(s));
      final before = _rows(await original.readAsBytes());
      // Tag, activity, status, kg, result or reason, product, batch.
      List<List<Object>> known(List<List<Object>> rows) => [
        for (final row in rows.skip(1)) row.sublist(0, 7),
      ];
      const weights = [
        ['0017', 'Weigh', 'Done', 348.5, '', '', ''],
        ['17', 'Weigh', 'Done', 312, '', '', ''],
      ];
      const skip = [
        '17',
        'Vaccinate',
        'Skipped',
        '',
        'Skipped · Needs review',
        '',
        '',
      ];
      expect(known(before), [
        weights[0],
        ['0017', 'Vaccinate', 'Outstanding', '', '', '', ''],
        weights[1],
        skip,
      ]);
      expect(s.outstanding, 1);

      await second.record(id, 'Ridge-a', 'vaccine', raw: 'confirmed');
      s = (await reopen()).sessions.single;
      final saved = await original.readAsBytes();
      final after = _rows(resultWorkbook(s));
      expect(known(after), [
        weights[0],
        ['0017', 'Vaccinate', 'Done', '', 'Confirmed', 'Sample', '007'],
        weights[1],
        skip,
      ]);
      expect(s.totals('weight'), (done: 2, skipped: 0, left: 0));
      expect(s.totals('vaccine'), (done: 1, skipped: 1, left: 0));
      expect(s.outstanding, 0);
      expect(s.history.length, 4);

      // Only the dose row changes. Identifiers and the first file stay the same.
      for (final i in [0, 1, 3, 4]) {
        expect(after[i], before[i]);
      }
      expect(after[2].sublist(8, 11), before[2].sublist(8, 11));
      expect(_rows(saved), before);
    },
  );
}
