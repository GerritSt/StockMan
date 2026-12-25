import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/screens/together/what_changed.dart';
import 'package:stockman/screens/work/attention_list.dart';
import 'package:stockman/screens/work/work_done_row.dart';

import '../../pictures.dart';
import '../../stand_ins.dart';
import '../start/open_app.dart';
import 'session_page_test.dart' hide tap;

void main() {
  setUpAll(loadFonts);

  testWidgets('Work starts a session, or goes on with the open one', (tester) async {
    onPhone(tester);
    await openWork(tester);
    expect(button('Start new session'), findsOneWidget);
    // On top of the page, and without news it takes no room.
    expect(find.byType(WhatChanged, skipOffstage: false), findsWidgets);
    expect(find.byType(AttentionList), findsOneWidget);

    await openWork(tester, fill: startBoth);
    expect(button('Continue Group 2, 0 of 5 done'), findsOneWidget);
    expect(button('Start new session'), findsNothing);
  });

  for (final (width, text) in [(360.0, 1.0), (320.0, 1.3)]) {
    testWidgets('Done has the last three things, and the rest one tap away, at $width with letters $text', (
      tester,
    ) async {
      onPhone(tester, width: width, text: text);
      await openStockMan(tester, files: MemoryFiles(), account: await anna());
      await tap(tester, 'Try a sample farm');
      final book = openFarm(tester), two = book.farm.groups[1].id;
      await book.moveGroup(two, camp: book.farm.camps.first);
      await tap(tester, 'Work');
      await scrollTo(tester, 'All earlier work');
      expect(find.text('Group 2 moved to Dam'), findsOneWidget);
      expect(find.text('5 cattle, from Valley'), findsOneWidget);
      expect(find.textContaining('Anna, '), findsOneWidget);
      if (text == 1) expect(find.byType(WorkDoneRow), findsNWidgets(3));
      if (text == 1) await savePicture(tester, 'work-done');

      await tap(tester, 'All earlier work');
      expect(find.text('Earlier work'), findsOneWidget);
      if (text == 1) await savePicture(tester, 'work-earlier');
      await scrollTo(tester, '100 cattle added');
      expect(find.byType(WorkDoneRow), findsWidgets);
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
    await tester.scrollUntilVisible(
      find.text('Group 2, weigh'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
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
