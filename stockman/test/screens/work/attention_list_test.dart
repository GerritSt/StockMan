import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/attention.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/treatment.dart';
import 'package:stockman/farm/whole_group.dart';
import 'package:stockman/screens/look/look.dart';
import 'package:stockman/screens/look/page_bar.dart';
import 'package:stockman/screens/work/attention_list.dart';

import '../../pictures.dart';
import '../farm/open_farm.dart';
import '../start/open_app.dart' show phones, scrollTo, tap;
import 'session_page_test.dart' show idOf, openWork;

void main() {
  setUpAll(loadFonts);

  /// One of each that can wait, and a reminder for next week that does not wait yet.
  Future<void> everything(FarmBook book) async {
    final [one, two] = [for (final group in book.farm.groups) group.id];
    await book.treat(idOf(book, '0011'), problem: 'Lame', checkAfter: 0);
    await book.markMissing([idOf(book, '17')]);
    await book.remind(idOf(book, '0017'), 'Call the vet about her udder', on: book.today);
    await book.remind(idOf(book, '44'), 'Weigh again', on: book.today.plus(7));
    await book.countGroup(one, 3);
    await book.countGroup(two, 3);
  }

  int onTheBar(WidgetTester tester) => int.parse(
    tester
        .widget<Text>(
          find.descendant(of: find.byType(PageBar).last, matching: find.textContaining(RegExp(r'^\d+$'))),
        )
        .data!,
  );

  for (final (width, height, text) in phones) {
    testWidgets('the first five, and then all under their headings, $width by $height with letters $text', (
      tester,
    ) async {
      onPhone(tester, width: width, height: height, text: text);
      await openWork(tester, fill: everything);
      final farm = bookOf(tester).farm, waiting = farm.attention(bookOf(tester).today);
      expect(waiting, hasLength(5));
      // The sample farm has two or three small jobs to try as well.
      final all = onTheBar(tester);
      expect(all, greaterThan(5));
      await scrollTo(tester, 'Show all $all');
      if (width == 360 && text == 1) await savePicture(tester, 'dip-count-attention-work');
      await tap(tester, 'Show all $all');
      if (width == 360 && text == 1) await savePicture(tester, 'dip-count-attention-all');

      final list = find.byType(ListView).last;
      final headings = <String>{}, rows = <String>{};
      for (var i = 0; i < 12; i++) {
        for (final one in tester.widgetList<PartHeading>(find.byType(PartHeading))) {
          headings.add('${one.title} ${one.number}');
        }
        for (final one in tester.widgetList<ListTile>(
          find.descendant(of: list, matching: find.byType(ListTile)),
        )) {
          rows.add('${(one.title! as Text).data}, ${(one.subtitle! as Text).data}');
        }
        await tester.drag(list, const Offset(0, -200));
        await tester.pump();
      }
      expect(rows, hasLength(all), reason: 'the number on the button is the length of the list');
      expect(headings, containsAll(['To check 1', 'Missing 1', 'Reminders 1', 'Groups 2']));
      expect(
        rows,
        containsAll([
          'Lame, Check today',
          'Missing, Since today',
          'Call the vet about her udder, Reminder, today',
          'Group 1 has 2 too many, Counted today',
          'Group 2 is 1 short, Counted today',
        ]),
      );
      expect(rows, isNot(contains(startsWith('Weigh again'))));
    });
  }

  testWidgets('a row only opens the animal or the group', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: everything);
    final store = storeOf(tester), before = store.own.length;
    await tap(tester, 'Lame');
    expect(find.byTooltip('Close'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tap(tester, 'Show all ${onTheBar(tester)}');
    await tap(tester, 'Group 2 is 1 short');
    expect(find.text('3 counted today, 1 short'), findsOneWidget);
    expect(store.own, hasLength(before));
  });

  testWidgets('a worker has no list and no number on the button', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: everything, profile: Profile.worker);
    expect(find.byType(AttentionList), findsNothing);
    expect(find.descendant(of: find.byType(PageBar), matching: find.text('5')), findsNothing);
    expect(tester.widgetList<Badge>(find.byType(Badge)).every((badge) => !badge.isLabelVisible), isTrue);
  });
}
