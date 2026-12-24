import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/screens/herd/sort_cattle.dart';
import 'package:stockman/screens/look/ear_tag.dart';

import '../../pictures.dart';
import '../../stand_ins.dart';
import 'on_farm.dart';

void main() {
  setUpAll(loadFonts);

  late MemoryStore store;
  late FarmBook book;

  /// The small farm with five cattle that nobody sorted yet: 30 to 34.
  Future<void> open(WidgetTester tester, {bool groups = true}) async {
    if (groups) {
      book = await smallFarm(store = MemoryStore());
    } else {
      book = await openBook(store = MemoryStore());
      await book.startFarm(name: 'New farm', personName: 'Anna');
    }
    await book.addCattle([for (var i = 30; i < 35; i++) NewAnimal(tag: '$i', colour: 'green', kind: 'cow')]);
    await openOnFarm(tester, book, openSortCattle);
  }

  List<String> alone() => [for (final animal in book.farm.withoutGroup) animal.tag];
  List<String> inGroup(String name) =>
      book.farm.groups.singleWhere((group) => group.name == name).cattle.map((animal) => animal.tag).toList();
  Future<void> tick(WidgetTester tester, String tag) =>
      tapOn(tester, find.byWidgetPredicate((widget) => widget is EarTag && widget.tag == tag).last);

  testWidgets('ticked cattle go into a group, with the number shown before saving', (tester) async {
    await open(tester);
    expect(find.text('5 cattle without a group'), findsOneWidget);
    await savePicture(tester, 'add-by-tag-sort-1');
    await tapOn(tester, 'Tick them in the list');
    expect(isOff(tester, 'Tick the cattle'), isTrue);
    await tick(tester, '30');
    await tick(tester, '32');
    await tick(tester, '33');
    await tick(tester, '33');
    await savePicture(tester, 'add-by-tag-sort-2');
    await tapOn(tester, 'Choose the group for 2 cattle');
    expect((isOff(tester, 'Choose the group'), alone().length), (true, 5));
    await tapOn(tester, 'Group 2');
    await savePicture(tester, 'add-by-tag-sort-3');
    await tapOn(tester, 'Put 2 cattle in Group 2');
    expect(inGroup('2'), ['30', '32', '204']);
    expect(alone(), ['31', '33', '34']);

    await tapOn(tester, 'Undo');
    expect((inGroup('2').single, alone().length), ('204', 5));
  });

  testWidgets('when it is not saved it says so, and the ticks stay', (tester) async {
    await open(tester);
    await tapOn(tester, 'Tick them in the list');
    await tick(tester, '30');
    await tapOn(tester, 'Choose the group for 1 animal');
    await tapOn(tester, 'Group 1');
    store.fails = true;
    await tapOn(tester, 'Put 1 animal in Group 1');
    expect(find.text('Not saved. Try again.'), findsOneWidget);
    await tapOn(tester, 'Cancel');
    expect(isOff(tester, 'Choose the group for 1 animal'), isFalse);
    expect(alone(), hasLength(5));
  });

  testWidgets('typing starts with the last group', (tester) async {
    await open(tester);
    await tapOn(tester, 'Type the tags, group by group');
    expect(find.text('Into Group 2'), findsOneWidget);
    await type(tester, '34');
    await tester.pump();
    await tapOn(tester, 'Put 34 in Group 2');
    expect(inGroup('2'), ['34', '204']);
    expect(find.text('4 left'), findsOneWidget);
  });

  testWidgets('a farm without groups makes one first', (tester) async {
    await open(tester, groups: false);
    await tapOn(tester, 'Make Group 1');
    expect(find.text('Which cattle are in Group 1?'), findsOneWidget);
    await tapOn(tester, 'Tick them in the list');
    await tick(tester, '31');
    await tapOn(tester, 'Choose the group for 1 animal');
    await tapOn(tester, 'Put 1 animal in Group 1');
    expect(inGroup('1'), ['31']);
  });
}
