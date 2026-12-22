import 'dart:io';

import 'package:flutter/material.dart';
import 'package:stockman/activity_sample.dart' show OfflinePractice;
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/src/Pages/Activities/activities_page.dart';
import 'package:stockman/src/features/activities/activity_book.dart';
import 'package:stockman/src/features/activities/journal.dart';
import 'package:stockman/src/models/cattle_profile.dart';

class MemoryJournal implements ActivityJournal {
  final rows = <Data>[];
  bool fail = false;
  @override
  Future<List<Data>> read() async => rows;
  @override
  Future<void> append(Data action) async {
    if (fail) throw StateError('disk full');
    rows.add(action);
  }
}

void main() {
  final CampOption camp = (
    label: 'North / Ridge',
    farmId: 'north',
    campId: 'ridge',
    load: () async => [
      Cattle(id: 'a', tagNumber: '0017', farmId: 'north', campId: 'ridge'),
    ],
  );

  test('offline practice refuses Dart HTTP clients', () {
    HttpOverrides.runWithHttpOverrides<void>(() {
      expect(() => HttpClient(), throwsA(isA<SocketException>()));
    }, OfflinePractice());
  });

  testWidgets('offline practice stays labelled and uses a local journal', (
    tester,
  ) async {
    final journal = MemoryJournal();
    await tester.pumpWidget(
      MaterialApp(
        home: ActivitiesPage(
          userId: 'practice',
          camps: () async => [camp],
          sample: true,
          offlinePractice: true,
          openBook: () => ActivityBook.open('practice', journal),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Offline practice'), findsOneWidget);
    expect(
      find.text('Practice herd only. Changes stay on this device.'),
      findsOneWidget,
    );
    expect(journal.rows, isEmpty);
  });

  testWidgets('adding a custom check leaves the built-in jobs intact', (
    tester,
  ) async {
    final journal = MemoryJournal();
    await tester.pumpWidget(
      MaterialApp(
        home: ActivitiesPage(
          userId: 'u',
          camps: () async => [camp],
          openBook: () => ActivityBook.open('u', journal),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Add activity'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add activity'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Inspect hooves');
    await tester.tap(find.text('Save template'));
    await tester.pumpAndSettle();
    final reopened = await ActivityBook.open('u', journal);
    expect(reopened.templates.last.title, 'Inspect hooves');
    expect(reopened.templates.last.kind, InputKind.confirmation);
    expect(reopened.templates.first.kind, InputKind.weight);
    expect(reopened.sessions, isEmpty);
  });

  testWidgets(
    'capture, pause, reopen and review a combined session on a phone',
    (tester) async {
      tester.view.physicalSize = const Size(360, 760);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final journal = MemoryJournal();
      Widget app(String owner) => MaterialApp(
        home: ActivitiesPage(
          userId: owner,
          camps: () async => [camp],
          openBook: () => ActivityBook.open(
            owner,
            owner == 'u' ? journal : MemoryJournal(),
          ),
        ),
      );
      Future<void> tap(String value) async {
        final f = find.text(value).last;
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      await tester.pumpWidget(app('u'));
      await tester.pumpAndSettle();
      expect(find.text('Weigh'), findsOneWidget);
      expect(find.text('Vaccinate'), findsOneWidget);
      await tap('Start new session');
      final picker = find.byType(DropdownButtonFormField<CampOption>);
      await tester.tap(picker);
      await tester.pumpAndSettle();
      await tap('North / Ridge');
      await tap('Vaccinate');
      await tap('Weigh');
      for (final (field, value) in [
        ('product', 'Sample'),
        ('batch', 'Batch A'),
      ]) {
        final f = find.byKey(ValueKey(field));
        await tester.ensureVisible(f);
        await tester.enterText(f, value);
        await tester.pumpAndSettle();
      }
      await tap('Choose cattle');
      await tap('Select all');
      await tap('Review 1 animal');
      await tap('I compared this with the bottle');
      await tap('Start with 1 animal');
      await tap('0017');
      await tester.enterText(find.byType(TextField).last, '348,5');
      await tester.tap(find.byTooltip('Animal history'));
      await tester.pumpAndSettle();
      expect(find.text('No weight recorded'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('348,5'), findsOneWidget);
      journal.fail = true;
      await tap('Save 348.5 kg for 0017');
      expect(journal.rows.length, 1);
      expect(find.textContaining('Could not confirm'), findsOneWidget);
      expect(find.text('348,5'), findsOneWidget);
      journal.fail = false;
      await tap('Save 348.5 kg for 0017');
      expect(find.text('348.5 kg'), findsOneWidget);
      expect(find.textContaining('Confirm 1 dose'), findsNothing);
      await tap('Next animal');
      await tap('Pause');
      await tester.pumpWidget(app('different'));
      await tester.pumpAndSettle();
      expect(find.text('Resume session'), findsNothing);
      await tester.pumpWidget(app('u'));
      await tester.pumpAndSettle();
      await tap('Resume session');
      await tap('0017');
      expect(find.text('348.5 kg'), findsOneWidget);
      await tap('Open');
      await tap('Confirm 1 dose for 0017');
      await tap('Next animal');
      await tap('Review and finish');
      await tap('Finish session');
      await tap('Finish session');
      expect(
        (await ActivityBook.open('u', journal)).sessions.single.closed,
        isTrue,
      );
      expect(find.text('Session finished'), findsOneWidget);
    },
  );
}
