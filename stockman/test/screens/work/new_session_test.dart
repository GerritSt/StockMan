import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/screens/look/ear_tag.dart';
import 'package:stockman/screens/work/new_session.dart';

import '../../pictures.dart';
import 'session_page_test.dart';

void main() {
  setUpAll(loadFonts);

  for (final profile in [Profile.farmer, Profile.worker]) {
    testWidgets('a ${profile.name} starts a session on one page', (tester) async {
      onPhone(tester);
      final store = await openWork(
        tester,
        profile: profile,
        fill: (book) async {
          await startBoth(book);
          await book.finishSession(book.farm.sessions.first.id, reason: 'Another day');
        },
      );
      await tap(tester, 'Start new session');
      expect(canTap(tester, 'Choose the cattle'), isFalse);
      await tap(tester, 'Group 2');
      expect(canTap(tester, 'Choose the jobs'), isFalse);
      await tap(tester, 'Weigh');
      expect(canTap(tester, 'Start with 5 cattle'), isTrue);
      await tap(tester, 'Vaccinate');
      expect(canTap(tester, 'Choose the vaccine bottle'), isFalse);

      await tap(tester, 'Choose the bottle');
      await tap(tester, 'Sample Vaccine');
      expect(canTap(tester, 'Compare the bottle'), isFalse);
      await tap(tester, 'It matches the bottle');
      await tap(tester, 'Use this bottle');
      expect(find.text('Sample Vaccine, batch 007'), findsOneWidget);
      expect(find.byTooltip('Close'), findsNothing);

      // Two quick taps start one session.
      final start = tester.getCenter(button('Start with 5 cattle'));
      await tester.tapAt(start);
      await tester.tapAt(start);
      await tester.pumpAndSettle();
      expect(
        store.own.where((record) => record.kind == 'session-started' && record.on.text == '2027-01-04'),
        hasLength(2),
      );
      expect(find.text('0 of 5 done', findRichText: true), findsOneWidget);
      expect(find.byType(EarTag), findsNWidgets(5));

      // Back goes to Work, not to the page that is done.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(button('Continue Group 2, 0 of 5 done'), findsOneWidget);
    });
  }

  testWidgets('All cattle ticks every group and the cattle without one', (tester) async {
    onPhone(tester);
    await openWork(
      tester,
      fill: (book) async {
        await book.addCattle([const NewAnimal(tag: '900', colour: 'blue', kind: 'cow')]);
        await book.addGroup('3');
      },
    );
    await tap(tester, 'Start new session');
    expect(find.text('Group 3'), findsNothing, reason: 'it has no cattle');
    await tap(tester, 'All cattle');
    await tap(tester, 'Weigh');
    expect(button('Start with 7 cattle'), findsOneWidget);
    await tap(tester, 'None');
    expect(canTap(tester, 'Choose the cattle'), isFalse);
    await tap(tester, 'No group yet');
    await tap(tester, 'Start with 1 animal');
    expect(find.text('Cattle without a group'), findsOneWidget);
    expect(find.byType(EarTag), findsOneWidget);
  });

  testWidgets('a group page can open it with that group ticked', (tester) async {
    onPhone(tester);
    await openWork(tester);
    final page = tester.element(find.byType(Scaffold).last);
    openNewSession(page, groupId: bookOf(tester).farm.groups[1].id);
    await tester.pumpAndSettle();
    await tap(tester, 'Weigh');
    expect(button('Start with 5 cattle'), findsOneWidget);
  });

  testWidgets('a session that could not be saved can be started again', (tester) async {
    onPhone(tester);
    final store = await openWork(tester);
    await tap(tester, 'Start new session');
    await tap(tester, 'Group 2');
    await tap(tester, 'Weigh');
    store.fails = true;
    await tap(tester, 'Start with 5 cattle');
    expect(find.text('Not saved. Try again.'), findsOneWidget);
    store.fails = false;
    await tap(tester, 'Start with 5 cattle');
    expect(find.text('0 of 5 done', findRichText: true), findsOneWidget);
  });

  for (final (width, height, text, name) in [(360.0, 780.0, 1.0, ''), (320.0, 600.0, 1.3, '-small')]) {
    testWidgets('pictures at $width wide with text $text times', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      await openWork(tester);
      await tap(tester, 'Start new session');
      await tap(tester, 'Group 2');
      await tap(tester, 'Weigh');
      await tap(tester, 'Vaccinate');
      await tester.drag(find.byType(ListView), const Offset(0, 900));
      await savePicture(tester, 'group-session-start$name');
    });
  }
}
