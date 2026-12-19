import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/src/Pages/Activities/activities_page.dart';
import 'package:stockman/src/features/activities/activity_book.dart';
import 'package:stockman/src/features/activities/animal_history.dart';
import 'package:stockman/src/features/activities/journal.dart';
import 'package:stockman/src/models/cattle_profile.dart';

class _Journal implements ActivityJournal {
  final rows = <Data>[];
  @override
  Future<List<Data>> read() async => rows;
  @override
  Future<void> append(Data action) async => rows.add(action);
}

void main() {
  final cow = Cattle(
    id: 'a',
    farmId: 'north',
    campId: 'ridge',
    tagNumber: '0017',
    tagColour: 'Blue',
  );
  final other = Cattle(
    id: 'b',
    farmId: 'north',
    campId: 'ridge',
    tagNumber: '0017',
    tagColour: 'Green',
  );
  final CampOption ridge = (
    farmId: 'north',
    campId: 'ridge',
    label: 'North / Ridge',
    load: () async => [cow, other],
  );
  late ActivityBook book;
  late _Journal journal;
  late ActivityJob weight;
  late ActivityJob vaccine;

  setUp(() async {
    journal = _Journal();
    book = await ActivityBook.open('owner', journal);
    weight = ActivityJob(book.templates.first);
    vaccine = ActivityJob(
      book.templates.elementAt(1),
      product: 'Example',
      batch: '007',
    );
  });

  test(
    'tag changes and overlapping sessions keep capture order after a correction and restart',
    () async {
      final first = await book.start(ridge, [cow, other], [weight, vaccine]);
      await book.record(first.id, 'a', 'weight', raw: '290');
      await book.record(first.id, 'b', 'weight', raw: '900');
      final moved = Cattle(
        id: 'a',
        farmId: 'north',
        campId: 'hill',
        tagNumber: '17',
      );
      final second = await book.start(
        (
          farmId: 'north',
          campId: 'hill',
          label: 'North / Hill',
          load: () async => [moved],
        ),
        [moved],
        [weight],
      );
      await book.record(second.id, 'a', 'weight', raw: '350');
      await book.finish(second.id);
      await book.record(
        first.id,
        'a',
        'weight',
        raw: '291',
        reason: 'Misread',
        previous: first.result('a', 'weight')!.id,
      );
      final last = await book.start(ridge, [cow], [weight]);
      await book.record(last.id, 'a', 'weight', skip: 'Not seen');
      final copy = await ActivityBook.open('owner', journal);
      final history = AnimalHistory(copy, 'north', 'a');
      expect(history.results.map((r) => r.current.value), [
        null,
        350000,
        291000,
      ]);
      expect(history.results.first.current.skipped, isTrue);
      expect(history.latestWeight!.session.campId, 'hill');
      expect(history.results.last.original.value, 290000);
      expect(history.results.last.current.reason, 'Misread');
      expect(history.results.last.session.animals['a']!.tagNumber, '0017');
      expect(history.outstanding, 1);
      expect(
        AnimalHistory(copy, 'north', 'b').latestWeight!.current.value,
        900000,
      );
    },
  );

  test(
    'same ID on a different farm and withdrawn readings cannot supply the last weight',
    () async {
      final s = await book.start(ridge, [cow], [weight]);
      await book.record(s.id, 'a', 'weight', raw: '300');
      await book.record(
        s.id,
        'a',
        'weight',
        skip: 'Absent',
        reason: 'Wrong animal',
        previous: s.result('a', 'weight')!.id,
      );
      final south = Cattle(
        id: 'a',
        farmId: 'south',
        campId: 'ridge',
        tagNumber: '0017',
      );
      final t = await book.start(
        (
          farmId: 'south',
          campId: 'ridge',
          label: 'South / Ridge',
          load: () async => [south],
        ),
        [south],
        [weight],
      );
      await book.record(t.id, 'a', 'weight', raw: '700');
      final history = AnimalHistory(book, 'north', 'a');
      expect(history.latestWeight, isNull);
      expect(history.results.single.current.skip, 'Absent');
      expect(
        AnimalHistory(book, 'south', 'a').latestWeight!.current.value,
        700000,
      );
      expect(AnimalHistory(book, 'north', 'absent').results, isEmpty);
      expect(() => AnimalHistory(book, '', 'a'), throwsFormatException);
      await expectLater(
        ActivityBook.open('different', journal),
        throwsFormatException,
      );
    },
  );

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> register(WidgetTester tester, Camps camps) async {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: ActivitiesPage(
          userId: 'owner',
          camps: camps,
          openBook: () => ActivityBook.open('owner', journal),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.text('Cattle register'));
  }

  testWidgets(
    'offline lists disambiguate duplicates and show one confirmed vaccine with its batch',
    (tester) async {
      final s = await book.start(ridge, [cow, other], [vaccine]);
      await book.record(s.id, 'a', 'vaccine', raw: 'confirmed');
      await book.record(s.id, 'b', 'vaccine', skip: 'Absent');
      await register(tester, () async => throw StateError('offline'));
      expect(find.text('Could not load camps.'), findsOneWidget);
      await tap(tester, find.text('North / Ridge'));
      await tester.enterText(find.byType(TextField), '0017');
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ListTile, '0017'), findsNWidgets(2));
      expect(find.textContaining('Same tag'), findsOneWidget);
      await tap(tester, find.textContaining('Green'));
      expect(find.textContaining('Skipped'), findsOneWidget);
      expect(find.textContaining('Batch 007'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(tester, find.textContaining('Blue'));
      expect(find.text('Vaccinate · Confirmed'), findsOneWidget);
      expect(find.text('Example · Batch 007'), findsOneWidget);
      expect(journal.rows.length, 3);
    },
  );

  testWidgets('current camp fails closed on a mismatched row and can retry', (
    tester,
  ) async {
    var calls = 0;
    await register(
      tester,
      () async => [
        (
          farmId: 'north',
          campId: 'ridge',
          label: 'Ridge',
          load: () async {
            if (++calls == 1) {
              return [
                Cattle(
                  id: 'x',
                  farmId: 'other',
                  campId: 'ridge',
                  tagNumber: 'secret',
                ),
              ];
            }
            return [cow];
          },
        ),
      ],
    );
    await tap(tester, find.text('Ridge'));
    expect(find.text('secret'), findsNothing);
    await tap(tester, find.text('Retry'));
    await tap(tester, find.text('0017'));
    expect(find.text('No weight recorded'), findsOneWidget);
    expect(find.textContaining('No activity results'), findsOneWidget);
  });
}
