import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/screens/herd/add_cattle.dart';
import 'package:stockman/screens/herd/animal_details.dart';
import 'package:stockman/screens/herd/tag_list.dart';
import 'package:stockman/screens/look/ear_tag.dart';

import '../../pictures.dart';
import '../../stand_ins.dart';
import 'on_farm.dart';

void main() {
  setUpAll(loadFonts);

  late MemoryStore store;
  late FarmBook book;

  // Made inside each test. A farm from setUp waits for ever, because a widget test has its own time.
  Future<void> startFarm() async => book = await smallFarm(store = MemoryStore());

  Animal animal(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag);
  String groupOf(String tag) => animal(tag).group == null ? '' : book.farm.group(animal(tag).group!)!.name;
  List<String> tags() => [for (final animal in book.farm.cattle) animal.tag];
  Finder rowOf(String tag) =>
      find.byWidgetPredicate((widget) => widget is EarTag && widget.tag == tag && widget.width == 50);
  String bigTag(WidgetTester tester) {
    final big = find.byWidgetPredicate((widget) => widget is EarTag && widget.width > 50);
    return big.evaluate().isEmpty ? '' : tester.widget<EarTag>(big).tag;
  }

  group('new cattle', () {
    Future<void> open(WidgetTester tester, {double height = 780, double text = 1}) =>
        openOnFarm(tester, book, openAddCattle, height: height, text: text);

    testWidgets('ten tags in a row get the same kind, breed and colour', (tester) async {
      await startFarm();
      await open(tester);
      await savePicture(tester, 'add-by-tag-1');
      await tapOn(tester, 'Heifer');
      await tapOn(tester, 'Choose');
      await tapOn(tester, 'Bonsmara');
      await tapOn(tester, 'Use Bonsmara');
      await tapOn(tester, find.bySemanticsLabel('Yellow tag'));
      final typed = [for (var i = 450; i < 460; i++) '0$i'];
      for (final tag in typed) {
        await type(tester, tag);
        await tester.pump();
        // The page is not drawn between Add and the first key of the next tag.
        await tester.tap(button('Add $tag as a new heifer'));
      }
      await tester.pumpAndSettle();
      expect(find.text('10 added'), findsOneWidget);
      for (final tag in typed) {
        final one = animal(tag);
        expect((one.kind, one.colour, one.breed!.name, one.group), ('heifer', 'yellow', 'Bonsmara', null));
      }
      await savePicture(tester, 'add-by-tag-2');
    });

    testWidgets('a quick second tap on Add does not make a second animal', (tester) async {
      await startFarm();
      await open(tester);
      await type(tester, '0451');
      await tester.pump();
      await tester.tap(button('Add 0451 as a new cow'));
      await tester.tap(button('Add 0451 as a new cow'));
      await type(tester, '0451');
      await tester.pumpAndSettle();
      expect(tags().where((tag) => tag == '0451'), hasLength(1));
      expect(find.text('1 added'), findsOneWidget);
      expect(tags(), isNot(contains('451')));
      expect((bigTag(tester), isOff(tester, '0451 is already in the herd')), ('0451', true));
    });

    testWidgets('a tag of the herd is refused and stays, and 0018 beside 18 only warns', (tester) async {
      await startFarm();
      await open(tester);
      await type(tester, '0017');
      await tester.pump();
      expect((bigTag(tester), isOff(tester, '0017 is already in the herd')), ('0017', true));
      expect(find.bySemanticsLabel('0017, yellow tag'), findsOneWidget, reason: 'as it is in the herd');
      await savePicture(tester, 'add-by-tag-3');

      for (var i = 0; i < 4; i++) {
        await tester.tap(find.bySemanticsLabel('Delete'));
      }
      await type(tester, '0018');
      await tester.pump();
      expect(find.text('18 is also in the herd'), findsOneWidget);
      await tapOn(tester, 'Add 0018 as a new cow');
      expect(tags(), containsAll(['18', '0018']));
    });

    testWidgets('letters can be typed, and the next tag starts with numbers again', (tester) async {
      await startFarm();
      await open(tester);
      await tester.tap(find.text('ABC'));
      await tester.pump();
      await type(tester, 'B-');
      await tester.tap(find.text('123'));
      await tester.pump();
      await type(tester, '04');
      await tester.pump();
      await tapOn(tester, 'Add B-04 as a new cow');
      expect(tags(), contains('B-04'));
      expect(find.text('ABC'), findsOneWidget);
    });

    testWidgets('a colour from the plus stays in the row, also the next time', (tester) async {
      await startFarm();
      await open(tester);
      await tapOn(tester, find.bySemanticsLabel('Another tag colour'));
      await tapOn(tester, 'Orange');
      await type(tester, '900');
      await tester.pump();
      await tapOn(tester, 'Add 900 as a new cow');
      expect(animal('900').colour, 'orange');
      await open(tester);
      expect(find.bySemanticsLabel('Orange tag'), findsOneWidget);
    });

    testWidgets('a wrong tag is typed again, and the animal can still be removed', (tester) async {
      await startFarm();
      await open(tester);
      await type(tester, '451');
      await tester.pump();
      await tapOn(tester, 'Choose');
      await tapOn(tester, 'Nguni');
      await tapOn(tester, 'Use Nguni');
      await tapOn(tester, 'Add 451 as a new cow');
      await tapOn(tester, rowOf('451'));
      await savePicture(tester, 'add-by-tag-4');
      await tapOn(tester, 'Type the tag again');
      expect(find.text('Not 451'), findsOneWidget);
      expect(isOff(tester, 'Type the right number'), isTrue);
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.bySemanticsLabel('Delete'));
      }
      await type(tester, '0451');
      await tester.pump();
      expect(find.text('New in the herd'), findsOneWidget, reason: '451 itself is no reason to warn');
      await tapOn(tester, 'Change 451 to 0451');
      expect((tags().contains('451'), animal('0451').breed!.name), (false, 'Nguni'));
      expect(find.text('Changed from 451'), findsOneWidget);

      await tapOn(tester, rowOf('0451'));
      await tapOn(tester, 'Remove it');
      expect(tags(), isNot(contains('0451')));
      expect(find.text('0 added'), findsOneWidget);
    });

    testWidgets('an animal with something recorded can\'t be removed here', (tester) async {
      await startFarm();
      await open(tester);
      await type(tester, '900');
      await tester.pump();
      await tapOn(tester, 'Add 900 as a new cow');
      final session = await book.startSession(groups: [], withoutGroup: true, jobs: const [Weigh()]);
      await book.record(session, animal('900').id, const Weigh(), {Weigh.grams: 300000});
      await tapOn(tester, rowOf('900'));
      await tapOn(tester, 'Remove it');
      expect(find.text('Something was already recorded for it.'), findsOneWidget);
      expect(tags(), contains('900'));
    });

    testWidgets('a tag that is not saved is not lost', (tester) async {
      await startFarm();
      await open(tester);
      store.fails = true;
      await type(tester, '900');
      await tester.pump();
      await tapOn(tester, 'Add 900 as a new cow');
      expect(find.text('Not saved. Try again.'), findsOneWidget);
      await type(tester, '900');
      await tester.pump();
      expect(isOff(tester, '900 is in the list already'), isTrue);

      await tapOn(tester, find.byTooltip('Back'));
      expect(find.text('900 is not saved'), findsOneWidget);
      await tapOn(tester, 'Keep recording');
      store.fails = false;
      await tapOn(tester, rowOf('900'));
      await tapOn(tester, 'Try again');
      expect(tags(), contains('900'));
      expect(find.text('Not saved. Try again.'), findsNothing);
      await tapOn(tester, find.byTooltip('Back'));
      expect(find.text('Add cattle'), findsNothing);
    });

    testWidgets('a worker can\'t add cattle', (tester) async {
      await startFarm();
      await becomeWorker(book);
      await open(tester);
      await type(tester, '900');
      await tester.pump();
      expect(isOff(tester, 'You can\'t add cattle on this farm'), isTrue);
    });

    testWidgets('fits on a small phone with large text', (tester) async {
      await startFarm();
      await open(tester, height: 600, text: 1.6);
      await type(tester, '0451');
      await tester.pump();
      await tapOn(tester, 'Add 0451 as a new cow');
      expect(tester.takeException(), isNull);
    });
  });

  test('removing a tag that is still being saved takes it out again', () async {
    await startFarm();
    final list = TagList(book);
    list.add('900', const AnimalDetails());
    list.remove(list.rows.single);
    await list.finished;
    // By now everything before this one is saved too.
    await book.addCattle([const AnimalDetails().withTag('901')]);
    expect((tags().contains('900'), list.rows.length), (false, 0));
  });

  group('into a group', () {
    Future<void> open(WidgetTester tester) =>
        openOnFarm(tester, book, (context) => openAddCattle(context, groupId: book.farm.groups.first.id));

    Future<void> withTwoAlone() async {
      await startFarm();
      await book.addCattle(const [
        NewAnimal(tag: '30', colour: 'green', kind: 'bull'),
        NewAnimal(tag: '31', colour: 'green', kind: 'cow'),
      ]);
    }

    testWidgets('an animal of the herd goes in, and a new number becomes a new animal', (tester) async {
      await withTwoAlone();
      await open(tester);
      expect(find.text('2 left'), findsOneWidget);
      await type(tester, '30');
      await tester.pump();
      await savePicture(tester, 'add-by-tag-5');
      await tapOn(tester, 'Put 30 in Group 1');
      expect((groupOf('30'), find.text('1 left').evaluate().length), ('1', 1));

      await type(tester, '204');
      await tester.pump();
      expect(find.text('Bull. Now in Group 2'), findsOneWidget);
      await tapOn(tester, 'Put 204 in Group 1');
      expect(groupOf('204'), '1');

      await type(tester, '17');
      await tester.pump();
      expect(isOff(tester, '17 is already in Group 1'), isTrue);
      await tester.tap(find.bySemanticsLabel('Delete'));
      await tester.tap(find.bySemanticsLabel('Delete'));

      await type(tester, '900');
      await tester.pump();
      await tapOn(tester, 'Add 900 as a new cow');
      expect(groupOf('900'), '1');
    });

    testWidgets('taking one out puts it back where it was', (tester) async {
      await withTwoAlone();
      await open(tester);
      for (final tag in ['30', '204']) {
        await type(tester, tag);
        await tester.pump();
        await tapOn(tester, 'Put $tag in Group 1');
      }
      await tapOn(tester, rowOf('30'));
      await tapOn(tester, 'Take it out of Group 1');
      expect(groupOf('30'), '');
      await tapOn(tester, rowOf('204'));
      await tapOn(tester, 'Type the tag again');
      expect((groupOf('204'), bigTag(tester)), ('2', '204'));
    });

    testWidgets('the next tags can go to another group, and with other details', (tester) async {
      await withTwoAlone();
      await open(tester);
      await tapOn(tester, 'Change');
      await savePicture(tester, 'add-by-tag-6');
      await tapOn(tester, 'Group 2');
      await tapOn(tester, 'Bull');
      await tapOn(tester, 'Done');
      await type(tester, '900');
      await tester.pump();
      await tapOn(tester, 'Add 900 as a new bull');
      expect((groupOf('900'), animal('900').kind), ('2', 'bull'));
    });
  });

  group('an unknown tag in a session', () {
    late String session;
    String? added;

    Future<void> open(WidgetTester tester, String tag) => openOnFarm(tester, book, (context) async {
      added = await openUnknownTag(context, tag: tag, sessionId: session);
    });

    Future<void> inSession() async {
      await startFarm();
      added = null;
      session = await book.startSession(groups: [book.farm.groups.first.id], jobs: const [Weigh()]);
    }

    testWidgets('a worker adds it, and it joins the session and its group', (tester) async {
      await inSession();
      await becomeWorker(book);
      await open(tester, '0018');
      expect(find.text('18 is also in the herd'), findsOneWidget);
      await savePicture(tester, 'add-by-tag-7');
      await tapOn(tester, 'Steer');
      await tapOn(tester, 'Add 0018 and record');
      final one = animal('0018');
      expect((added, one.kind, one.breed, groupOf('0018')), (one.id, 'steer', null, '1'));
      expect(book.farm.session(session)!.animals, contains(one.id));
    });

    testWidgets('it says so when it is not saved, and gives nothing when cancelled', (tester) async {
      await inSession();
      await open(tester, '900');
      store.fails = true;
      await tapOn(tester, 'Add 900 and record');
      expect(find.text('Not saved. Try again.'), findsOneWidget);
      await tapOn(tester, 'Cancel');
      expect((added, tags().contains('900')), (null, false));
    });
  });
}
