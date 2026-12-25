import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/breed.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/farm/treatment.dart';
import 'package:stockman/screens/herd/in_and_out/birth.dart';

import '../../../pictures.dart';
import '../../../stand_ins.dart';
import '../herd_page_test.dart' show sampleFarm;
import '../on_farm.dart';
import 'forms.dart';

void main() {
  setUpAll(loadFonts);

  /// The page while the mother is known, as from her card.
  Future<void> openFor(WidgetTester tester, FarmBook book, String mother) =>
      openOnFarm(tester, book, (context) => openBirth(context, tagged(book, mother).id));

  testWidgets('a calf joins the group of its mother with half of each breed, and goes again with Undo', (
    tester,
  ) async {
    final book = await sampleFarm(), before = book.farm.cattle.length;
    await openOnFarm(tester, book, openBirth);
    expect(button('Choose the mother'), findsOneWidget);
    await savePicture(tester, 'cattle-in-out-pages-birth-0');

    // 17 is a heifer, and 0017 another animal.
    await tapOn(tester, find.widgetWithText(OutlinedButton, 'Choose the mother'));
    await tester.enterText(find.byType(TextField).last, '17');
    await tester.pumpAndSettle();
    await savePicture(tester, 'cattle-in-out-pages-mother');
    await tapOn(tester, 'Angus heifer');
    expect(button('Choose heifer or bull'), findsOneWidget);
    await tapOn(tester, 'Heifer');
    await tapOn(tester, 'B-04');
    expect(find.text('½ Angus, ½ Bonsmara'), findsOneWidget);
    await fillIn(tester, 'Tag', 'c-20');
    await fillIn(tester, 'Weight', '34,5');
    await savePicture(tester, 'cattle-in-out-pages-birth-1');
    await tapOn(tester, 'Yesterday');
    await fillIn(tester, 'Note', 'Pulled by hand');
    await savePicture(tester, 'cattle-in-out-pages-birth-2');

    await tapOn(tester, 'Save heifer calf for 17');
    expect(find.text('C-20 added to Group 1'), findsOneWidget);
    final calf = tagged(book, 'C-20'), mother = tagged(book, '17');
    expect((calf.kind, calf.sex, calf.group, calf.mother), ('calf', 'female', mother.group, mother.id));
    expect(calf.father, tagged(book, 'B-04').id);
    expect(calf.colour, mother.colour);
    expect(calf.breed!.toData(), Breed.eighths({'Angus': 4, 'Bonsmara': 4}).toData());
    expect(calf.born, book.today.plus(-1));
    final born = book.farm.history(calf.id).single;
    expect((born.data['note'], (born.data['calves']! as List).single['grams']), ('Pulled by hand', 34500));

    await undoIt(tester);
    expect(book.farm.cattle, hasLength(before));
  });

  testWidgets('a second tap where the field was never chooses an animal, also when the keyboard is up', (
    tester,
  ) async {
    await openOnFarm(tester, await sampleFarm(), openBirth);
    await tapOn(tester, find.widgetWithText(OutlinedButton, 'Choose the mother'));
    final field = tester.getCenter(find.byType(TextField).last);
    await tester.tapAt(field);
    tester.view.viewInsets = FakeViewPadding(bottom: 280 * tester.view.devicePixelRatio);
    await tester.pumpAndSettle();
    await tester.tapAt(field);
    await tester.pumpAndSettle();
    expect(find.text('Mother'), findsNWidgets(2));
    expect(button('Choose the mother'), findsOneWidget);
  });

  testWidgets('three calves: one with a tag, one without yet and one born dead', (tester) async {
    final book = await sampleFarm(), before = book.farm.cattle.length;
    await openFor(tester, book, '0008');
    await tapOn(tester, 'Bull');
    await fillIn(tester, 'Tag', 'C-20');
    await tapOn(tester, 'Another calf');
    expect(button('Choose the sex of each calf'), findsOneWidget);
    await tapOn(tester, find.text('Heifer').last);
    await tapOn(tester, 'Another calf');
    expect(find.text('Another calf'), findsNothing);
    await tapOn(tester, find.text('Bull').last);
    await tapOn(tester, find.text('Born dead').last);
    await savePicture(tester, 'cattle-in-out-pages-three');

    await tapOn(tester, 'Save 3 calves for 0008');
    expect(find.text('2 calves added to Group 1'), findsOneWidget);
    expect(book.farm.cattle, hasLength(before + 2));
    expect(book.farm.withoutTag.single.mother, tagged(book, '0008').id);
  });

  testWidgets('a calf that was born dead asks for no tag, and is written at its mother', (tester) async {
    final book = await sampleFarm(), before = book.farm.cattle.length;
    await openFor(tester, book, '0008');
    await tapOn(tester, 'Bull');
    await tapOn(tester, 'Born dead');
    expect(find.text('Later, if no tag yet'), findsNothing);
    await tapOn(tester, 'Save stillborn bull calf for 0008');
    expect(find.text('Birth saved for 0008'), findsOneWidget);
    expect(book.farm.cattle, hasLength(before));
    expect(book.farm.history(tagged(book, '0008').id).last.kind, 'born');
  });

  testWidgets('a tag is never used twice, and one that looks the same warns', (tester) async {
    final book = await sampleFarm();
    await book.sellCattle([tagged(book, '0011').id], to: 'farmer', buyer: 'A neighbour');
    await openFor(tester, book, '0008');
    await tapOn(tester, 'Heifer');
    for (final (tag, words) in [
      ('0017', '0017 is already in the herd'),
      ('0011', '0011 left the herd, use another'),
    ]) {
      await fillIn(tester, 'Tag', tag);
      // It stands at the tag and on the button.
      expect(find.text(words), findsNWidgets(2));
      expect(isOff(tester, words), isTrue);
    }
    await fillIn(tester, 'Tag', '017');
    expect(find.textContaining('also in the herd'), findsOneWidget);
    expect(isOff(tester, 'Save heifer calf for 0008'), isFalse);

    await fillIn(tester, 'Tag', 'C-20');
    await tapOn(tester, 'Another calf');
    await tapOn(tester, find.text('Heifer').last);
    await fillIn(tester, 'Tag', 'c-20');
    expect(isOff(tester, 'C-20 is entered twice'), isTrue);
    await tapOn(tester, 'Remove');
    expect(isOff(tester, 'Save heifer calf for 0008'), isFalse);
  });

  testWidgets('a weight that can not be read stops, and a very heavy one only warns', (tester) async {
    final book = await sampleFarm();
    await openFor(tester, book, '0008');
    await tapOn(tester, 'Heifer');
    await fillIn(tester, 'Weight', '3,4,5');
    expect(isOff(tester, 'Check the weight'), isTrue);
    await fillIn(tester, 'Weight', '345');
    expect(find.text('Very heavy for a calf. Read the scale again.'), findsOneWidget);
    expect(isOff(tester, 'Save heifer calf for 0008'), isFalse);
    await fillIn(tester, 'Weight', '34.5');
    expect(find.text('Very heavy for a calf. Read the scale again.'), findsNothing);
  });

  testWidgets('another breed can be chosen, and another father works it out again', (tester) async {
    final book = await sampleFarm();
    await openFor(tester, book, '0008');
    await tapOn(tester, 'Heifer');
    expect(find.text('½ Bonsmara, ½ not known'), findsOneWidget);
    await tapOn(tester, 'Something else');
    await tapOn(tester, 'Clear');
    await tapOn(tester, 'Nguni');
    await tapOn(tester, 'Use Nguni');
    expect(find.text('Half of each share'), findsNothing);
    await tapOn(tester, 'B-04');
    expect(find.text('Half of each share'), findsOneWidget);
    await tapOn(tester, 'Save heifer calf for 0008');
    expect(book.farm.withoutTag.single.breed!.name, 'Bonsmara');
  });

  testWidgets('with many bulls the father is found by his tag, like the mother', (tester) async {
    final book = await sampleFarm();
    await book.addCattle([
      for (var i = 1; i < 8; i++) NewAnimal(tag: 'S-0$i', colour: 'white', kind: 'bull'),
    ]);
    await openFor(tester, book, '0008');
    await tapOn(tester, 'Heifer');
    await tapOn(tester, find.widgetWithText(OutlinedButton, 'Not known'));
    await tester.enterText(find.byType(TextField).last, 'S-03');
    await tester.pumpAndSettle();
    await tapOn(tester, 'Bull');
    expect(find.text('S-03'), findsOneWidget);
    await tapOn(tester, 'Save heifer calf for 0008');
    expect(book.farm.withoutTag.single.father, tagged(book, 'S-03').id);
  });

  testWidgets('a worker can record a birth', (tester) async {
    final book = await sampleFarm();
    await becomeWorker(book);
    await openFor(tester, book, '0008');
    await tapOn(tester, 'Heifer');
    await tapOn(tester, 'Save heifer calf for 0008');
    expect(find.text('Calf of 0008 added to Group 1'), findsOneWidget);
  });

  testWidgets('nothing typed is lost: a phone that is full, and going back by mistake', (tester) async {
    final store = MemoryStore(), book = await smallFarm(store), before = book.farm.cattle.length;
    await openFor(tester, book, '0017');
    await tapOn(tester, 'Heifer');
    await fillIn(tester, 'Tag', 'C-20');
    store.fails = true;
    await tapOn(tester, 'Save heifer calf for 0017');
    expect(find.text('Not saved. Try again.'), findsOneWidget);
    expect(book.farm.cattle, hasLength(before));

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('The birth is not saved'), findsOneWidget);
    await savePicture(tester, 'cattle-in-out-pages-leave');
    await tapOn(tester, 'Keep recording');
    expect(find.text('C-20'), findsOneWidget);
    store.fails = false;
    await tapOn(tester, 'Save heifer calf for 0017');
    expect(tagged(book, 'C-20').mother, tagged(book, '0017').id);
  });

  testWidgets('a calf that was treated since can not be unborn', (tester) async {
    final book = await sampleFarm();
    await openFor(tester, book, '0008');
    await tapOn(tester, 'Heifer');
    await fillIn(tester, 'Tag', 'C-20');
    await tapOn(tester, 'Save heifer calf for 0008');
    await book.treat(tagged(book, 'C-20').id, problem: 'Eye');
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Something was already recorded for it.'), findsOneWidget);
    expect(tagged(book, 'C-20').kind, 'calf');
  });

  testWidgets('it fits on a very small phone with large letters', (tester) async {
    final book = await sampleFarm();
    await openOnFarm(tester, book, openBirth, width: 320, height: 600, text: 1.3);
    await tapOn(tester, find.widgetWithText(OutlinedButton, 'Choose the mother'));
    await savePicture(tester, 'cattle-in-out-pages-small-mother');
    await tapOn(tester, '0008');
    await tapOn(tester, 'Heifer');
    await fillIn(tester, 'Tag', '17');
    await tapOn(tester, 'B-04');
    await savePicture(tester, 'cattle-in-out-pages-small-birth');
    expect(tester.takeException(), isNull);
  });
}
