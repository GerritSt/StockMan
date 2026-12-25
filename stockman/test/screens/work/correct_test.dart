import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/jobs/dose.dart';
import 'package:stockman/farm/jobs/vaccinate.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/session_report.dart' hide Outcome;
import 'package:stockman/farm/sessions.dart';

import '../../pictures.dart';
import 'session_page_test.dart';

/// 0011 has 448 kg and its dose, 0017 only its dose. Nothing else is done.
Future<void> someDone(FarmBook book) async {
  final id = await startBoth(book);
  await weigh(book, id, '0011', 448);
  await giveDose(book, id, '0011');
  await giveDose(book, id, '0017');
}

Future<void> giveDose(FarmBook book, String session, String tag) => book.record(
  session,
  idOf(book, tag),
  const Vaccinate(),
  Dose.dataOf(book.farm.session(session)!.bottle(const Vaccinate())!),
);

/// The line of a job in the popup of an animal: 0 for weight, 1 for the vaccine.
Future<void> change(WidgetTester tester, {int line = 0}) async {
  await tester.tap(find.widgetWithText(TextButton, 'Change').at(line));
  await tester.pumpAndSettle();
}

Future<void> note(WidgetTester tester, String words) async {
  await tester.enterText(find.byType(TextField), words);
  await tester.pumpAndSettle();
}

Future<void> openHalfDone(WidgetTester tester) =>
    tester.tap(find.textContaining('Continue')).then((_) => tester.pumpAndSettle());

void main() {
  setUpAll(loadFonts);

  const weighing = Weigh(), vaccine = Vaccinate();

  Result? resultOf(WidgetTester tester, String tag, {bool dose = false}) =>
      sessionOf(tester).result(idOf(bookOf(tester), tag), dose ? vaccine : weighing);

  testWidgets('a job is skipped with a reason, and can be done after all', (tester) async {
    onPhone(tester);
    final store = await openWork(tester, fill: startBoth);
    await openHalfDone(tester);
    await openAnimal(tester, '0011');
    await tester.tap(find.bySemanticsLabel('Skip weight'));
    await tester.pumpAndSettle();
    expect(find.text('Why skip the weight for 0011?'), findsOneWidget);
    expect(canTap(tester, 'Skip weight for 0011'), isFalse, reason: 'there is no reason yet');
    await savePicture(tester, 'correct-and-finish-skip');

    await tap(tester, 'Animal absent');
    await note(tester, 'jumped the fence');
    await tap(tester, 'Skip weight for 0011');
    expect(find.text('Skipped'), findsOneWidget);
    expect(find.text('Animal absent, jumped the fence'), findsOneWidget);
    expect(saved(store, 'weigh'), 0);

    await change(tester);
    await type(tester, '448');
    await tap(tester, 'Save 448 kg for 0011');
    expect(find.text('Skipped'), findsNothing);
    expect(saved(store, 'weigh'), 1);
  });

  testWidgets('a weight that is corrected twice shows both older weights and why', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: someDone);
    await openHalfDone(tester);
    await openAnimal(tester, '0011');
    for (final (weight, reason) in [('438', 'Entered wrong'), ('441.5', 'Checked again')]) {
      await change(tester);
      await type(tester, weight);
      await tap(tester, 'Change to $weight kg for 0011');
      await tap(tester, reason);
      await tap(tester, 'Change 0011 to $weight kg');
      // With all jobs done the popup closes by itself.
      await openAnimal(tester, '0011');
    }
    expect(find.text('441.5 kg'), findsOneWidget);
    expect(find.text('Was 448 kg: Entered wrong'), findsOneWidget);
    expect(find.text('Was 438 kg: Checked again'), findsOneWidget);
    await savePicture(tester, 'correct-and-finish-changed-twice');

    final farm = bookOf(tester).farm;
    expect(farm.lastWeight(idOf(bookOf(tester), '0011'))!.data[Weigh.grams], 441500);
    final row = SessionReport.of(farm, sessionOf(tester).id).rows.first;
    expect(row.results.first.earlier, [448, 438], reason: 'the files show them too');
  });

  testWidgets('the same weight again changes nothing, and Back saves nothing', (tester) async {
    onPhone(tester);
    final store = await openWork(tester, fill: someDone);
    await openHalfDone(tester);
    await openAnimal(tester, '0011');
    await change(tester);
    expect(find.text('Was 448 kg'), findsOneWidget);
    await type(tester, '448');
    expect(canTap(tester, '448 kg is already saved'), isFalse);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Not saved for 0011'), findsNothing, reason: 'there is nothing to save');
    await openAnimal(tester, '0011');
    await change(tester);
    await type(tester, '448');
    await type(tester, '.5');
    await savePicture(tester, 'correct-and-finish-new-weight');
    await tap(tester, 'Change to 448.5 kg for 0011');
    expect(find.text('448 kg to 448.5 kg'), findsOneWidget);
    await savePicture(tester, 'correct-and-finish-why');
    await tap(tester, 'Back');
    expect(find.text('Change to 448.5 kg for 0011'), findsOneWidget, reason: 'what was typed is still there');
    expect(saved(store, 'weigh'), 1);
  });

  testWidgets('a corrected weight far from expected must be typed twice too', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: someDone);
    await openHalfDone(tester);
    await openAnimal(tester, '0011');
    await change(tester);
    await type(tester, '44.8');
    await tap(tester, 'Change to 44.8 kg for 0011');
    expect(find.textContaining('Why change'), findsNothing);
    await type(tester, '44.8');
    await tap(tester, 'Change to 44.8 kg for 0011');
    expect(find.text('Why change the weight of 0011?'), findsOneWidget);
  });

  testWidgets('a dose ticked by mistake is not given and not counted, and can be given again', (
    tester,
  ) async {
    onPhone(tester);
    await openWork(tester, fill: someDone);
    final id = idOf(bookOf(tester), '0017');
    expect(bookOf(tester).farm.animal(id)!.noSlaughterUntil, isNotNull);
    await openHalfDone(tester);
    await openAnimal(tester, '0017');
    await change(tester);
    expect(find.text('Why was the vaccine for 0017 not given?'), findsOneWidget);
    await tap(tester, 'Tapped by mistake');
    await tap(tester, 'Mark 0017 as not given');
    expect(find.text('Give to 0017'), findsOneWidget);
    expect(find.text('Tick removed: Tapped by mistake'), findsOneWidget);
    await savePicture(tester, 'correct-and-finish-not-given');

    expect(resultOf(tester, '0017', dose: true), isNull);
    expect(sessionOf(tester).toDo(id, vaccine), isTrue);
    expect(bookOf(tester).farm.animal(id)!.noSlaughterUntil, isNull);

    await tap(tester, 'Give to 0017');
    await tap(tester, 'Yes, vaccine given');
    expect(resultOf(tester, '0017', dose: true), isNotNull);
    expect(find.text('Tick removed: Tapped by mistake'), findsOneWidget, reason: 'nothing is hidden');
  });

  testWidgets('a weight of the wrong animal is removed, and one to look at later is skipped', (tester) async {
    onPhone(tester);
    await openWork(
      tester,
      fill: (book) async {
        final id = await startBoth(book);
        await weigh(book, id, '0011', 448);
        await weigh(book, id, '0017', 344);
      },
    );
    await openHalfDone(tester);
    for (final (tag, reason) in [('0011', 'Wrong animal'), ('0017', 'Needs review')]) {
      await openAnimal(tester, tag);
      await change(tester);
      await tester.tap(find.bySemanticsLabel('Remove weight'));
      await tester.pumpAndSettle();
      await tap(tester, reason);
      await tap(tester, 'Remove weight of $tag');
      expect(resultOf(tester, tag), isNull);
      if (tag == '0011') expect(find.text('Save weight'), findsOneWidget);
      if (tag == '0017') expect(find.text('344 kg removed: Needs review'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
    }
    final session = sessionOf(tester), book = bookOf(tester);
    expect(session.toDo(idOf(book, '0011'), weighing), isTrue);
    expect(session.toDo(idOf(book, '0017'), weighing), isFalse);
    expect(session.skip(idOf(book, '0017'), weighing)!.reason, 'Needs review');
  });

  testWidgets('a weight that was typed stays when another job is skipped', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: startBoth);
    await openHalfDone(tester);
    await openAnimal(tester, '0011');
    await type(tester, '448');
    await tester.tap(find.bySemanticsLabel('Skip vaccine'));
    await tester.pumpAndSettle();
    await tap(tester, 'Needs review');
    await tap(tester, 'Skip vaccine for 0011');
    expect(canTap(tester, 'Save 448 kg for 0011'), isTrue);
  });

  testWidgets('a correction that can not be saved says so, and works the second time', (tester) async {
    onPhone(tester);
    final store = await openWork(tester, fill: someDone);
    await openHalfDone(tester);
    await openAnimal(tester, '0011');
    await change(tester);
    await type(tester, '438');
    await tap(tester, 'Change to 438 kg for 0011');
    await tap(tester, 'Entered wrong');
    store.fails = true;
    await tap(tester, 'Change 0011 to 438 kg');
    expect(find.text('Why change the weight of 0011?'), findsOneWidget);
    expect(resultOf(tester, '0011')!.data[Weigh.grams], 448000);
    store.fails = false;
    await tap(tester, 'Change 0011 to 438 kg');
    expect(resultOf(tester, '0011')!.data[Weigh.grams], 438000);
  });

  testWidgets('quick taps save one correction and touch nothing behind it', (tester) async {
    onPhone(tester);
    final store = await openWork(tester, fill: someDone);
    await openHalfDone(tester);
    await openAnimal(tester, '0017');
    await change(tester);
    await tap(tester, 'Tapped by mistake');
    final place = tester.getCenter(button('Mark 0017 as not given'));
    for (var i = 0; i < 6; i++) {
      await tester.tapAt(place);
      await tester.pump(const Duration(milliseconds: 60));
    }
    await tester.pumpAndSettle();
    expect(saved(store, 'vaccinate'), 3, reason: 'two doses, and one taken back');
    expect(find.text('Give to 0017'), findsOneWidget);
  });

  testWidgets('a worker corrects too', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: someDone, profile: Profile.worker);
    await openHalfDone(tester);
    await openAnimal(tester, '0011');
    expect(find.widgetWithText(TextButton, 'Change'), findsNWidgets(2));
  });

  for (final (width, height, letters) in [(320.0, 568.0, 1.0), (360.0, 640.0, 1.3)]) {
    testWidgets('everything fits at $width with letters $letters', (tester) async {
      onPhone(tester, width: width, height: height, text: letters);
      await openWork(tester, fill: someDone);
      await openHalfDone(tester);
      await openAnimal(tester, '0011');
      await change(tester);
      await type(tester, '438.5');
      await tap(tester, 'Change to 438.5 kg for 0011');
      await tap(tester, 'Entered wrong');
      await tap(tester, 'Change 0011 to 438.5 kg');
      await openAnimal(tester, '0011');
      await change(tester, line: 1);
      await tap(tester, 'Tapped by mistake');
      await tap(tester, 'Mark 0011 as not given');
      expect(find.text('Was 448 kg: Entered wrong'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
