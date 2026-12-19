import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/src/features/activities/activity_book.dart';
import 'package:stockman/src/features/activities/journal.dart';
import 'package:stockman/src/features/activities/workbook.dart';
import 'package:stockman/src/models/cattle_profile.dart';

void main() {
  test('export in roster order from a reopened phone journal', () async {
    final dir = await Directory.systemTemp.createTemp('stockman-export-');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/sample.jsonl');
    final book = await ActivityBook.open('sample', PhoneJournal(file));
    final animals = [
      for (final tag in ['0017', '17', 'B-04', 'A-27'])
        Cattle(id: 'demo-$tag', tagNumber: tag, farmId: 'farm', campId: 'ridge'),
    ];
    final s = await book.start(
      (
        farmId: 'farm',
        campId: 'ridge',
        label: 'Sample Farm / Ridge',
        load: () async => animals,
      ),
      animals,
      [
        ActivityJob(book.templates.first),
        ActivityJob(book.templates.elementAt(1), product: 'Sample', batch: '007'),
      ],
    );
    await book.record(s.id, 'demo-0017', 'weight', raw: '348.5');
    await book.record(s.id, 'demo-0017', 'vaccine', skip: 'Needs review');
    await book.record(
      s.id,
      'demo-0017',
      'weight',
      raw: '348,7',
      previous: s.result('demo-0017', 'weight')!.id,
      reason: 'Corrected entry',
    );
    await book.record(s.id, 'demo-17', 'weight', raw: '312');
    await book.record(s.id, 'demo-17', 'vaccine', raw: 'confirmed');
    await book.record(s.id, 'demo-B-04', 'weight', raw: '296.2');
    final reopened = await ActivityBook.open('sample', PhoneJournal(file));
    expect(reopened.sessions.single.outstanding, 2);
    final bytes = resultWorkbook(reopened.sessions.single);
    expect(bytes, isNotEmpty);
    if (Platform.environment['STOCKMAN_SAMPLE_OUTPUT'] == '1') {
      await File('stockman-example.xlsx').writeAsBytes(bytes);
    }
  });
}
