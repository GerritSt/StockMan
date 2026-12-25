import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/screens/herd/herd_list.dart';
import 'package:stockman/screens/look/choices.dart';

import '../../pictures.dart';
import '../app_test.dart' show button, designFarm, openApp;
import 'open_farm.dart';

/// Moving Group 2 of the design, which stands in Valley and has 13 cattle.
void main() {
  setUpAll(loadFonts);
  late FarmBook book;

  Future<void> openMove(
    WidgetTester tester, {
    double width = 360,
    double text = 1,
    Future<void> Function(FarmBook book)? also,
  }) async {
    onPhone(tester, width: width, height: width == 320 ? 600 : 780, text: text);
    await openApp(
      tester,
      fill: (one) async {
        await designFarm(one);
        await one.addCamp('Dam');
        await also?.call(one);
      },
    );
    book = bookOf(tester);
    await tapOn(tester, find.text('Group 2'));
    await tapOn(tester, find.text('Move'));
  }

  Group group(String name) => book.farm.groups.singleWhere((group) => group.name == name);
  String campOf(String name) => book.farm.campName(group(name).camp);
  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;

  /// Ticks these in the list of who stays behind, and goes back to the move.
  Future<void> letStay(WidgetTester tester, List<String> tags, String words) async {
    await tapOn(tester, find.text('Choose'));
    expect(find.text('Who stays behind?'), findsOneWidget);
    for (final tag in tags) {
      await tapOn(tester, find.text(tag));
    }
    await tapOn(tester, button(words));
  }

  testWidgets('the whole group goes, and an older weight keeps its old camp', (tester) async {
    await openMove(
      tester,
      also: (book) async {
        final two = book.farm.groups[1];
        final id = await book.startSession(groups: [two.id], jobs: [const Weigh()]);
        await book.record(id, two.cattle.first.id, const Weigh(), {Weigh.grams: 348500});
      },
    );
    expect(tester.widget<FilledButton>(button('Choose the camp')).onPressed, isNull);
    // It stands in Valley already, so Valley is not a choice.
    expect(find.descendant(of: find.byType(Choices<String?>), matching: find.text('Valley')), findsNothing);
    await tapOn(tester, find.text('Dam'));
    final before = storeOf(tester).own.length;

    // Two quick taps are one move.
    await tester.tap(button('Move Group 2 to Dam'));
    await tester.tap(button('Move Group 2 to Dam'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(storeOf(tester).own, hasLength(before + 1));
    expect(find.text('Group 2 moved to Dam'), findsWidgets);
    expect(campOf('2'), 'Dam');

    final farm = book.farm, animal = group('2').cattle.first;
    expect(farm.campName(farm.group(animal.group!)!.camp), 'Dam');
    final weight = farm.lastWeight(animal.id)!.latest;
    expect(farm.campName(farm.placeThen(weight, animal.id).camp), 'Valley');
  });

  testWidgets('a few stay behind in a new group, in the camp the others leave', (tester) async {
    await openMove(tester);
    await tapOn(tester, find.text('Dam'));
    await letStay(tester, ['0011', '17'], '2 cattle stay behind');
    expect(find.text('Stays in Valley'), findsOneWidget);
    await savePicture(tester, 'groups-and-camps-move');
    await tapOn(tester, button('Move Group 2 to Dam'));

    expect((campOf('2'), campOf('7')), ('Dam', 'Valley'));
    expect(group('7').cattle.map((animal) => animal.tag), ['0011', '17']);
    expect(group('2').cattle.map((animal) => animal.tag), isNot(contains('17')));
    expect(find.text('From Valley. 2 cattle stayed behind'), findsOneWidget);
    await savePicture(tester, 'groups-and-camps-moved');

    await tapOn(tester, find.text('Undo'));
    expect(find.text('Undone'), findsWidgets);
    expect((campOf('2'), book.farm.groups.any((one) => one.name == '7')), ('Valley', false));
    expect(group('2').cattle.map((animal) => animal.tag), containsAll(['0011', '17']));
  });

  testWidgets('they can also go to a group that shares the camp, and to no other', (tester) async {
    await openMove(tester, also: (book) => book.addGroup('8', camp: book.farm.groups[1].camp));
    await tapOn(tester, find.text('Dam'));
    await letStay(tester, ['17'], '1 animal stays behind');
    final others = tester.widgetList<Choices<String?>>(find.byType(Choices<String?>)).last.options.values;
    expect(others, ['Group 8', 'New group']);
    await tapOn(tester, find.text('Group 8').last);
    await tapOn(tester, button('Move Group 2 to Dam'));
    expect(book.farm.animal(idOf('17'))!.group, group('8').id);
    expect(book.farm.groups, hasLength(7));
  });

  testWidgets('not everyone can stay behind', (tester) async {
    await openMove(tester);
    await tapOn(tester, find.text('Dam'));
    await tapOn(tester, find.text('Choose'));
    final all = group('2').cattle.length;
    await tapOn(tester, find.text('Tick these $all'));
    await tapOn(tester, button('$all cattle stay behind'));
    expect(tester.widget<FilledButton>(button('Everyone stays behind')).onPressed, isNull);
  });

  testWidgets('a typed camp is made with the move, or not at all', (tester) async {
    await openMove(tester);
    await tester.enterText(find.byType(TextField), 'valley');
    await tester.pump();
    expect(button('Group 2 is already in Valley'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'House');
    await tester.pump();

    storeOf(tester).fails = true;
    await tapOn(tester, button('Move Group 2 to House'));
    expect(find.text('Not saved. Try again.'), findsOneWidget);
    expect(find.text('House'), findsOneWidget, reason: 'what was typed stays');
    expect((campOf('2'), book.farm.camps.length), ('Valley', 7));

    storeOf(tester).fails = false;
    var saves = 0;
    book.changes.listen((_) => saves++);
    await tapOn(tester, button('Move Group 2 to House'));
    expect((campOf('2'), saves), ('House', 1));

    // The camp itself stays, because it is there.
    await tapOn(tester, find.text('Undo'));
    expect((campOf('2'), book.farm.camps.length), ('Valley', 8));
  });

  testWidgets('going back asks first, once something was filled in', (tester) async {
    await openMove(tester);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Move a group'), findsNothing, reason: 'nothing was filled in');

    await tapOn(tester, find.text('Move'));
    await tapOn(tester, find.text('Dam'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('The move is not saved'), findsOneWidget);
    await tapOn(tester, find.text('Keep recording'));
    expect(button('Move Group 2 to Dam').hitTestable(), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('Close without saving'));
    expect((find.text('Move a group').evaluate().length, campOf('2')), (0, 'Valley'));
  });

  testWidgets('Undo says so when the group moved on in the meantime', (tester) async {
    await openMove(tester);
    await tapOn(tester, find.text('Dam'));
    await tapOn(tester, button('Move Group 2 to Dam'));
    await book.moveGroup(
      group('2').id,
      camp: book.farm.camps.firstWhere((camp) => campOf('3') == book.farm.campName(camp)),
    );
    await tapOn(tester, find.text('Undo'));
    expect(find.text('Undone'), findsNothing);
    expect(campOf('2'), campOf('3'));
  });

  testWidgets('a move can be written down later, but not before the group came there', (tester) async {
    // The clock of the test stands at 4 January 2027, and Group 3 came to Dam on the 2nd.
    await openMove(
      tester,
      also: (book) =>
          book.moveGroup(book.farm.groups[2].id, camp: book.farm.camps.first, on: const Day('2027-01-02')),
    );
    await tapOn(tester, find.text('Group 3').first);
    await tapOn(tester, find.text('Hill').last);
    await tapOn(tester, find.text('Earlier'));
    await tapOn(tester, find.text('1'));
    await tapOn(tester, find.text('OK'));
    expect(tester.widget<FilledButton>(button('It came to Dam on 2 Jan')).onPressed, isNull);

    await tapOn(tester, find.text('Yesterday'));
    await tapOn(tester, button('Move Group 3 to Hill'));
    expect((campOf('3'), group('3').since), ('Hill', const Day('2027-01-03')));
  });

  testWidgets('in the list, 17 is found before 0017 and stays ticked', (tester) async {
    await openMove(
      tester,
      also: (book) => book.sortInto(book.farm.groups[1].id, [
        book.farm.cattle.singleWhere((animal) => animal.tag == '0017').id,
      ]),
    );
    await tapOn(tester, find.text('Choose'));
    await tapOn(tester, find.byTooltip('Find a tag number'));
    await tester.enterText(find.byType(TextField), '17');
    await tester.pumpAndSettle();
    final found = tester.widgetList<HerdRow>(find.byType(HerdRow)).map((row) => row.animal.tag);
    expect(found.take(2), ['17', '0017']);
    await tapOn(tester, find.byType(HerdRow).first);
    await tapOn(tester, find.byTooltip('Close search'));
    await savePicture(tester, 'groups-and-camps-who-stays');
    await tapOn(tester, button('1 animal stays behind'));
    await tapOn(tester, find.text('Dam'));
    await tapOn(tester, button('Move Group 2 to Dam'));
    expect(group('7').cattle.single.tag, '17');
  });

  for (final (width, text) in [(320.0, 1.0), (320.0, 1.3), (360.0, 1.3)]) {
    testWidgets('fits at $width wide with text $text times, also above the keyboard', (tester) async {
      await openMove(tester, width: width, text: text);
      await tapOn(tester, find.text('Dam'));
      await letStay(tester, ['17'], '1 animal stays behind');
      if (text == 1.3 && width == 320) await savePicture(tester, 'groups-and-camps-move-small');
      tester.view.viewInsets = const FakeViewPadding(bottom: 260 * 2);
      await tester.pumpAndSettle();
      expect(button('Move Group 2 to Dam').hitTestable(), findsOneWidget);
    });
  }
}
