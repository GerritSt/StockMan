import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/screens/look/choices.dart';

import '../../pictures.dart';
import '../app_test.dart' show button, designFarm, joinAsWorker, openApp;
import 'open_farm.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('each group shows its cattle and camp, also when two share a camp', (tester) async {
    onPhone(tester);
    await openApp(
      tester,
      fill: (book) async {
        await designFarm(book);
        await book.addGroup('7', camp: book.farm.groups.first.camp);
        await book.addGroup('Weaners');
      },
    );
    final book = bookOf(tester);
    for (final group in book.farm.groups) {
      final box = find.widgetWithText(BoxButton, group.name == 'Weaners' ? 'Weaners' : 'Group ${group.name}');
      final cattle = group.cattle.length;
      expect(find.descendant(of: box, matching: find.text('$cattle cattle')), findsOneWidget);
      if (group.camp != null) {
        expect(find.descendant(of: box, matching: find.text(book.farm.campName(group.camp))), findsOneWidget);
      }
    }
    expect(find.text('Ridge'), findsNWidgets(2));
    await tester.drag(find.byType(ListView).first, const Offset(0, -2000));
    await tester.pumpAndSettle();
    await savePicture(tester, 'groups-and-camps-farm');
  });

  testWidgets('a herd without groups gets its first one here', (tester) async {
    onPhone(tester);
    await openApp(
      tester,
      sample: false,
      fill: (book) => book.addCattle([
        const NewAnimal(tag: '0017', colour: 'blue', kind: 'cow'),
        const NewAnimal(tag: '17', colour: 'yellow', kind: 'heifer'),
      ]),
    );
    await tapOn(tester, find.text('Put them in groups'));
    await tester.enterText(find.byType(TextField).last, 'Ridge');
    await tester.pumpAndSettle();
    await tapOn(tester, button('Make Group 1'));
    await tapOn(tester, find.text('Tick them in the list'));
    await tapOn(tester, find.text('17'));
    await tapOn(tester, button('Put 1 animal in Group 1'));
    await tapOn(tester, button('Put in Group 1'));
    final farm = bookOf(tester).farm, group = farm.groups.single;
    expect(group.cattle.single.tag, '17');
    expect(farm.campName(group.camp), 'Ridge');
  });

  testWidgets('cattle that still have no group stay on the list, until it is put away', (tester) async {
    onPhone(tester);
    await openApp(
      tester,
      sample: false,
      fill: (book) async {
        await book.addGroup('1');
        await book.addCattle([const NewAnimal(tag: '17', colour: 'yellow', kind: 'heifer')]);
      },
    );
    expect(find.text('1 without a group'), findsOneWidget);
    await tapOn(tester, find.text('Put them in groups'));
    expect(find.text('Tick them in the list'), findsOneWidget);
    await tapOn(tester, find.text('Close'));
    await tapOn(tester, find.text('Hide this list'));
    expect(find.text('Set up the farm'), findsNothing);
    expect(find.text('Group 1'), findsOneWidget);
  });

  testWidgets('a worker sees the groups, and no step to set up the farm', (tester) async {
    onPhone(tester);
    await openApp(
      tester,
      sample: false,
      fill: (book) async {
        await book.addCattle([const NewAnimal(tag: '17', colour: 'yellow', kind: 'heifer')]);
        await joinAsWorker(book);
      },
    );
    expect(find.text('Put them in groups'), findsNothing);
  });
}
