import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/src/features/activities/activity_book.dart';
import 'package:stockman/src/features/activities/journal.dart';
import 'package:stockman/src/features/activities/look.dart';
import 'package:stockman/src/features/activities/setup.dart';
import 'package:stockman/src/models/cattle_profile.dart';

class _Journal implements ActivityJournal {
  final rows = <Map<String, dynamic>>[];
  bool fail = false;
  @override
  Future<List<Map<String, dynamic>>> read() async => [...rows];
  @override
  Future<void> append(Map<String, dynamic> action) async {
    if (fail) throw StateError('Storage failed');
    rows.add(action);
  }
}

void main() {
  late _Journal journal;
  late ActivityBook book;
  late List<CampOption> camps;
  final start = find.widgetWithText(FilledButton, 'Start with 2 cattle');

  setUpAll(() async {
    final dir =
        '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
    final roboto = FontLoader('Roboto');
    for (final weight in ['Regular', 'Medium', 'Bold']) {
      final bytes = await File('$dir/Roboto-$weight.ttf').readAsBytes();
      roboto.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await roboto.load();
  });

  setUp(() async {
    journal = _Journal();
    book = await ActivityBook.open('u', journal);
    CampOption camp(String id) {
      final list = [
        for (final (i, tag) in ['0017', '17', ''].indexed)
          Cattle(
            id: '$id-$i',
            tagNumber: tag,
            tagColour: ['Blue', 'Yellow', null][i],
            farmId: 'north',
            campId: id,
          ),
      ];
      return (
        farmId: 'north',
        campId: id,
        label: 'Sample Farm / $id',
        load: () async => list,
      );
    }

    camps = [camp('Ridge'), camp('Valley')];
  });

  Future<void> open(
    WidgetTester tester, {
    double width = 360,
    double scale = 1,
    FieldSession? reuse,
  }) async {
    tester.view.physicalSize = Size(width, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: herdbookTheme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => unawaited(
                Navigator.of(context).push(
                  MaterialPageRoute<FieldSession>(
                    builder: (_) => SessionSetup(
                      book: book,
                      camps: () async => camps,
                      reuse: reuse,
                    ),
                  ),
                ),
              ),
              child: const Text('Open setup'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open setup'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    final f = find.text(text).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> camp(WidgetTester tester, String name) async {
    final f = find.byType(DropdownButtonFormField<CampOption>);
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sample Farm / $name').last);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String field, String value) async {
    final f = find.byKey(ValueKey(field));
    await tester.scrollUntilVisible(
      f,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(f, value);
    await tester.pumpAndSettle();
  }

  Future<void> plan(WidgetTester tester) async {
    await camp(tester, 'Ridge');
    await tap(tester, 'Vaccinate');
    await tap(tester, 'Weigh');
    await type(tester, 'product', 'Sample');
    await type(tester, 'batch', '007');
  }

  bool enabled(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed != null;

  test('jobs follow one order, with custom ones before the dose', () async {
    await book.saveTemplate('Inspect hooves', InputKind.confirmation, []);
    expect(
      [for (final t in sessionOrder(book.templates)) t.title],
      ['Weigh', 'Check ear tags', 'Inspect hooves', 'Vaccinate'],
    );
  });

  for (final (width, scale) in [
    (320.0, 1.3),
    (360.0, 1.0),
    (390.0, 1.0),
    (412.0, 1.3),
  ]) {
    testWidgets('three steps read the bottle back at $width x$scale', (
      tester,
    ) async {
      await open(tester, width: width, scale: scale);
      expect(enabled(tester), isFalse);
      await plan(tester);
      await tap(tester, 'Choose cattle');
      expect(enabled(tester), isFalse);
      expect(find.text('Ridge · 3 loaded'), findsOneWidget);
      await tap(tester, 'Select all');
      await tap(tester, 'Review 2 cattle');
      expect(find.text('Weigh · Vaccinate'), findsOneWidget);
      expect(tester.widget<Text>(find.text('Sample')).style!.fontSize, 25);
      expect(tester.widget<Text>(find.text('007')).style!.fontSize, 25);
      expect(enabled(tester), isFalse);
      expect(journal.rows, isEmpty);
      await tap(tester, 'I compared this with the bottle');
      await tester.tap(start);
      await tester.pumpAndSettle();
      final s = book.sessions.single;
      expect(s.jobs.keys, ['weight', 'vaccine']);
      expect(s.jobs['vaccine']!.product, 'Sample');
      expect(s.jobs['vaccine']!.batch, '007');
      expect(s.animals.values.map((a) => a.tagNumber), ['0017', '17']);
      expect(s.history, isEmpty);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a changed bottle or camp must be checked again', (tester) async {
    await open(tester);
    await plan(tester);
    await tap(tester, 'Choose cattle');
    await tap(tester, 'Select all');
    await tap(tester, 'Review 2 cattle');
    await tap(tester, 'I compared this with the bottle');
    expect(start, findsOneWidget);
    // The phone's Back goes up one step and keeps the plan.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await type(tester, 'batch', '008');
    await tap(tester, 'Choose cattle');
    await tap(tester, 'Review 2 cattle');
    expect(find.text('Compare the bottle first'), findsOneWidget);
    expect(enabled(tester), isFalse);

    await tap(tester, 'Edit list');
    await tap(tester, 'Back to the plan');
    await camp(tester, 'Valley');
    expect(find.text('Enter product and batch'), findsOneWidget);
    await type(tester, 'product', 'Sample');
    await type(tester, 'batch', '009');
    await tap(tester, 'Choose cattle');
    expect(enabled(tester), isFalse);
    expect(journal.rows, isEmpty);
  });

  testWidgets('a second tap on Review does not start the session', (
    tester,
  ) async {
    await open(tester);
    await camp(tester, 'Ridge');
    await tap(tester, 'Weigh');
    await tap(tester, 'Choose cattle');
    await tap(tester, 'Select all');
    final box = tester.getRect(find.byType(FilledButton));
    for (final part in [0.05, 0.5, 0.95]) {
      final at = Offset(box.center.dx, box.top + box.height * part);
      await tester.tapAt(at);
      await tester.pump();
      expect(find.text('Check your list'), findsOneWidget);
      await tester.tapAt(at);
      await tester.pumpAndSettle();
      expect(find.text('Choose cattle'), findsOneWidget);
    }
    expect(book.sessions, isEmpty);
  });

  testWidgets('a failed start keeps the plan, and an overlap is named', (
    tester,
  ) async {
    await open(tester);
    await camp(tester, 'Ridge');
    await tap(tester, 'Weigh');
    await tap(tester, 'Choose cattle');
    await tap(tester, 'Select all');
    await tap(tester, 'Review 2 cattle');
    expect(find.textContaining('Already in an open session'), findsNothing);
    journal.fail = true;
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not confirm the save'), findsOneWidget);
    expect(book.sessions, isEmpty);
    journal.fail = false;
    await tester.tap(start);
    await tester.pumpAndSettle();
    final first = book.sessions.single;

    // Reuse takes the activities only.
    await open(tester, reuse: first);
    expect(find.text('Activities · 1'), findsOneWidget);
    expect(find.text('Choose a camp'), findsOneWidget);
    await camp(tester, 'Ridge');
    await tap(tester, 'Choose cattle');
    expect(enabled(tester), isFalse);
    await tap(tester, 'Select all');
    await tap(tester, 'Review 2 cattle');
    expect(
      find.textContaining('Already in an open session in this camp: 0017, 17'),
      findsOneWidget,
    );
  });
}
