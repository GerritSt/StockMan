import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/screens/farm/new_group.dart';

import '../../pictures.dart';
import '../app_test.dart' show button, designFarm, goTo, openApp;
import 'open_farm.dart';

/// The new group, new camp and new name. The names and camps are those of the design.
void main() {
  setUpAll(loadFonts);
  late FarmBook book;

  Future<void> openHerd(WidgetTester tester, {double width = 360, double text = 1}) async {
    onPhone(tester, width: width, height: width == 320 ? 600 : 780, text: text);
    await openApp(
      tester,
      fill: (one) async {
        await designFarm(one);
        await one.addCamp('Dam');
      },
    );
    await goTo(tester, 'Herd');
    book = bookOf(tester);
  }

  Future<void> choose(WidgetTester tester, String words) async {
    await tester.tap(find.byTooltip('Groups and camps'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(words));
    await tester.pumpAndSettle();
  }

  Finder field(String hint) => find.widgetWithText(TextField, hint);

  testWidgets('a new group has the next number and needs no camp', (tester) async {
    await openHerd(tester);
    await choose(tester, 'New group');
    await savePicture(tester, 'groups-and-camps-new-group');
    await tapOn(tester, button('Make Group 7'));

    final group = book.farm.groups.last;
    expect((group.name, group.camp), ('7', null));
    // Five cattle are without a group, so it asks which ones belong in the new one.
    expect(find.text('Which cattle are in Group 7?'), findsOneWidget);
    await tapOn(tester, find.text('Later'));
    expect(find.text('No camp'), findsOneWidget);
  });

  testWidgets('the first group of a farm says that the camp may stay empty', (tester) async {
    onPhone(tester);
    await openApp(tester);
    await goTo(tester, 'Herd');
    await choose(tester, 'New group');
    expect(field('Name of the camp, if any'), findsOneWidget);
    await tapOn(tester, button('Make Group 1'));
    expect(bookOf(tester).farm.groups.single.camp, isNull);
  });

  testWidgets('a new group with a new camp is one save, and nothing stays behind when it fails', (
    tester,
  ) async {
    await openHerd(tester);
    await choose(tester, 'New group');
    await tester.enterText(field('Group 7'), 'Weaners');
    await tester.enterText(field('A new camp, or choose'), 'House');
    await tester.pumpAndSettle();

    storeOf(tester).fails = true;
    await tapOn(tester, button('Make Weaners'));
    expect(find.text('Not saved. Try again.'), findsOneWidget);
    expect(book.farm.camps, hasLength(7));

    storeOf(tester).fails = false;
    var saves = 0;
    book.changes.listen((_) => saves++);
    await tapOn(tester, button('Make Weaners'));
    expect(saves, 1);
    final group = book.farm.groups.last;
    expect((group.name, book.farm.campName(group.camp)), ('Weaners', 'House'));
  });

  testWidgets('two groups can share a camp, and a typed camp that exists is not made twice', (tester) async {
    await openHerd(tester);
    await choose(tester, 'New group');
    await tester.enterText(field('A new camp, or choose'), 'valley');
    await tester.pumpAndSettle();
    await tapOn(tester, button('Make Group 7'));
    final farm = book.farm;
    expect(farm.camps, hasLength(7));
    expect(farm.campName(farm.groups.last.camp), 'Valley');
    expect(farm.groups.where((group) => group.camp == farm.groups.last.camp), hasLength(2));
  });

  testWidgets('a name that is taken says so, however it is typed', (tester) async {
    await openHerd(tester);
    await choose(tester, 'New group');
    for (final typed in ['Group 2', '2', 'group 2 ']) {
      await tester.enterText(find.byType(TextField).first, typed);
      await tester.pump();
      expect(tester.widget<FilledButton>(button('Group 2 is already a group')).onPressed, isNull);
    }
    await tester.enterText(find.byType(TextField).first, ' ');
    await tester.pump();
    expect(button('Type a name'), findsOneWidget);
  });

  test('Group 7 and 7 are the same name', () {
    expect(['Group 7', '7', ' group  7 '].map(groupNameOf).toSet(), {'7'});
    expect(groupNameOf(' Weaners '), 'Weaners');
    expect(groupNameOf('Group of 7'), 'Group of 7');
  });

  testWidgets('a new camp shows the camps there are, and a taken name can\'t be saved', (tester) async {
    await openHerd(tester);
    await choose(tester, 'New camp');
    expect(find.text('Group 2'), findsWidgets);
    expect(find.text('Empty'), findsOneWidget);
    await savePicture(tester, 'groups-and-camps-new-camp');

    await tester.enterText(find.byType(TextField), 'dam');
    await tester.pump();
    expect(button('Dam is already a camp'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'House');
    await tester.pump();
    await tapOn(tester, button('Add House'));
    expect(book.farm.camps.map(book.farm.campName), contains('House'));
    expect(find.text('House is added. Move a group there any time.'), findsOneWidget);
  });

  for (final (width, text) in [(320.0, 1.0), (320.0, 1.3), (360.0, 1.3)]) {
    testWidgets('both sheets fit at $width wide with text $text times, also above the keyboard', (
      tester,
    ) async {
      await openHerd(tester, width: width, text: text);
      for (final (sheet, words) in [('New group', 'Make Group 7'), ('New camp', 'Type a name')]) {
        await choose(tester, sheet);
        tester.view.viewInsets = const FakeViewPadding(bottom: 260 * 2);
        await tester.pumpAndSettle();
        await tester.ensureVisible(button(words));
        await tester.pumpAndSettle();
        expect(tester.getBottomLeft(button(words)).dy, lessThanOrEqualTo(600 - (width == 320 ? 260 : 80)));
        expect(button(words).hitTestable(), findsOneWidget);
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
        await tapOn(tester, find.text('Cancel'));
      }
    });
  }
}
