import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/src/features/activities/activity_book.dart';
import 'package:stockman/src/features/activities/journal.dart';
import 'package:stockman/src/features/activities/workbook.dart';
import 'package:stockman/src/models/cattle_profile.dart';

final cow = Cattle(
  id: 'a',
  tagNumber: '0017',
  farmId: 'north',
  campId: 'ridge',
);
final other = Cattle(
  id: 'b',
  tagNumber: '=1+2',
  farmId: 'north',
  campId: 'ridge',
);
final CampOption camp = (
  farmId: 'north',
  campId: 'ridge',
  label: 'North & Ridge',
  load: () async => [cow, other],
);

void main() {
  late File file;
  late ActivityBook book;
  late ActivityJob weigh;
  late ActivityJob vaccinate;
  Future<ActivityBook> reopen() =>
      ActivityBook.open('owner', PhoneJournal(file));
  setUp(() async {
    final dir = await Directory.systemTemp.createTemp('stockman-test-');
    addTearDown(() => dir.delete(recursive: true));
    file = File('${dir.path}/book.jsonl');
    book = await reopen();
    weigh = ActivityJob(book.templates.first);
    vaccinate = ActivityJob(
      book.templates.elementAt(1),
      product: 'A&B',
      batch: '007',
    );
  });

  test(
    'a new list keeps sex and breed, and an older list still opens',
    () async {
      final bull = Cattle(
        id: 'c',
        tagNumber: 'B-04',
        tagColour: 'Blue',
        sex: 'Bull',
        breed: {'Bonsmara': 100.0},
        farmId: 'north',
        campId: 'ridge',
      );
      final s = await book.start(camp, [cow, bull], [weigh]);
      final saved = (await reopen()).sessions.single.animals;
      expect(saved['c']!.sex, 'Bull');
      expect(saved['c']!.breed, {'Bonsmara': 100.0});
      expect(saved['a']!.sex, isNull);

      final line = (await file.readAsLines()).single;
      final older = jsonDecode(line) as Map<String, dynamic>;
      for (final animal in older['animals'] as List) {
        (animal as Map)
          ..remove('sex')
          ..remove('breed');
      }
      await file.writeAsString('${jsonEncode(older)}\n');
      final copy = await reopen();
      await copy.record(s.id, 'c', 'weight', raw: '640');
      final list = (await reopen()).sessions.single;
      expect(list.animals['c']!.breed, isNull);
      expect(list.result('c', 'weight')!.value, 640000);
    },
  );

  test('restart, skip, correction, close and immutable history', () async {
    final s = await book.start(camp, [cow], [weigh, vaccinate]);
    await book.record(s.id, 'a', 'weight', raw: '348,5');
    expect(s.outstanding, 1);
    await expectLater(book.finish(s.id), throwsFormatException);
    final copy = await reopen();
    final loaded = copy.sessions.single;
    expect(loaded.animals['a']!.tagNumber, '0017');
    expect(loaded.result('a', 'weight')!.value, 348500);
    expect(loaded.result('a', 'vaccine'), isNull);
    await copy.record(s.id, 'a', 'vaccine', skip: 'Review');
    expect(loaded.totals('vaccine'), (done: 0, skipped: 1, left: 0));
    final prior = loaded.result('a', 'weight')!.id;
    await expectLater(
      copy.record(s.id, 'a', 'weight', raw: '350'),
      throwsFormatException,
    );
    await expectLater(
      copy.record(s.id, 'a', 'weight', raw: '350', previous: prior),
      throwsFormatException,
    );
    await copy.record(
      s.id,
      'a',
      'weight',
      raw: '350',
      previous: prior,
      reason: 'Typo',
    );
    await expectLater(
      copy.record(
        s.id,
        'a',
        'weight',
        raw: '300',
        previous: prior,
        reason: 'stale',
      ),
      throwsFormatException,
    );
    await copy.finish(s.id);
    final finalSession = (await reopen()).sessions.single;
    expect(finalSession.closed, isTrue);
    expect(finalSession.result('a', 'weight')!.value, 350000);
    expect(finalSession.history.length, 3);
    expect(finalSession.totals('weight').done, 1);
    await expectLater(copy.finish(s.id), throwsFormatException);
  });

  test(
    'foreign scope, mismatched user, invalid input and duplicate IDs fail closed',
    () async {
      final wrong = Cattle(
        id: 'a',
        tagNumber: '0017',
        farmId: 'south',
        campId: 'ridge',
      );
      await expectLater(
        book.start(camp, [wrong], [weigh]),
        throwsFormatException,
      );
      await expectLater(
        book.start(camp, [cow, cow], [weigh]),
        throwsFormatException,
      );
      await expectLater(
        book.start(camp, [cow], [weigh, weigh]),
        throwsFormatException,
      );
      final s = await book.start(camp, [cow], [weigh, vaccinate]);
      await expectLater(
        ActivityBook.open('other', PhoneJournal(file)),
        throwsFormatException,
      );
      await expectLater(
        book.record(s.id, 'b', 'weight', raw: '1'),
        throwsFormatException,
      );
      await expectLater(
        book.record(s.id, 'a', 'vaccine'),
        throwsFormatException,
      );
      for (final raw in ['0', '-1', 'NaN', '2.1234', '12,3.4']) {
        await expectLater(
          book.record(s.id, 'a', 'weight', raw: raw),
          throwsFormatException,
        );
      }
      expect(s.history, isEmpty);
    },
  );

  test(
    'detect stale writer, interrupted tail and corrupted complete records',
    () async {
      final s = await book.start(camp, [cow], [weigh]);
      final stale = await reopen();
      await book.record(s.id, 'a', 'weight', raw: '123');
      await expectLater(
        stale.record(s.id, 'a', 'weight', raw: '456'),
        throwsStateError,
      );
      expect(stale.sessions.single.history, isEmpty);
      await file.writeAsString('{"cut":', mode: FileMode.append);
      await (await reopen()).finish(s.id);
      expect((await reopen()).sessions.single.closed, isTrue);
      await file.writeAsString('broken\n', mode: FileMode.append);
      await expectLater(reopen(), throwsFormatException);
    },
  );

  test(
    'template revisions leave prior work alone and choice fields validate',
    () async {
      await book.saveTemplate('Hooves', InputKind.choice, ['OK', 'Recheck']);
      final t = book.templates.last;
      final s = await book.start(camp, [cow], [ActivityJob(t)]);
      await book.saveTemplate('Hoof inspection', InputKind.choice, [
        'Sound',
        'Review',
      ], editing: t);
      await expectLater(
        book.record(s.id, 'a', t.id, raw: 'Sound'),
        throwsFormatException,
      );
      await book.record(s.id, 'a', t.id, raw: 'OK');
      final copy = await reopen();
      expect(copy.templates.last.version, 2);
      expect(copy.sessions.single.jobs[t.id]!.definition.title, 'Hooves');
      expect(copy.sessions.single.history.single.value, 'OK');
    },
  );

  test(
    'workbook keeps tags literal, weight numeric, blanks outstanding and skips explicit',
    () async {
      final s = await book.start(camp, [cow, other], [weigh, vaccinate]);
      await book.record(s.id, 'a', 'weight', raw: '348.5');
      await book.record(s.id, 'a', 'vaccine', raw: 'confirmed');
      await book.record(s.id, 'b', 'vaccine', skip: 'Review');
      final zip = ZipDecoder().decodeBytes(resultWorkbook(s), verify: true);
      final sheet = utf8.decode(
        zip.findFile('xl/worksheets/sheet1.xml')!.content,
      );
      expect(sheet, contains('>0017</t>'));
      expect(sheet, contains('>348.5</v>'));
      expect(sheet, contains('>=1+2</t>'));
      expect(sheet, isNot(contains('<f>')));
      expect(sheet, contains('A&amp;B'));
      expect(sheet, contains('Outstanding'));
      expect(sheet, contains('Skipped'));
      expect('<row '.allMatches(sheet).length, 5);
    },
  );
}
