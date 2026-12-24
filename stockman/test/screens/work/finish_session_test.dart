import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/vaccinate.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/screens/look/ear_tag.dart';

import '../../pictures.dart';
import 'correct_test.dart';
import 'session_page_test.dart';

/// Everything is done for all five cattle.
Future<void> allDone(FarmBook book) async {
  final id = await startBoth(book);
  for (final (tag, kg) in [('0011', 448), ('0017', 348), ('17', 309), ('44', 391), ('N-02', 370)]) {
    await weigh(book, id, tag, kg);
    await giveDose(book, id, tag);
  }
}

Future<void> openMenu(WidgetTester tester) async {
  await tester.tap(find.byTooltip('More'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadFonts);

  testWidgets('finishing names what is left and skips it with one reason', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: someDone);
    await openHalfDone(tester);
    await tap(tester, 'Finish session');
    expect(find.text('1 done, 4 not done', findRichText: true), findsOneWidget);
    expect(find.text('2 done, 3 not done', findRichText: true), findsOneWidget);
    expect(find.text('Skip the 7 jobs not done'), findsOneWidget);
    expect(canTap(tester, 'Choose a reason to skip'), isFalse);
    await savePicture(tester, 'correct-and-finish-check');

    await tap(tester, 'Animal absent');
    await tap(tester, 'Skip 7 and finish');
    expect(find.text('Session finished'), findsOneWidget);
    expect(find.text('1 done, 4 skipped', findRichText: true), findsOneWidget);
    expect(find.text('2 done, 3 skipped', findRichText: true), findsOneWidget);
    expect(find.text('Skipped'), findsOneWidget);
    expect(find.text('Excel'), findsOneWidget);
    await savePicture(tester, 'correct-and-finish-finished');

    final session = sessionOf(tester), id = idOf(bookOf(tester), '44');
    expect(session.open, isFalse);
    expect(session.skip(id, const Weigh())!.reason, 'Animal absent');

    // A tag here opens the animal, to look at.
    await openAnimal(tester, '44');
    expect(find.text('Animal absent'), findsNWidgets(2));
    expect(find.widgetWithText(TextButton, 'Change'), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tap(tester, 'Done');
    expect(find.textContaining('Continue'), findsNothing);
    expect(find.text('Work'), findsWidgets);
  });

  testWidgets('with everything done no reason is asked, and changes are named', (tester) async {
    onPhone(tester);
    await openWork(
      tester,
      fill: (book) async {
        await allDone(book);
        final session = book.farm.sessions.first.id;
        await book.correct(session, idOf(book, '0011'), const Weigh(), {
          Weigh.grams: 438000,
        }, reason: 'Entered wrong');
        await book.takeBack(session, idOf(book, '17'), const Vaccinate(), reason: 'Tapped by mistake');
        await giveDose(book, session, '17');
      },
    );
    await openHalfDone(tester);
    await tap(tester, 'Finish session');
    expect(find.text('5 done', findRichText: true), findsNWidgets(2));
    expect(find.textContaining('Skip'), findsNothing);
    expect(find.text('448 kg to 438 kg\nEntered wrong'), findsOneWidget);
    expect(find.text('Vaccine not given\nTapped by mistake'), findsOneWidget);
    await savePicture(tester, 'correct-and-finish-check-changed');
    await tester.tap(button('Finish session'));
    await tester.pumpAndSettle();
    expect(find.text('Session finished'), findsOneWidget);
    expect(find.text('448 kg to 438 kg\nEntered wrong'), findsOneWidget);
  });

  testWidgets('a tag under Check and finish opens that animal', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: someDone);
    await openHalfDone(tester);
    await tap(tester, 'Finish session');
    await tester.tap(find.byWidgetPredicate((one) => one is EarTag && one.tag == '44').last);
    await tester.pumpAndSettle();
    expect(find.text('Check and finish'), findsNothing);
    expect(find.text('Bonsmara steer'), findsOneWidget);
    expect(find.text('Save weight'), findsOneWidget);
    expect(sessionOf(tester).open, isTrue);
  });

  testWidgets('with many cattle left the sheet shows ten tags and leads to the rest', (tester) async {
    onPhone(tester);
    await openWork(
      tester,
      fill: (book) async {
        await book.addCattle([
          for (var tag = 300; tag < 310; tag++)
            NewAnimal(tag: '$tag', colour: 'white', kind: 'cow', group: book.farm.groups[1].id),
        ]);
        await startBoth(book);
      },
    );
    await openHalfDone(tester);
    await tap(tester, 'Finish session');
    await tap(tester, '5 more');
    expect(find.text('Check and finish'), findsNothing);
    expect(find.text('To do 15'), findsOneWidget);
    expect(tester.widget<Text>(find.text('To do 15')).style!.fontWeight, FontWeight.w500);
  });

  testWidgets('finishing that can not be saved says so and keeps the reason', (tester) async {
    onPhone(tester);
    final store = await openWork(tester, fill: someDone);
    await openHalfDone(tester);
    await tap(tester, 'Finish session');
    await note(tester, 'Rain');
    store.fails = true;
    await tap(tester, 'Skip 7 and finish');
    expect(find.text('Not saved. Try again.'), findsOneWidget);
    expect(sessionOf(tester).open, isTrue);
    store.fails = false;
    final place = tester.getCenter(button('Skip 7 and finish'));
    await tester.tapAt(place);
    await tester.tapAt(place);
    await tester.pumpAndSettle();
    expect(find.text('Session finished'), findsOneWidget);
    expect(store.own.where((record) => record.kind == 'session-finished'), hasLength(2));
    expect(store.own.last.reason, 'Rain');
  });

  testWidgets('a session is thrown away with a reason and its results no longer count', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: someDone);
    await openHalfDone(tester);
    final id = idOf(bookOf(tester), '0011'), session = sessionOf(tester).id;
    await openMenu(tester);
    expect(find.text('Export without finishing'), findsOneWidget);
    expect(find.text('Excel'), findsOneWidget);
    await savePicture(tester, 'correct-and-finish-menu');
    await tap(tester, 'Discard session');
    expect(find.text('3 results will not count any more. They stay in the history.'), findsOneWidget);
    await savePicture(tester, 'correct-and-finish-discard');
    await tap(tester, 'Keep the session');
    expect(sessionOf(tester).open, isTrue);

    await openMenu(tester);
    await tap(tester, 'Discard session');
    await tap(tester, 'Started by mistake');
    await tap(tester, 'Discard session');
    expect(find.text('Finish session'), findsNothing);
    expect(find.textContaining('Continue'), findsNothing);
    final farm = bookOf(tester).farm;
    expect(farm.session(session)!.discarded, isTrue);
    expect(farm.lastWeight(id)!.data[Weigh.grams], 438000, reason: 'the weight of November counts again');
    expect(farm.animal(id)!.noSlaughterUntil, isNull);
    expect(farm.history(id).where((record) => record.session == session), hasLength(2));
  });

  for (final profile in [Profile.farmer, Profile.worker]) {
    testWidgets('a ${profile.name} adds an unknown tag, records it and finishes', (tester) async {
      onPhone(tester);
      await openWork(tester, fill: startBoth, profile: profile);
      await openHalfDone(tester);
      await tester.tap(find.byTooltip('Find a tag number').hitTestable());
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '0011');
      await tester.pumpAndSettle();
      expect(find.textContaining('as a new animal'), findsNothing);
      await tester.enterText(find.byType(TextField), '0460');
      await tester.pumpAndSettle();
      expect(find.text('0460 is not in this session'), findsOneWidget);
      if (profile == Profile.farmer) await savePicture(tester, 'correct-and-finish-unknown-tag');
      await tap(tester, 'Add 0460 as a new animal');
      await tap(tester, 'Add 0460 and record');
      expect(find.text('2 jobs to do'), findsOneWidget);
      await type(tester, '300');
      await tap(tester, 'Save 300 kg for 0460');
      final session = sessionOf(tester);
      expect(session.animals, hasLength(6));
      expect(session.result(idOf(bookOf(tester), '0460'), const Weigh())!.data, {Weigh.grams: 300000});
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('All 6'), findsOneWidget);
      await tap(tester, 'Finish session');
      await tap(tester, 'Needs review');
      await tap(tester, 'Skip 11 and finish');
      expect(find.text('Session finished'), findsOneWidget);
    });
  }

  testWidgets('the bar opens the last animal again and says what was skipped', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: startBoth);
    await openHalfDone(tester);
    await openAnimal(tester, '0011');
    await type(tester, '448');
    await tap(tester, 'Save 448 kg for 0011');
    await tester.tap(find.bySemanticsLabel('Skip vaccine'));
    await tester.pumpAndSettle();
    await tap(tester, 'Needs review');
    await tap(tester, 'Skip vaccine for 0011');
    expect(find.text('0011 1 done, 1 skipped', findRichText: true), findsOneWidget);
    await savePicture(tester, 'correct-and-finish-bar');
    await tap(tester, 'Change');
    expect(find.text('Bonsmara cow'), findsOneWidget);
  });

  for (final (width, height) in [(320.0, 568.0), (360.0, 640.0)]) {
    testWidgets('everything fits at $width wide with text 1.3 times', (tester) async {
      onPhone(tester, width: width, height: height, text: 1.3);
      await openWork(
        tester,
        fill: (book) async {
          await someDone(book);
          final session = book.farm.sessions.first.id;
          await book.takeBack(session, idOf(book, '0017'), const Vaccinate(), reason: 'Tapped by mistake');
        },
      );
      await openHalfDone(tester);
      await openMenu(tester);
      await tap(tester, 'Discard session');
      await tap(tester, 'Keep the session');
      await tap(tester, 'Finish session');
      await savePicture(tester, 'correct-and-finish-check-${width.round()}');
      await tap(tester, 'Animal absent');
      await tap(tester, 'Skip 8 and finish');
      expect(find.text('Session finished'), findsOneWidget);
      await savePicture(tester, 'correct-and-finish-finished-${width.round()}');
      expect(tester.takeException(), isNull);
    });
  }
}
