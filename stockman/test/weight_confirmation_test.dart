import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/src/features/activities/activity_book.dart';
import 'package:stockman/src/features/activities/animal_page.dart';
import 'package:stockman/src/features/activities/journal.dart';
import 'package:stockman/src/models/cattle_profile.dart';

class _Journal implements ActivityJournal {
  final rows = <Map<String, dynamic>>[];
  @override
  Future<List<Map<String, dynamic>>> read() async => [...rows];
  @override
  Future<void> append(Map<String, dynamic> action) async => rows.add(action);
}

void main() {
  late FieldSession s;
  final save = find.byKey(const ValueKey('save-weight'));
  final answer = find.byKey(const ValueKey('answer-weight'));

  Future<void> open(WidgetTester tester, {String tag = '0017'}) async {
    tester.view.physicalSize = const Size(320, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final book = await ActivityBook.open('u', _Journal());
    final cow = Cattle(
      id: 'a',
      tagNumber: tag,
      farmId: 'north',
      campId: 'ridge',
    );
    s = await book.start(
      (
        farmId: 'north',
        campId: 'ridge',
        label: 'North / Ridge',
        load: () async => [cow],
      ),
      [cow],
      [ActivityJob(book.templates.firstWhere((t) => t.id == 'weight'))],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 760),
            textScaler: TextScaler.linear(1.3),
          ),
          child: AnimalPage(
            key: UniqueKey(),
            book: book,
            session: s,
            animal: cow,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String value) async {
    await tester.enterText(answer, value);
    await tester.pump();
  }

  bool enabled(WidgetTester tester) =>
      tester.widget<FilledButton>(save).onPressed != null;

  test('a weight is written without losing or adding decimals', () {
    expect(weightText(348500), '348.5 kg');
    expect(weightText(312000), '312 kg');
    expect(weightText(348125), '348.125 kg');
    expect(weightText(999999999), '999999.999 kg');
    expect(weightText(1), '0.001 kg');
  });

  testWidgets('Save names the exact weight and the full tag', (tester) async {
    for (final (typed, tag, shown) in [
      ('348,5', '0017', 'Save 348.5 kg for 0017'),
      ('348.5', '17', 'Save 348.5 kg for 17'),
      ('0348.500', '0017', 'Save 348.5 kg for 0017'),
      ('348.125', '0017', 'Save 348.125 kg for 0017'),
      ('312', '17', 'Save 312 kg for 17'),
    ]) {
      await open(tester, tag: tag);
      await type(tester, typed);
      expect(find.text(shown), findsOneWidget);
      expect(enabled(tester), isTrue);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('an invalid entry removes the reading and cannot be saved', (
    tester,
  ) async {
    await open(tester);
    expect(enabled(tester), isFalse);
    for (final bad in ['', '0', '-5', '348.1234', '12,3.4', 'abc']) {
      await type(tester, '348.5');
      expect(enabled(tester), isTrue);
      await type(tester, bad);
      expect(find.textContaining('348.5 kg'), findsNothing, reason: bad);
      expect(enabled(tester), isFalse, reason: bad);
      await tester.tap(save);
      await tester.pump();
    }
    expect(s.history, isEmpty);
  });

  testWidgets('two quick taps record the weight that was shown, once', (
    tester,
  ) async {
    await open(tester);
    await type(tester, '312');
    final at = tester.getCenter(save);
    await tester.tapAt(at);
    await tester.tapAt(at);
    await tester.pumpAndSettle();
    expect(s.history.single.value, 312000);
    expect(find.text('312 kg'), findsOneWidget);

    await tester.tap(find.text('Correct'));
    await tester.pumpAndSettle();
    await type(tester, '321,25');
    expect(find.text('Saved now'), findsOneWidget);
    await tester.ensureVisible(find.text('Choose a reason').first);
    await tester.tap(find.text('Choose a reason').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Checked again').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Change to 321.25 kg for 0017'));
    await tester.tap(find.text('Change to 321.25 kg for 0017'));
    await tester.pumpAndSettle();
    expect(find.text('321.25 kg'), findsOneWidget);
    await tester.ensureVisible(find.text('Entry history'));
    await tester.tap(find.text('Entry history'));
    await tester.pumpAndSettle();
    expect(find.text('Weigh · 312 kg'), findsOneWidget);
    expect(find.text('Weigh · 321.25 kg'), findsOneWidget);
  });
}
