import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/screens/look/look.dart';
import 'package:stockman/screens/look/page_bar.dart';

import '../../pictures.dart';
import '../app_test.dart' show button, designFarm, goTo, joinAsWorker, openApp;
import 'open_farm.dart';

void main() {
  setUpAll(loadFonts);
  late FarmBook book;

  Future<void> openGroup(
    WidgetTester tester,
    String name, {
    double width = 360,
    double text = 1,
    Future<void> Function(FarmBook book)? also,
  }) async {
    onPhone(tester, width: width, height: width == 320 ? 600 : 780, text: text);
    await openApp(
      tester,
      fill: (one) async {
        await designFarm(one);
        await also?.call(one);
      },
    );
    book = bookOf(tester);
    await tapOn(tester, find.text(name));
  }

  testWidgets('after a new name and a move, the cattle show both', (tester) async {
    await openGroup(tester, 'Group 2');
    await tapOn(tester, find.text('Rename'));
    expect(tester.widget<FilledButton>(button('Type another name')).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'Group 3');
    await tester.pump();
    expect(button('Group 3 is already a group'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Weaners');
    await tester.pump();
    await tapOn(tester, button('Call it Weaners'));
    expect(find.text('Group 2 is now Weaners'), findsWidgets);

    await tapOn(tester, find.text('Move'));
    await tapOn(tester, find.text('River').last);
    await tapOn(tester, button('Move Weaners to River'));
    expect(find.text('Weaners moved to River'), findsWidgets);
    expect(find.text('From Valley'), findsOneWidget);
    expect(find.text('Group 2 made'), findsOneWidget, reason: 'the history keeps the old name');

    await tapOn(tester, find.byTooltip('Back'));
    expect(find.text('Weaners'), findsOneWidget);
    await goTo(tester, 'Herd');
    final row = find.ancestor(of: find.text('0011'), matching: find.byType(InkWell));
    expect(find.descendant(of: row, matching: find.text('Weaners')), findsOneWidget);
    expect(find.descendant(of: row, matching: find.text('River')), findsOneWidget);
  });

  testWidgets('shows its cattle, and what was done with it', (tester) async {
    await openGroup(
      tester,
      'Group 2',
      also: (book) async {
        final two = book.farm.groups[1];
        final id = await book.startSession(groups: [two.id], jobs: [const Weigh()]);
        await book.record(id, two.cattle.first.id, const Weigh(), {Weigh.grams: 285000});
        await book.moveGroup(two.id, camp: await book.addCamp('Dam'));
      },
    );
    expect(find.text('Group 2 moved to Dam'), findsOneWidget);
    expect(find.text('Group 2, weigh'), findsOneWidget);
    expect(find.text('since today'), findsOneWidget);
    await savePicture(tester, 'groups-and-camps-group');

    // First go on with the session that is open, the same as on Work.
    expect(find.text('Session'), findsNothing);

    await tapOn(tester, find.text('See the cattle'));
    expect(find.text('0011'), findsOneWidget);
    expect(find.text('0014'), findsNothing, reason: 'that one is in Group 1');
  });

  testWidgets('Farm, Work and Herd stay at the bottom, and a tap opens that page', (tester) async {
    bool standsOut(String page) => tester
        .widget<Semantics>(
          find
              .ancestor(
                of: find.descendant(of: find.byType(PageBar), matching: find.text(page)),
                matching: find.byWidgetPredicate(
                  (one) => one is Semantics && one.properties.selected != null,
                ),
              )
              .first,
        )
        .properties
        .selected!;

    await openGroup(tester, 'Group 2');
    expect(standsOut('Farm'), isTrue);
    await tapOn(tester, find.text('See the cattle'));
    expect(standsOut('Herd'), isTrue, reason: 'this is a part of the herd list');

    // Straight to that page, not to what was open on top of it.
    await goTo(tester, 'Work');
    expect(find.byTooltip('Back'), findsNothing);
    expect(standsOut('Work'), isTrue);
    await goTo(tester, 'Farm');
    expect(find.text('See the cattle'), findsNothing);
    expect(find.text('Group 2'), findsOneWidget);

    // A group made from the herd lies on top of the herd.
    await goTo(tester, 'Herd');
    await tapOn(tester, find.byTooltip('Groups and camps'));
    await tapOn(tester, find.text('New group'));
    await tapOn(tester, button('Make Group 7'));
    await tapOn(tester, find.text('Later'));
    expect(find.text('Group 7'), findsOneWidget);
    expect(standsOut('Herd'), isTrue);
    await goTo(tester, 'Herd');
    expect(find.text('78 cattle'), findsOneWidget);
  });

  testWidgets('Back on the phone goes one page back, and never to a page the bar closed', (tester) async {
    Future<bool> phoneBack() async {
      final stays = await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      return stays;
    }

    await openGroup(tester, 'Group 2');
    await tapOn(tester, find.text('See the cattle'));
    expect(await phoneBack(), isTrue);
    expect(find.text('See the cattle'), findsOneWidget);

    await goTo(tester, 'Herd');
    expect(find.text('78 cattle'), findsOneWidget);
    expect(await phoneBack(), isFalse, reason: 'nothing lies on top, so the phone leaves the app');
    expect(find.text('See the cattle'), findsNothing);
  });

  testWidgets('a session starts with the cattle of this group', (tester) async {
    await openGroup(tester, 'Group 2');
    final two = book.farm.groups[1];
    await tapOn(tester, find.text('Session'));
    await tapOn(tester, find.text('Weigh'));
    await tapOn(tester, button('Start with ${two.cattle.length} cattle'));
    expect(book.farm.sessions.single.animals, unorderedEquals(two.cattle.map((animal) => animal.id)));
  });

  testWidgets('cattle from the rest of the herd are ticked into it', (tester) async {
    await openGroup(tester, 'Group 2');
    final before = book.farm.groups[1].cattle.length;
    final eight = book.farm.cattle.singleWhere((animal) => animal.tag == '0008').id;
    await tapOn(tester, find.text('Add cattle'));
    await savePicture(tester, 'groups-and-camps-add-cattle');
    await tapOn(tester, find.text('Tick them in the list'));
    expect(find.text('0011'), findsNothing, reason: 'it is in Group 2 already');
    expect(tester.widget<FilledButton>(button('Tick the cattle')).onPressed, isNull);
    await tapOn(tester, find.text('0008'));
    await tapOn(tester, find.text('0014'));
    await tapOn(tester, button('Put 2 cattle in Group 2'));

    // Not yet: what was ticked stays.
    await tapOn(tester, find.text('Cancel'));
    await tapOn(tester, button('Put 2 cattle in Group 2'));
    await tapOn(tester, button('Put in Group 2'));
    expect(book.farm.groups[1].cattle, hasLength(before + 2));
    // With those of the start of the farm, because that was the same day.
    expect(find.text('${before + 2} cattle put in Group 2'), findsOneWidget);
    expect(find.text('${before + 2} cattle'), findsOneWidget);

    // 0008 and 0014 go back to the group that they came from.
    expect(find.text('2 cattle put in Group 2'), findsOneWidget);
    await tapOn(tester, find.text('Undo'));
    expect(find.text('Undone'), findsWidgets);
    expect(book.farm.groups[1].cattle, hasLength(before));
    expect(book.farm.animal(eight)!.group, book.farm.groups[0].id);
  });

  testWidgets('cattle that came in one after another are one line', (tester) async {
    NewAnimal tagged(String tag, String group) =>
        NewAnimal(tag: tag, colour: 'blue', kind: 'cow', group: group);

    await openGroup(
      tester,
      'Group 7',
      also: (book) async {
        final two = book.farm.groups[1], seven = await book.addGroup('7');
        await book.addCattle([tagged('T-1', seven)]);
        await book.addCattle([tagged('T-2', seven), tagged('T-3', two.id)]);
        await book.sortInto(seven, [two.cattle.first.id]);
        final wrong = await book.addCattle([tagged('T-4', seven)]);
        await book.undoAdding(wrong.single);
        await book.renameGroup(seven, 'Weaners');
        await book.addCattle([tagged('T-5', seven)]);
        await book.renameGroup(seven, '7');
      },
    );
    expect(find.text('3 cattle put in Group 7'), findsOneWidget, reason: 'the wrong one was taken back');
    expect(find.text('1 animal put in Weaners'), findsOneWidget, reason: 'the group had a new name by then');
    expect(find.textContaining(' put in '), findsNWidgets(2));
  });

  testWidgets('only an empty group can be removed, after one question', (tester) async {
    await openGroup(tester, 'Group 2');
    expect(find.text('Remove this group'), findsNothing);
    await tapOn(tester, find.byTooltip('Back'));

    final empty = await book.addGroup('7');
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('Group 7'));
    expect(find.text('See the cattle'), findsNothing);
    expect(find.text('Session'), findsNothing, reason: 'there is nothing to work on');
    await tapOn(tester, find.text('Remove this group'));
    await tapOn(tester, find.text('Not yet'));
    expect(book.farm.group(empty), isNotNull);
    await tapOn(tester, find.text('Remove this group'));
    await tapOn(tester, button('Yes, remove it'));
    expect(book.farm.group(empty), isNull);
    expect(find.text('StockMan'), findsOneWidget);
    expect(find.text('Group 7 is removed'), findsOneWidget);
  });

  /// A worker has no Farm page. So this is someone who becomes one while the group is open.
  Future<void> becomeWorker(WidgetTester tester) async {
    await joinAsWorker(book);
    await tester.pumpAndSettle();
  }

  testWidgets('a worker sees the group and can start work, but changes nothing', (tester) async {
    await openGroup(tester, 'Group 2');
    await becomeWorker(tester);
    expect(find.text('Session'), findsOneWidget);
    expect(find.text('See the cattle'), findsOneWidget);
    for (final words in ['Move', 'Add cattle', 'Rename']) {
      expect(find.text(words), findsNothing);
    }
    // The bar has only the pages of a worker, also here.
    expect(find.text('Farm'), findsNothing);
    await goTo(tester, 'Herd');
    expect(find.text('78 cattle'), findsOneWidget);
  });

  testWidgets('a worker can\'t remove an empty group', (tester) async {
    await openGroup(tester, 'Group 7', also: (book) => book.addGroup('7'));
    expect(find.text('Remove this group'), findsOneWidget);
    await becomeWorker(tester);
    expect(find.text('Remove this group'), findsNothing);
  });

  testWidgets('a group that someone else removed says so', (tester) async {
    late String empty;
    await openGroup(tester, 'Group 7', also: (book) async => empty = await book.addGroup('7'));
    await book.removeGroup(empty);
    await tester.pumpAndSettle();
    expect(find.text('This group is not on the farm any more'), findsOneWidget);
  });

  for (final (width, text) in [(320.0, 1.0), (320.0, 1.3), (360.0, 1.3)]) {
    testWidgets('fits at $width wide with text $text times', (tester) async {
      await openGroup(tester, 'Group 2', width: width, text: text);
      if (width == 320 && text == 1.3) await savePicture(tester, 'groups-and-camps-group-small');
      await tapOn(tester, find.text('Add cattle'));
      await tapOn(tester, find.text('Tick them in the list'));
      final others = 78 - book.farm.groups[1].cattle.length;
      await tapOn(tester, find.text('Tick these $others'));
      await tapOn(tester, button('Put $others cattle in Group 2'));
      expect(find.text('and ${others - 8} more'), findsOneWidget);
    });
  }

  testWidgets('a long name stays on one screen', (tester) async {
    await openGroup(
      tester,
      'Grootvlei vroue1',
      width: 320,
      text: 1.3,
      also: (book) => book.renameGroup(book.farm.groups[1].id, 'Grootvlei vroue1'),
    );
    await tapOn(tester, find.text('Rename'));
    expect(find.byType(PartHeading), findsWidgets);
  });
}
