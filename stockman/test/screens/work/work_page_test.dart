import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/screens/together/question_cards.dart';
import 'package:stockman/screens/together/what_changed.dart';

import '../../pictures.dart';
import 'session_page_test.dart';

void main() {
  setUpAll(loadFonts);

  for (final profile in [Profile.farmer, Profile.worker]) {
    testWidgets('Work of a ${profile.name} starts a session, or goes on with the open one', (tester) async {
      onPhone(tester);
      await openWork(tester, profile: profile);
      expect(button('Start new session'), findsOneWidget);
      // On top of the page, and without news it takes no room.
      expect(find.byType(WhatChanged, skipOffstage: false), findsOneWidget);
      expect(find.byType(QuestionCards), findsOneWidget);

      await openWork(tester, profile: profile, fill: startBoth);
      expect(button('Continue Group 2, 0 of 5 done'), findsOneWidget);
      expect(button('Start new session'), findsNothing);
    });
  }

  testWidgets('an animal counts as done when all its jobs are', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: (book) async => weigh(book, await startBoth(book), '0011', 448));
    expect(button('Continue Group 2, 0 of 5 done'), findsOneWidget);
  });

  testWidgets('a session of someone else is not mine to continue', (tester) async {
    onPhone(tester);
    await openWork(
      tester,
      fill: (book) async {
        final id = await startBoth(book);
        await book.save(
          Act.recordWork,
          (_) => Entry('session-taken-over', session: id, changes: [Change(id, What.recorder, 'ben')]),
        );
      },
    );
    expect(find.textContaining('Continue'), findsNothing);
    expect(button('Start new session'), findsOneWidget);
  });

  testWidgets('a finished session opens to look at, with its files', (tester) async {
    onPhone(tester);
    await openWork(tester);
    expect(find.text('Group 2, weigh'), findsOneWidget);
    await tap(tester, 'Group 2, weigh');
    expect(find.text('438'), findsOneWidget);
    expect(find.text('Finish session'), findsNothing);
    expect(find.text('Excel'), findsOneWidget);
    await openAnimal(tester, '44');
    expect(find.text('Skipped'), findsOneWidget);
    expect(find.text('Later'), findsOneWidget);
    expect(find.byIcon(Icons.backspace_outlined), findsNothing);
  });
}
