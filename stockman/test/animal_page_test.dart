import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/src/features/activities/activity_book.dart';
import 'package:stockman/src/features/activities/animal_page.dart';
import 'package:stockman/src/features/activities/journal.dart';
import 'package:stockman/src/features/activities/look.dart';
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

Cattle _cow(String id, String tag) =>
    Cattle(id: id, tagNumber: tag, farmId: 'north', campId: 'ridge');

void main() {
  late _Journal journal;
  late ActivityBook book;
  late FieldSession s;

  // Real letter widths. The default test font wraps lines that a phone does
  // not, which hides buttons landing on top of each other.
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

  Finder job(String id) => find.byKey(ValueKey('job-$id'));
  Finder save(String id) => find.byKey(ValueKey('save-$id'));
  Finder field(String id) => find.byKey(ValueKey('answer-$id'));

  Future<void> show(WidgetTester tester, String id) async {
    await tester.tap(find.text('Go ${s.animals[id]!.tagNumber}'));
    await tester.pumpAndSettle();
  }

  Future<void> open(
    WidgetTester tester, {
    double width = 360,
    double scale = 1,
    List<String> jobs = const ['weight', 'vaccine'],
  }) async {
    tester.view.physicalSize = Size(width, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    journal = _Journal();
    book = await ActivityBook.open('u', journal);
    await book.saveTemplate('Dip', InputKind.confirmation, []);
    await book.saveTemplate('Remark', InputKind.note, []);
    final list = [_cow('a', '0017'), _cow('b', '17')];
    s = await book.start(
      (
        farmId: 'north',
        campId: 'ridge',
        label: 'North / Ridge',
        load: () async => list,
      ),
      list,
      [
        for (final name in jobs)
          ActivityJob(
            book.templates.firstWhere((t) => t.id == name || t.title == name),
            product: name == 'vaccine' ? 'Sample' : '',
            batch: name == 'vaccine' ? '007' : '',
          ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: herdbookTheme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        // As in the app, where a header and tabs surround every page.
        home: Scaffold(
          appBar: AppBar(toolbarHeight: 52),
          bottomNavigationBar: const SizedBox(height: 80),
          body: Navigator(
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (context) => Scaffold(
                body: Column(
                  children: [
                    for (final a in list)
                      TextButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                AnimalPage(book: book, session: s, animal: a),
                          ),
                        ),
                        child: Text('Go ${a.tagNumber}'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await show(tester, 'a');
  }

  /// Taps where the button is now, then again at the same points of the screen.
  Future<void> tapAgain(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    final button = find.ancestor(
      of: target,
      matching: find.bySubtype<ButtonStyleButton>(),
      matchRoot: true,
    );
    final box = tester.getRect(button);
    await tester.tapAt(box.center);
    for (final part in [0.05, 0.5, 0.95]) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(Offset(box.center.dx, box.top + box.height * part));
    }
    await tester.pumpAndSettle();
  }

  for (final width in [320.0, 360.0, 390.0, 412.0]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('repeated taps never record a dose at $width x$scale', (
        tester,
      ) async {
        await open(tester, width: width, scale: scale);
        await tester.enterText(field('weight'), '348,5');
        await tester.pumpAndSettle();
        await tester.ensureVisible(save('weight'));
        await tester.pumpAndSettle();
        final below = tester.getTopLeft(job('vaccine'));
        await tapAgain(tester, save('weight'));
        expect(s.result('a', 'weight')!.value, 348500);
        expect(s.history.length, 1);
        expect(tester.getTopLeft(job('vaccine')), below);
        expect(find.text('348.5 kg'), findsOneWidget);
        expect(find.text('Weigh · kg'), findsNothing);
        expect(find.textContaining('Saved on this device'), findsOneWidget);

        await tapAgain(tester, find.text('Open'));
        expect(s.result('a', 'vaccine'), isNull);
        expect(find.text('007'), findsOneWidget);
        await tapAgain(tester, find.text('Confirm 1 dose for 0017'));
        expect(s.history.length, 2);
        expect(find.text('1 dose · Sample · 007'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('closing the keypad does not move another action into reach', (
    tester,
  ) async {
    await open(tester, jobs: ['vaccine', 'Dip', 'weight']);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.showKeyboard(field('weight'));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    await tester.enterText(field('weight'), '312');
    final button = save('weight');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    final scroll = tester.state<ScrollableState>(
      find.ancestor(of: button, matching: find.byType(Scrollable)).first,
    );
    expect(scroll.position.pixels, greaterThan(0));
    final at = tester.getCenter(button);
    await tester.tapAt(at);
    await tester.pump();
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    expect(s.result('a', 'weight')!.value, 312000);
    await tester.tapAt(at);
    await tester.pumpAndSettle();
    expect(s.history.length, 1);
    // Another save closes the dose, so it needs its own step again.
    expect(find.text('Open'), findsOneWidget);
    expect(find.textContaining('Confirm 1 dose'), findsNothing);
  });

  testWidgets('drafts stay with their job and animal, and leaving asks', (
    tester,
  ) async {
    await open(tester, jobs: ['weight', 'Remark', 'vaccine']);
    await tester.enterText(field('weight'), '348.5');
    final remark = s.jobs.keys.elementAt(1);
    await tester.enterText(field(remark), 'Limps');
    await tester.pumpAndSettle();
    await tapAgain(tester, save('weight'));
    expect(find.text('Limps'), findsOneWidget);
    await tester.ensureVisible(find.text('Next animal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next animal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stay'));
    await tester.pumpAndSettle();
    expect(find.text('Limps'), findsOneWidget);
    await tester.state<NavigatorState>(find.byType(Navigator).last).maybePop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave without saving'));
    await tester.pumpAndSettle();
    await show(tester, 'b');
    expect(find.text('Limps'), findsNothing);
    expect(find.text('Tag 17'), findsOneWidget);
    await tester.ensureVisible(find.text('Next animal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next animal'));
    await tester.pumpAndSettle();
    await show(tester, 'a');
    expect(find.text('348.5 kg'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
    expect(s.history.length, 1);
  });

  testWidgets('a failed save keeps the entry and can be retried', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(field('weight'), '348.5');
    journal.fail = true;
    await tapAgain(tester, save('weight'));
    expect(find.textContaining('Could not confirm the save'), findsOneWidget);
    expect(find.text('348.5'), findsOneWidget);
    expect(find.text('Correct'), findsNothing);
    expect(s.history, isEmpty);
    journal.fail = false;
    await tapAgain(tester, save('weight'));
    expect(s.history.length, 1);
  });

  Future<void> choose(WidgetTester tester, String from, String reason) async {
    await tester.ensureVisible(find.text(from).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(from).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(reason).last);
    await tester.pumpAndSettle();
  }

  bool enabled(WidgetTester tester, String id) =>
      tester.widget<FilledButton>(save(id)).onPressed != null;

  testWidgets('a skip needs a reason and Do now keeps it in the history', (
    tester,
  ) async {
    await open(tester);
    await tapAgain(tester, find.text('Open'));
    await tester.tap(find.text('Skip with reason'));
    await tester.pumpAndSettle();
    expect(enabled(tester, 'vaccine'), isFalse);
    await choose(tester, 'Choose a reason', 'Needs review');
    await tapAgain(tester, find.text('Record skip for 0017'));
    expect(find.text('Skipped · Needs review'), findsOneWidget);
    expect(s.history.length, 1);

    await tapAgain(tester, find.text('Do now'));
    expect(s.history.length, 1);
    await tapAgain(tester, find.text('Confirm 1 dose for 0017'));
    expect(s.history.length, 2);
    expect(s.result('a', 'vaccine')!.value, isTrue);
    expect(s.result('a', 'vaccine')!.reason, 'Done later');
    expect(find.textContaining('Was Skipped · Needs review'), findsOneWidget);
  });

  testWidgets('a reason of your own is saved in your words', (tester) async {
    await open(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await choose(tester, 'Choose a reason', 'Another reason');
    expect(enabled(tester, 'weight'), isFalse);
    await tester.enterText(
      find.byKey(const ValueKey('note-weight')),
      'Scale broken',
    );
    await tester.pumpAndSettle();
    await tapAgain(tester, save('weight'));
    expect(s.result('a', 'weight')!.skip, 'Scale broken');
    expect(s.history.length, 1);
  });

  testWidgets('a correction shows both values and can take a dose back', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(field('weight'), '9999');
    await tester.pumpAndSettle();
    await tapAgain(tester, save('weight'));
    await tester.tap(find.text('Correct'));
    await tester.pumpAndSettle();
    expect(find.text('Saved now'), findsOneWidget);
    expect(find.text('9999 kg'), findsOneWidget);
    await tester.enterText(field('weight'), '9999');
    await tester.pumpAndSettle();
    expect(find.text('Same as the saved result'), findsOneWidget);
    await tester.enterText(field('weight'), '348,5');
    await tester.pumpAndSettle();
    expect(enabled(tester, 'weight'), isFalse);
    await choose(tester, 'Choose a reason', 'Entered wrongly');
    expect(find.text('Change to 348.5 kg for 0017'), findsOneWidget);
    await tapAgain(tester, save('weight'));
    expect(find.text('348.5 kg'), findsOneWidget);
    expect(find.text('Was 9999 kg · Entered wrongly'), findsOneWidget);
    expect(s.history.length, 2);

    await tapAgain(tester, find.text('Open'));
    await tapAgain(tester, save('vaccine'));
    expect(s.result('a', 'vaccine')!.value, isTrue);
    await tester.ensureVisible(find.text('Correct').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Correct').last);
    await tester.pumpAndSettle();
    expect(find.text('Was no dose given?'), findsOneWidget);
    await choose(tester, 'Choose a reason', 'Wrong animal');
    await tapAgain(tester, find.text('Record no dose for 0017'));
    expect(s.result('a', 'vaccine')!.skip, 'Wrong animal');
    expect(s.history.length, 4);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a finished session is read only', (tester) async {
    await open(tester, jobs: ['weight']);
    for (final id in ['a', 'b']) {
      await book.record(s.id, id, 'weight', raw: '300');
    }
    await book.finish(s.id);
    await tester.ensureVisible(find.text('Next animal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next animal'));
    await tester.pumpAndSettle();
    await show(tester, 'a');
    expect(find.text('Locked results'), findsOneWidget);
    expect(find.text('Back to results'), findsOneWidget);
    for (final gone in ['Correct', 'Skip', 'Next animal']) {
      expect(find.text(gone), findsNothing);
    }
    expect(find.byType(TextField), findsNothing);
  });
}
