import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/farm/treatment.dart';

import '../../../pictures.dart';
import '../../../stand_ins.dart';
import 'on_card.dart';

/// Two medicines: one that goes by weight, and one with the same dose for every animal.
Future<FarmBook> farmWithMedicine(RecordStore store) async {
  final book = await smallFarm(store);
  await book.saveProduct(
    name: 'Sample LA',
    label: const Label(job: Use.treat, dose: 1000, perKg: 50, noSlaughter: 14),
  );
  await book.saveProduct(
    name: 'Sample Eye',
    label: const Label(job: Use.treat, dose: 5000, youngest: 6),
  );
  return book;
}

Future<void> weigh(FarmBook book, String tag, int kg) async {
  final session = await book.startSession(groups: [animal(book, tag).group!], jobs: const [Weigh()]);
  await book.record(session, animal(book, tag).id, const Weigh(), {Weigh.grams: kg * 1000});
  await book.finishSession(session, reason: 'Rain');
}

void main() {
  setUpAll(loadFonts);

  testWidgets('a treatment has a last look, lands on 0017 and not on 17, and can be undone', (tester) async {
    final book = await farmWithMedicine(MemoryStore());
    await weigh(book, '0017', 334);
    await openCard(tester, book, '0017');
    await tapOn(tester, 'Treat');
    expect(isOff(tester, 'Choose the problem'), isTrue);
    await tapOn(tester, 'Wound');
    expect(isOff(tester, 'Choose the medicine'), isTrue);
    await tapOn(tester, 'Sample LA');
    expect(find.text('Up to and including 18 Jan'), findsOneWidget, reason: 'the days come from the label');
    expect(isOff(tester, 'Enter the dose'), isTrue, reason: 'the dose is offered, never filled in');
    expect(find.text('1 ml for every 50 kg on the label\n6.5 ml for 334 kg, weighed today'), findsOneWidget);
    await tapOn(tester, 'Use 6.5 ml');
    expect(isOff(tester, 'Choose when to check again'), isTrue);
    await tapOn(tester, '3 days');

    await tapOn(tester, '6.5 ml Sample LA for 0017');
    expect(animal(book, '0017').noSlaughterUntil, isNull, reason: 'only the last button saves');
    expect(find.text('Medicine given to 0017?'), findsOneWidget);
    for (final words in ['Wound', 'Sample LA', '6.5 ml', 'up to and including 18 Jan', '7 Jan']) {
      expect(find.text(words), findsWidgets);
    }
    await tapOn(tester, 'Not yet');
    expect(find.text('6.5 ml Sample LA for 0017'), findsOneWidget, reason: 'nothing is lost');
    await tapOn(tester, '6.5 ml Sample LA for 0017');
    await tapOn(tester, 'Yes, medicine given');

    expect(find.text('0017 treated'), findsOneWidget);
    expect(animal(book, '0017').noSlaughterUntil, today.plus(14));
    expect(recorded(book, '17'), isEmpty);
    await tapOn(tester, 'Undo');
    expect(animal(book, '0017').noSlaughterUntil, isNull);
    expect(recorded(book, '0017').last, 'treated undone');
  });

  testWidgets('a second quick tap does not say yes to the medicine', (tester) async {
    final book = await farmWithMedicine(MemoryStore());
    await openCard(tester, book, '0017');
    await tapOn(tester, 'Treat');
    await tapOn(tester, 'Eye');
    await tapOn(tester, 'Sample Eye');
    await tapOn(tester, 'Use 5 ml');
    await tapOn(tester, 'No');
    await tester.tap(button('5 ml Sample Eye for 0017'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(isOff(tester, 'Yes, medicine given'), isTrue);
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(isOff(tester, 'Yes, medicine given'), isFalse);
    expect(recorded(book, '0017'), isEmpty);
  });

  testWidgets('a dose far from the label is typed twice, and another medicine starts again', (tester) async {
    final book = await farmWithMedicine(MemoryStore());
    await openCard(tester, book, '18');
    await tapOn(tester, 'Treat');
    await tapOn(tester, 'Eye');
    await tapOn(tester, 'Sample Eye');
    await fill(tester, 'Dose', '50');
    expect(find.textContaining('Much more than the label'), findsOneWidget);
    expect(isOff(tester, 'Type 50 ml again'), isTrue);
    await fill(tester, 'Dose again', '5');
    expect(isOff(tester, 'Type 50 ml again'), isTrue);
    await fill(tester, 'Dose again', '50');
    expect(isOff(tester, 'Choose when to check again'), isTrue);

    await tapOn(tester, 'Sample LA');
    expect(isOff(tester, 'Enter the dose'), isTrue);
    expect(find.textContaining('No weight yet to work out the dose'), findsOneWidget);
    await fill(tester, 'Dose', '6,5');
    await fill(tester, 'No slaughter', '7');
    expect(find.text('The label says 14 days'), findsOneWidget);
    await fill(tester, 'No slaughter', '');
    expect(isOff(tester, 'Enter the days no slaughter'), isTrue);
  });

  testWidgets('warns for the same medicine again and for one that is too young', (tester) async {
    final book = await farmWithMedicine(MemoryStore());
    await book.addCattle([const NewAnimal(tag: 'C-1', colour: 'green', kind: 'calf')]);
    await book.treat(animal(book, 'C-1').id, problem: 'Eye', medicine: 'Sample Eye', given: 5000);
    await openCard(tester, book, 'C-1');
    await tapOn(tester, 'Treat');
    await tapOn(tester, 'Eye');
    // The same product by its name, typed in another way.
    await tapOn(tester, find.text('Other').last);
    await fill(tester, 'Name', 'sample eye');
    expect(find.textContaining('Already had Sample Eye today'), findsOneWidget);
    await tapOn(tester, 'Use 5 ml');
    await fill(tester, 'No slaughter', '0');
    await tapOn(tester, 'No');
    await tapOn(tester, '5 ml Sample Eye for C-1');
    expect(find.text('Already had Sample Eye today'), findsOneWidget);
    expect(find.text('The label says from 6 months. The age is not known.'), findsOneWidget);
    await tapOn(tester, 'Yes, given anyway');
    expect(recorded(book, 'C-1'), ['treated', 'treated']);
    expect(book.farm.productsTo(Use.treat), hasLength(2), reason: 'it was in the list already');
  });

  testWidgets('without medicine it is saved at once, with words of the farmer', (tester) async {
    final book = await farmWithMedicine(MemoryStore());
    await openCard(tester, book, '18');
    await tapOn(tester, 'Treat');
    await tapOn(tester, find.text('Other').first);
    expect(isOff(tester, 'Type the problem'), isTrue);
    await fill(tester, 'What is wrong', 'Swollen jaw');
    await tapOn(tester, 'None');
    expect(find.text('Dose'), findsNothing);
    await tapOn(tester, 'Yesterday');
    await tapOn(tester, '7 days');
    await tapOn(tester, 'Save swollen jaw for 18');
    final record = book.farm.history(animal(book, '18').id).last;
    expect((record.on, record.data['problem'], record.data['name']), (today.plus(-1), 'Swollen jaw', null));
    await waitForMessage(tester);
    await tapOn(tester, 'Open');
    expect(find.text('Swollen jaw, check 11 Jan'), findsOneWidget);
  });

  testWidgets('a new medicine is kept for the next time', (tester) async {
    final book = await smallFarm(MemoryStore());
    await openCard(tester, book, '18');
    await tapOn(tester, 'Treat');
    await tapOn(tester, 'Lame');
    await tapOn(tester, find.text('Other').last);
    expect(isOff(tester, 'Type the medicine'), isTrue);
    await fill(tester, 'Name', 'New LA');
    await fill(tester, 'Dose', '10');
    await fill(tester, 'No slaughter', '21');
    await tapOn(tester, 'No');
    await tapOn(tester, '10 ml New LA for 18');
    await tapOn(tester, 'Yes, medicine given');
    final product = book.farm.productsTo(Use.treat).single;
    expect((product.name, product.label.noSlaughter), ('New LA', 21));
  });

  testWidgets('when the phone is full nothing is lost, and closing asks first', (tester) async {
    final store = MemoryStore(), book = await farmWithMedicine(store);
    await openCard(tester, book, '0017');
    await tapOn(tester, 'Treat');
    await tapOn(tester, 'Eye');
    await tapOn(tester, 'Sample Eye');
    await tapOn(tester, 'Use 5 ml');
    await tapOn(tester, 'No');
    await tapOn(tester, '5 ml Sample Eye for 0017');
    store.fails = true;
    await tapOn(tester, 'Yes, medicine given');
    expect(find.textContaining('Not saved'), findsOneWidget);
    store.fails = false;
    await tapOn(tester, 'Not yet');

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Not saved for 0017'), findsOneWidget);
    await tapOn(tester, 'Keep recording');
    expect(find.widgetWithText(TextField, '5'), findsOneWidget);
    // A tap beside the card asks as well.
    await tester.tapAt(const Offset(3, 400));
    await tester.pumpAndSettle();
    await tapOn(tester, 'Close without saving');
    expect(find.text('Treat'), findsNothing);
    expect(recorded(book, '0017'), isEmpty);
  });

  for (final (width, height, text) in [(360.0, 720.0, 1.0), (320.0, 560.0, 1.3)]) {
    testWidgets('fits at $width wide with text $text times', (tester) async {
      final small = text == 1 ? '' : '-small';
      final book = await farmWithMedicine(MemoryStore());
      await weigh(book, '0017', 334);
      await openCard(tester, book, '0017', width: width, height: height, text: text);
      await savePicture(tester, 'animal-jobs-card$small');
      await tapOn(tester, 'Treat');
      await tapOn(tester, 'Wound');
      await tapOn(tester, 'Sample LA');
      await fill(tester, 'Dose', '20');
      await savePicture(tester, 'animal-jobs-treat-twice$small');
      await tapOn(tester, 'Sample LA');
      await tapOn(tester, 'Use 6.5 ml');
      await tapOn(tester, '3 days');
      await savePicture(tester, 'animal-jobs-treat$small');
      await tapOn(tester, '6.5 ml Sample LA for 0017');
      await savePicture(tester, 'animal-jobs-treat-look$small');
    });
  }
}
