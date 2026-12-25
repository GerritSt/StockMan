import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/sample_farm.dart';
import 'package:stockman/screens/herd/animal_card.dart';

import '../../pictures.dart';
import '../../stand_ins.dart';
import 'on_farm.dart';

Animal animal(FarmBook book, String tag) => book.farm.cattle.firstWhere((one) => one.tag == tag);

String groupOf(FarmBook book, String tag) => book.farm.group(animal(book, tag).group!)!.name;

Future<void> showCard(
  WidgetTester tester,
  FarmBook book,
  String tag, {
  double width = 360,
  double height = 720,
  double text = 1,
}) {
  final id = animal(book, tag).id;
  return openOnFarm(
    tester,
    book,
    (context) => openAnimal(context, id),
    width: width,
    height: height,
    text: text,
  );
}

void main() {
  setUpAll(loadFonts);

  testWidgets('puts this animal in another group, and Undo puts it back', (tester) async {
    final book = await smallFarm(MemoryStore());
    await showCard(tester, book, '0017');
    await tapOn(tester, 'Change group');

    expect(find.text('0017, not 17'), findsOneWidget, reason: 'the right animal stays in view');
    expect(find.text('Group 1'), findsOneWidget, reason: 'only where it is now, and not to pick');
    expect(isOff(tester, 'Choose the group'), isTrue);
    await tapOn(tester, 'Group 2');
    expect(find.text('Group 2 is in Valley'), findsOneWidget);
    expect(groupOf(book, '0017'), '1', reason: 'nothing is saved before the button');

    await tapOn(tester, 'Put 0017 in Group 2');
    expect(groupOf(book, '0017'), '2');
    expect(groupOf(book, '17'), '1', reason: 'the look-alike stays where it is');
    expect(find.text('0017 is in Group 2, Valley'), findsOneWidget);
    await tapOn(tester, 'Undo');
    expect(groupOf(book, '0017'), '1');
    await tapOn(tester, 'Open');
    expect(find.text('Put in Group 2, undone'), findsOneWidget, reason: 'both stand in the history');
  });

  testWidgets('back changes nothing', (tester) async {
    final book = await smallFarm(MemoryStore());
    await showCard(tester, book, '0017');
    await tapOn(tester, 'Change group');
    await tapOn(tester, 'Group 2');
    await tester.tap(find.byTooltip('Back to the card'));
    await tester.pumpAndSettle();
    await tapOn(tester, 'Close without saving');
    expect(find.text('Joined the herd'), findsOneWidget);
    expect(groupOf(book, '0017'), '1');
  });

  testWidgets('a new group can be made on the way, also for an animal without one', (tester) async {
    final book = await smallFarm(MemoryStore());
    await book.sortInto(null, [animal(book, '18').id]);
    await showCard(tester, book, '18');
    expect(find.text('Taken out of Group 1'), findsOneWidget);
    await tapOn(tester, 'Put in a group');
    await tapOn(tester, 'New group');
    await tapOn(tester, 'Make Group 3');
    expect(animal(book, '18').group, isNull, reason: 'only the group is made so far');
    await tapOn(tester, 'Put 18 in Group 3');
    expect(groupOf(book, '18'), '3');
  });

  testWidgets('when the phone is full, it says so and the choice stays', (tester) async {
    final store = MemoryStore(), book = await smallFarm(store);
    await showCard(tester, book, '0017');
    await tapOn(tester, 'Change group');
    await tapOn(tester, 'Group 2');
    store.fails = true;
    await tapOn(tester, 'Put 0017 in Group 2');
    expect(find.textContaining('Not saved'), findsOneWidget);
    expect(groupOf(book, '0017'), '1');
    store.fails = false;
    await tapOn(tester, 'Put 0017 in Group 2');
    expect(groupOf(book, '0017'), '2');
  });

  testWidgets('a breed can be added while nobody knows it, and stays after that', (tester) async {
    final store = MemoryStore(), book = await smallFarm(store);
    await showCard(tester, book, '17');
    await tapOn(tester, 'Add');
    expect(find.text('Breed of 17'), findsOneWidget);
    await tapOn(tester, 'Cancel');
    expect(animal(book, '17').breed, isNull);

    await tapOn(tester, 'Add');
    await tapOn(tester, 'Not sure');
    await tapOn(tester, 'Save as not sure');
    expect(find.text('Add'), findsOneWidget, reason: 'someone may still find out');

    await tapOn(tester, 'Add');
    if (find.text('Clear').evaluate().isNotEmpty) await tapOn(tester, 'Clear');
    await tapOn(tester, 'Angus');
    store.fails = true;
    await tapOn(tester, 'Use Angus');
    expect(find.textContaining('Not saved'), findsOneWidget);
    store.fails = false;
    await tapOn(tester, 'Add');
    if (find.text('Clear').evaluate().isNotEmpty) await tapOn(tester, 'Clear');
    await tapOn(tester, 'Angus');
    await tapOn(tester, 'Use Angus');
    expect(find.textContaining('Not saved'), findsNothing);
    expect(animal(book, '17').breed!.name, 'Angus');
    expect(find.text('Angus heifer'), findsOneWidget);
    expect(find.text('Add'), findsNothing);
  });

  testWidgets('a worker has no button for what changes the herd', (tester) async {
    final book = await smallFarm(MemoryStore());
    await becomeWorker(book);
    await showCard(tester, book, '0017');
    expect(find.text('Joined the herd'), findsOneWidget);
    for (final job in ['Change group', 'Death']) {
      expect(find.text(job), findsNothing);
    }
    for (final job in ['Treat', 'New tag', 'Remind me', 'Missing']) {
      expect(find.text(job), findsOneWidget);
    }
    expect(find.text('Add'), findsNothing);
  });

  for (final (width, height, text) in [(360.0, 720.0, 1.0), (320.0, 600.0, 1.3)]) {
    testWidgets('fits at $width wide with text $text times', (tester) async {
      debugDisableShadows = false;
      final small = text == 1 ? '' : '-small';
      final book = await openBook(MemoryStore());
      await book.startFarm(name: 'Sample Farm', personName: 'Anna', sample: true);
      await book.addSampleHerd();
      await book.addCattle([const NewAnimal(tag: '0451', colour: 'blue', kind: 'cow')]);
      await showCard(tester, book, '0451', width: width, height: height, text: text);
      await savePicture(tester, 'herd-and-animal-changes-card$small');
      await showCard(tester, book, '0017', width: width, height: height, text: text);
      await tapOn(tester, 'Change group');
      await tapOn(tester, 'Group 3');
      await savePicture(tester, 'herd-and-animal-changes-group$small');
      for (var i = 7; i < 30; i++) {
        await book.addGroup('$i');
      }
      await tester.pumpAndSettle();
      await tapOn(tester, 'Group 29');
      await tapOn(tester, 'Put 0017 in Group 29');
      expect(groupOf(book, '0017'), '29');
      debugDisableShadows = true;
    });
  }
}
