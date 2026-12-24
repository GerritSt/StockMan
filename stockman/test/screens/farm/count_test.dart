import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/attention.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/people.dart';

import '../../pictures.dart';
import '../start/open_app.dart' show mainButton, phones, scrollTo, tap, type;
import '../work/session_page_test.dart' show idOf, openWork;
import 'open_farm.dart';

/// Group 1 has only 204. Group 2 has 0011, 0017, 17, 44 and N-02.
void main() {
  setUpAll(loadFonts);

  Group group(WidgetTester tester, String name) =>
      bookOf(tester).farm.groups.singleWhere((group) => group.name == name);

  Animal animal(WidgetTester tester, String tag) {
    final book = bookOf(tester);
    return book.farm.animal(idOf(book, tag))!;
  }

  Future<void> count(WidgetTester tester, String name, int cattle) async {
    await tap(tester, 'Count');
    await tap(tester, 'Group $name');
    await type(tester, 'Cattle counted', '$cattle');
    await tap(tester, 'Save $cattle for Group $name');
  }

  testWidgets('each tap counts one, and the expected number shows only after saving', (tester) async {
    onPhone(tester);
    await openWork(tester);
    await tap(tester, 'Count');
    expect(mainButton(tester), ('Choose the group', false));
    await tap(tester, 'Group 2');
    expect(mainButton(tester), ('Count the cattle', false));
    for (var i = 0; i < 6; i++) {
      await tester.tap(find.text('Tap once for each animal'));
    }
    await tester.pump();
    await tap(tester, 'Take one off');
    expect(find.textContaining('5 cattle'), findsNothing);
    expect(mainButton(tester), ('Save 5 for Group 2', true));
    await savePicture(tester, 'dip-count-attention-count');
    await tap(tester, 'Save 5 for Group 2');
    expect(find.text('All 5 are there'), findsOneWidget);
    await savePicture(tester, 'dip-count-attention-count-right');
    await tap(tester, 'Done');
    expect(find.text('Count saved for Group 2'), findsOneWidget);
    expect(bookOf(tester).farm.countOf(group(tester, '2').id), isNull);
    expect(find.text('Group 2 counted'), findsOneWidget);
  });

  for (final (width, height, letters) in phones) {
    testWidgets('a short count finds who is missing, $width by $height with letters $letters', (
      tester,
    ) async {
      onPhone(tester, width: width, height: height, text: letters);
      final normal = width == 360 && letters == 1;
      await openWork(tester);
      await count(tester, '2', 3);
      expect(find.text('2 short'), findsOneWidget);
      expect(find.text('3 counted, 5 on the list for Group 2'), findsOneWidget);
      if (normal) await savePicture(tester, 'dip-count-attention-short');
      if (width == 320 && letters == 1.3) await savePicture(tester, 'dip-count-attention-short-small');
      expect(group(tester, '2').cattle, hasLength(5), reason: 'a count changes no herd');

      await tap(tester, 'Find who is missing');
      expect(mainButton(tester), ('Tick the cattle you see', false));
      expect(find.textContaining('Tick these'), findsNothing);
      for (final tag in ['0011', '0017', '44']) {
        await tapOn(tester, find.text(tag));
      }
      await tap(tester, 'Mark 2 cattle as missing');
      expect(find.text('Mark 2 cattle as missing?'), findsOneWidget);
      if (normal) await savePicture(tester, 'dip-count-attention-missing');
      expect(animal(tester, '17').isMissing, isFalse, reason: 'only after a yes');
      await tap(tester, 'Yes, missing');
      expect(find.text('2 cattle marked missing'), findsOneWidget);
      expect(find.text('Count a group'), findsNothing);
      expect((animal(tester, '17').isMissing, animal(tester, 'N-02').isMissing), (true, true));
      expect(group(tester, '2').cattle, hasLength(5), reason: 'they stay in their group');
      expect(bookOf(tester).farm.countOf(group(tester, '2').id), isNull);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(animal(tester, '17').isMissing, isFalse);
      expect(bookOf(tester).farm.countOf(group(tester, '2').id), isNotNull);
    });
  }

  testWidgets('a wrong count waits on the group page and the Work page until everyone is ticked', (
    tester,
  ) async {
    onPhone(tester);
    await openWork(tester);
    await count(tester, '2', 4);
    await tap(tester, 'Leave it for now');
    await scrollTo(tester, 'Group 2 is 1 short');
    await tap(tester, 'Group 2 is 1 short');
    expect(find.text('4 counted today, 1 short'), findsOneWidget);
    await savePicture(tester, 'dip-count-attention-group');
    await tap(tester, 'Find who');
    for (final tag in ['0011', '0017', '17', '44', 'N-02']) {
      await tapOn(tester, find.text(tag));
    }
    final store = storeOf(tester), before = store.own.length;
    store.fails = true;
    await tap(tester, 'All are there');
    await tap(tester, 'Save that all are there');
    expect(find.text('Not saved. Try again.'), findsOneWidget);
    await tester.tapAt(const Offset(180, 20));
    await tester.pumpAndSettle();
    store.fails = false;
    // The ticks are still there. Two quick taps save once.
    await tester.tap(find.text('All are there'));
    await tester.tap(find.text('All are there'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(store.own, hasLength(before + 1));
    expect(find.text('All of Group 2 are there'), findsOneWidget);
    expect(find.text('4 counted today, 1 short'), findsNothing);
  });

  testWidgets('one too many is put in the group where it was counted', (tester) async {
    onPhone(tester);
    await openWork(tester);
    await count(tester, '1', 2);
    expect(find.text('1 too many'), findsOneWidget);
    await tap(tester, 'Find who does not belong');
    expect(find.text('204'), findsNothing, reason: 'it belongs here');
    await tapOn(tester, find.text('17'));
    await tap(tester, 'Choose 1 animal');
    expect(find.text('Put 17 in Group 1?'), findsOneWidget);
    await tap(tester, 'Put in Group 1');
    expect(find.text('17 put in Group 1'), findsOneWidget);
    expect(animal(tester, '17').group, group(tester, '1').id);
    expect(bookOf(tester).farm.countOf(group(tester, '1').id), isNull);
  });

  testWidgets('a missing animal that came back is found', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: (book) => book.markMissing([idOf(book, '17')]));
    await count(tester, '2', 5);
    expect(find.text('5 counted, 4 on the list for Group 2'), findsOneWidget);
    expect(find.text('1 animal already marked missing'), findsOneWidget);
    await tap(tester, 'Find who does not belong');
    await tapOn(tester, find.text('17'));
    await tap(tester, 'Choose 1 animal');
    expect(find.textContaining('1 animal was missing and will be found.'), findsOneWidget);
    await tap(tester, 'Put in Group 2');
    expect(animal(tester, '17').isMissing, isFalse);
    expect(bookOf(tester).farm.attention(bookOf(tester).today), isEmpty);
  });

  testWidgets('counting again starts at nothing, and a right count solves the wrong one', (tester) async {
    onPhone(tester);
    await openWork(tester);
    await count(tester, '2', 4);
    await tap(tester, 'Count again');
    expect(mainButton(tester), ('Count the cattle', false));
    await type(tester, 'Cattle counted', '5');
    await tap(tester, 'Save 5 for Group 2');
    await tap(tester, 'Done');
    expect(bookOf(tester).farm.countOf(group(tester, '2').id), isNull);
  });

  testWidgets('a count that could not be saved stays on the page, and going back asks first', (tester) async {
    onPhone(tester);
    await openWork(tester);
    storeOf(tester).fails = true;
    await count(tester, '2', 4);
    expect(find.text('Not saved. Try again.'), findsOneWidget);
    expect(mainButton(tester), ('Save 4 for Group 2', true));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('The count is not saved'), findsOneWidget);
    await tap(tester, 'Close without saving');
    expect(find.text('Count a group'), findsNothing);
  });

  testWidgets('a worker can say who is missing, but not put an animal in another group', (tester) async {
    onPhone(tester);
    await openWork(tester, profile: Profile.worker);
    await count(tester, '1', 2);
    expect(find.text('1 too many'), findsOneWidget);
    expect(find.text('Find who does not belong'), findsNothing);
    await tap(tester, 'Leave it for now');
    await count(tester, '2', 4);
    expect(find.text('Find who is missing'), findsOneWidget);
  });

  testWidgets('a farm without groups makes one right there', (tester) async {
    onPhone(tester);
    await openWork(
      tester,
      fill: (book) async {
        final cattle = [for (final animal in book.farm.cattle) animal.id];
        await book.sortInto(null, cattle);
        for (final group in [...book.farm.groups]) {
          await book.removeGroup(group.id);
        }
      },
    );
    await tap(tester, 'Count');
    expect(find.text('No groups yet'), findsOneWidget);
    await tap(tester, 'New group');
    await tap(tester, 'Make Group 1');
    expect(mainButton(tester), ('Count the cattle', false));
  });
}
