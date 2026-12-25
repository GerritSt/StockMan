import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/breed.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/details.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/farm/treatment.dart';
import 'package:stockman/farm/whole_group.dart';
import 'package:stockman/screens/herd/animal_card.dart';
import 'package:stockman/screens/look/ear_tag.dart';

import '../../pictures.dart';
import '../../stand_ins.dart';
import 'on_farm.dart';

String idOf(FarmBook book, String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;

/// The button of one line, by what a screen reader says of it.
Finder small(String label) => find.byWidgetPredicate((one) => one is Text && one.semanticsLabel == label);
Finder tag(String tag) => find.byWidgetPredicate((one) => one is EarTag && one.tag == tag);

void main() {
  setUpAll(loadFonts);

  late MemoryStore store;
  late FarmBook book;

  /// The farm is made inside the test, because saving outside it never ends there.
  void onFarm(String what, Future<void> Function(WidgetTester tester) test) =>
      testWidgets(what, (tester) async {
        book = await smallFarm(store = MemoryStore());
        await book.addBreed(idOf(book, '0017'), Breed.pure('Angus'));
        await test(tester);
      });

  Future<void> card(WidgetTester tester, String tag, {double width = 360, double text = 1}) =>
      openOnFarm(tester, book, (context) => openAnimal(context, idOf(book, tag)), width: width, text: text);

  Object? detail(String tag, Detail what) => book.farm.detail(idOf(book, tag), what);
  String? until(String tag) => book.farm.animal(idOf(book, tag))!.noSlaughterUntil?.text;

  onFarm('the card is calm: only Add stands on it, where something is missing', (tester) async {
    await card(tester, '0017');
    expect(find.text('Fix details'), findsOneWidget);
    expect(find.text('Fix history'), findsOneWidget);
    expect(find.text('Add'), findsNWidgets(3), reason: 'born, mother and father');
    for (final words in ['Change', 'Wrong', 'Done', 'Close']) {
      expect(find.text(words), findsNothing);
    }
    await savePicture(tester, 'animal-card-calm');
  });

  onFarm('a kind is put right in place, and Undo on the card takes it back', (tester) async {
    await card(tester, '0017');
    await tapOn(tester, 'Fix details');
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Change'), findsNWidgets(3), reason: 'kind, breed and colour');
    await savePicture(tester, 'animal-card-fix-details');
    await tapOn(tester, small('Change kind'));
    expect(find.text('0017 is a cow'), findsNothing, reason: 'nothing changed yet');
    await tapOn(tester, 'Heifer');
    expect(find.textContaining('Was Cow, now Heifer', findRichText: true), findsOneWidget);
    expect(detail('0017', Detail.kind), 'cow', reason: 'nothing is saved before the button');
    await savePicture(tester, 'animal-card-kind');

    store.fails = true;
    await tapOn(tester, '0017 is a heifer');
    expect(find.textContaining('Not saved'), findsOneWidget);
    store.fails = false;
    await tapOn(tester, '0017 is a heifer');
    expect((detail('0017', Detail.kind), detail('17', Detail.kind)), ('heifer', 'heifer'));
    expect(find.text('Angus heifer'), findsOneWidget, reason: 'the card stays open and says it at the top');
    expect(find.text('Kind was Cow, now Heifer'), findsOneWidget);
    await savePicture(tester, 'animal-card-saved');
    await tapOn(tester, 'Undo');
    expect(detail('0017', Detail.kind), 'cow');
    expect(find.text('Undo'), findsNothing);
    await tapOn(tester, 'Done');
    expect(find.text('Change'), findsNothing);
  });

  onFarm('pressing and holding opens a line at once, and a tap points at the button', (tester) async {
    await card(tester, '0017');
    final breed = find.text('Angus').first;
    await tester.tap(breed);
    await tester.pumpAndSettle();
    expect(find.text('Change'), findsNothing, reason: 'a tap alone changes nothing');
    await tester.longPress(breed);
    await tester.pumpAndSettle();
    expect(find.text('Close'), findsOneWidget);
    expect(find.text('Change'), findsNWidgets(2));
    await tapOn(tester, 'Bonsmara');
    await tapOn(tester, '0017 is Bonsmara');
    expect(book.farm.animal(idOf(book, '0017'))!.breed!.name, 'Bonsmara');
  });

  onFarm('a breed can be added while nobody knows it, also as not sure', (tester) async {
    await card(tester, '17');
    await tapOn(tester, small('Add breed'));
    await tapOn(tester, 'Not sure');
    await tapOn(tester, 'The breed of 17 is mixed, not sure');
    expect(book.farm.animal(idOf(book, '17'))!.breed!.isNotSure, isTrue);
    await tapOn(tester, small('Add breed'));
    await tapOn(tester, 'A mix or another breed');
    if (find.text('Clear').evaluate().isNotEmpty) await tapOn(tester, 'Clear');
    await tapOn(tester, 'Angus');
    await tapOn(tester, 'Use Angus');
    await tapOn(tester, '17 is Angus');
    expect(book.farm.animal(idOf(book, '17'))!.breed!.name, 'Angus');
    expect(small('Add breed'), findsNothing);
  });

  onFarm('a year alone is enough for the birth date', (tester) async {
    await card(tester, '0017');
    await tapOn(tester, small('Add born'));
    await tapOn(tester, find.byType(DropdownButtonFormField<int?>).at(0));
    await tapOn(tester, '2024');
    expect(find.text('0017 was born in 2024'), findsOneWidget);
    await tapOn(tester, find.byType(DropdownButtonFormField<int?>).at(1));
    await tapOn(tester, 'March');
    await savePicture(tester, 'animal-card-born');
    await tapOn(tester, '0017 was born in Mar 2024');
    expect(detail('0017', Detail.born), '2024-03');
    expect(find.text('Mar 2024'), findsWidgets);
  });

  onFarm('a mother is picked by her tag, and she can be not known again', (tester) async {
    await card(tester, '0017');
    await tapOn(tester, small('Add mother'));
    expect(tag('204'), findsNothing, reason: 'a bull is no mother');
    await tester.enterText(find.byType(TextField), '18');
    await tester.pumpAndSettle();
    await tapOn(tester, tag('18'));
    await savePicture(tester, 'animal-card-mother');
    await tapOn(tester, '18 is the mother of 0017');
    expect(detail('0017', Detail.mother), idOf(book, '18'));
    await tapOn(tester, 'Fix details');
    await tapOn(tester, small('Change mother'));
    await tapOn(tester, find.text('Not known').at(1));
    await tapOn(tester, 'Mother of 0017 is not known');
    expect(detail('0017', Detail.mother), isNull);
  });

  onFarm('the colour of the tag is put right without a new tag', (tester) async {
    await card(tester, '0017');
    await tapOn(tester, 'Fix details');
    await tapOn(tester, small('Change tag colour'));
    await tapOn(tester, find.bySemanticsLabel('White tag'));
    await tapOn(tester, '0017 has a white tag');
    expect(book.farm.animal(idOf(book, '0017'))!.colour, 'white');
    expect(book.farm.oldTags(idOf(book, '0017')), isEmpty);
  });

  onFarm('a treatment on the wrong animal moves to the right one', (tester) async {
    final cow = idOf(book, '0017');
    await book.treat(cow, problem: 'Lame', medicine: 'Sample LA', given: 9000, noSlaughter: 14);
    await card(tester, '0017');
    await tapOn(tester, 'Fix history');
    await savePicture(tester, 'animal-card-fix-history');
    await tapOn(tester, small('Wrong, Treated, lame'));
    expect(isOff(tester, 'Choose what is wrong'), isTrue);
    await tapOn(tester, 'Filled in wrong');
    expect(find.textContaining('No slaughter up to and including 18 Jan goes too'), findsOneWidget);
    await savePicture(tester, 'animal-card-wrong');
    await tapOn(tester, 'Wrong animal');
    expect(tag('17'), findsOneWidget);
    await tapOn(tester, tag('17'));
    expect(
      find.text('9 ml Sample LA and no slaughter up to and including 18 Jan go from 0017 to 17.'),
      findsOneWidget,
    );
    await savePicture(tester, 'animal-card-move');
    await tapOn(tester, 'Move it to 17');
    expect((until('0017'), until('17')), (null, '2027-01-18'));
    expect(find.text('The treatment is on 17 now'), findsOneWidget);
    expect(find.text('Moved to 17, wrong animal'), findsOneWidget);
    await savePicture(tester, 'animal-card-moved');
    await tapOn(tester, 'Undo');
    expect((until('0017'), until('17')), ('2027-01-18', null));

    await tapOn(tester, small('Wrong, Treated, lame'));
    await tapOn(tester, 'Wrong animal');
    await tapOn(tester, 'I don\'t know, only take it back');
    expect((until('0017'), until('17')), (null, null));
    expect(find.text('Taken back, wrong animal'), findsOneWidget);
    expect(small('Wrong, Treated, lame'), findsNothing, reason: 'it is taken back already');
  });

  onFarm('a dip says that it goes for all of them', (tester) async {
    await book.dip([book.farm.groups.first.id], medicine: 'Sample Dip', noSlaughter: 7);
    await card(tester, '0017');
    await tapOn(tester, 'Fix history');
    await tapOn(tester, find.text('Wrong').first);
    expect(find.textContaining('for all 3 cattle'), findsOneWidget);
    await tapOn(tester, 'Did not happen');
    await tapOn(tester, 'Take it back for all 3');
    expect([until('0017'), until('17'), until('18')], everyElement(isNull));
  });

  onFarm('a weight shows the way to its session', (tester) async {
    final session = await book.startSession(groups: [book.farm.groups.first.id], jobs: const [Weigh()]);
    await book.record(session, idOf(book, '0017'), const Weigh(), {Weigh.grams: 348500});
    await card(tester, '0017');
    await tapOn(tester, 'Fix history');
    await tapOn(tester, small('Wrong, Weighed'));
    expect(find.textContaining('It is changed there'), findsOneWidget);
    await savePicture(tester, 'animal-card-session');
    await tapOn(tester, 'Open the session of today');
    expect(find.text('Fix history'), findsNothing);
    expect(find.textContaining('Group 1'), findsWidgets);
  });

  onFarm('a worker fixes only their own work of today', (tester) async {
    final cow = idOf(book, '0017');
    await book.sortInto(book.farm.groups.last.id, [cow]);
    await becomeWorker(book);
    await card(tester, '0017');
    expect(find.text('Fix details'), findsNothing);
    expect(find.text('Add'), findsNothing);
    expect(find.text('Fix history'), findsNothing);
    await book.treat(cow, problem: 'Lame');
    await tester.pumpAndSettle();
    await tapOn(tester, 'Fix history');
    expect(find.text('Wrong'), findsOneWidget);
  });

  onFarm('an animal that left the herd is not changed', (tester) async {
    final cow = idOf(book, '18');
    await book.recordDeath(cow, cause: 'unknown');
    await openOnFarm(tester, book, (context) => openAnimal(context, cow));
    expect(find.text('Fix details'), findsNothing);
    expect(find.text('Fix history'), findsNothing);
    expect(find.text('Put back in the herd'), findsOneWidget);
  });

  onFarm('a birth with a calf that was weighed says what comes first', (tester) async {
    await book.recordBirth(idOf(book, '0017'), const [
      NewCalf(sex: NewCalf.female, tag: 'C-1', colour: 'blue', grams: 34000),
    ]);
    await book.changeTag(idOf(book, 'C-1'), tag: 'C-2', colour: 'blue');
    await card(tester, '0017');
    await tapOn(tester, 'Fix history');
    await tapOn(tester, find.text('Wrong').first);
    expect(find.textContaining('Take that back first'), findsOneWidget);
    expect(find.text('What is wrong?'), findsNothing);
  });

  for (final (width, text) in const [(360.0, 1.3), (320.0, 1.0), (320.0, 1.3)]) {
    onFarm('everything fits $width wide with text $text', (tester) async {
      final cow = idOf(book, '0017');
      await book.addCattle([
        const NewAnimal(tag: 'LONG-2027', colour: 'green', kind: 'cow'),
        const NewAnimal(tag: 'BULL-2027', colour: 'green', kind: 'bull'),
      ]);
      await book.treat(
        cow,
        problem: 'Lame',
        medicine: 'Sample LA with a long name',
        given: 9000,
        noSlaughter: 14,
      );
      await card(tester, '0017', width: width, text: text);
      await tapOn(tester, 'Fix details');
      for (final one in Detail.values) {
        final label = const {Detail.born, Detail.mother, Detail.father}.contains(one) ? 'Add' : 'Change';
        final title = one == Detail.colour ? 'tag colour' : one.name;
        await tapOn(tester, small('$label $title'));
        expect(tester.takeException(), isNull, reason: title);
      }
      await savePicture(tester, 'animal-card-${width.round()}-$text');
      await tapOn(tester, 'Fix history');
      await tapOn(tester, small('Wrong, Treated, lame'));
      await tapOn(tester, 'Wrong animal');
      await tapOn(tester, tag('17'));
      expect(tester.takeException(), isNull);
      await savePicture(tester, 'animal-card-move-${width.round()}-$text');
      await tapOn(tester, 'Move it to 17');
      expect(until('17'), '2027-01-18');
    });
  }

  onFarm('every small button is large enough to tap', (tester) async {
    await card(tester, '0017');
    await tapOn(tester, 'Fix details');
    for (final button in tester.widgetList(find.byType(TextButton))) {
      expect(tester.getSize(find.byWidget(button)).height, greaterThanOrEqualTo(48));
    }
  });
}
