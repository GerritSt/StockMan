import 'package:flutter/material.dart' show TextField;
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/attention.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/screens/words/event_words.dart';

import '../../../pictures.dart';
import '../../../stand_ins.dart';
import 'on_card.dart';

/// A death, and an animal that comes back.
void main() {
  setUpAll(loadFonts);

  testWidgets('a death has a last look and only takes 0017 out of the herd', (tester) async {
    final store = MemoryStore(), book = await smallFarm(store);
    await openCard(tester, book, '0017');
    await tapOn(tester, 'Death');
    expect(isOff(tester, 'Choose the cause'), isTrue);
    await tapOn(tester, 'Calving');
    await tapOn(tester, 'Yesterday');
    await fill(tester, 'Note', 'Found at the gate');
    await savePicture(tester, 'animal-jobs-death');
    await tapOn(tester, 'Record the death of 0017');
    expect(book.farm.cattle, hasLength(4), reason: 'only the last button saves');
    for (final words in ['Did 0017 die?', 'Calving', 'Yesterday', 'Found at the gate', '4 to 3']) {
      expect(find.text(words), findsWidgets);
    }
    await savePicture(tester, 'animal-jobs-death-look');
    store.fails = true;
    await tapOn(tester, 'Yes, 0017 died');
    expect(find.textContaining('Not saved'), findsOneWidget);
    store.fails = false;
    await tapOn(tester, 'Yes, 0017 died');
    expect(find.text('0017 left the herd'), findsOneWidget);
    expect([for (final one in book.farm.cattle) one.tag], ['17', '18', '204']);
    expect(
      leftWords(book.farm, book.farm.gone.single, today: today),
      'Died yesterday, calving, Found at the gate',
    );

    await tapOn(tester, 'Undo');
    expect(book.farm.cattle, hasLength(4));
    expect(animal(book, '0017').left, isNull);
  });

  testWidgets('a bull does not die of calving', (tester) async {
    final book = await smallFarm(MemoryStore());
    await openCard(tester, book, '204');
    await tapOn(tester, 'Death');
    expect(find.text('Calving'), findsNothing);
    expect(find.text('Predator'), findsOneWidget);
  });

  testWidgets('an animal that died keeps its card, and can come back later', (tester) async {
    final book = await smallFarm(MemoryStore());
    await book.recordDeath(animal(book, '18').id, cause: 'illness', on: today.plus(-10));
    await openCard(tester, book, '18');
    expect(find.text('Died 25 Dec, illness'), findsOneWidget);
    expect(find.text('Joined the herd'), findsOneWidget);
    for (final job in ['Treat', 'New tag', 'Change group', 'Death', 'Add']) {
      expect(find.text(job), findsNothing);
    }
    await savePicture(tester, 'animal-jobs-left');
    await tapOn(tester, 'Put back in the herd');
    expect(find.text('18 is back in the herd'), findsOneWidget);
    expect(book.farm.cattle, hasLength(4));
    await tapOn(tester, 'Undo');
    expect(book.farm.gone.single.tag, '18');
  });

  testWidgets('a sale says to whom, and a worker can not put the animal back', (tester) async {
    final book = await smallFarm(MemoryStore());
    await book.sellCattle([animal(book, '18').id], to: 'auction', buyer: 'Karoo Auctions', cents: 1450000);
    await becomeWorker(book);
    await openCard(tester, book, '18');
    expect(find.text('Sold today, to Karoo Auctions, R 14 500'), findsOneWidget);
    expect(find.text('Put back in the herd'), findsNothing);
  });

  testWidgets('a form closes itself when another phone sold the animal meanwhile', (tester) async {
    final book = await smallFarm(MemoryStore());
    await openCard(tester, book, '18');
    await tapOn(tester, 'Death');
    await tapOn(tester, 'Illness');
    await book.sellCattle([animal(book, '18').id], to: 'farmer', buyer: 'A neighbour');
    await tester.pumpAndSettle();
    expect(find.textContaining('Record the death'), findsNothing);
    expect(find.text('Sold today, to A neighbour'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('birth and sell open their own page, and Undo stands on the page below', (tester) async {
    final book = await smallFarm(MemoryStore());
    await openCard(tester, book, '0017');
    await savePicture(tester, 'animal-jobs-card-all');
    await tapOn(tester, 'Birth');
    expect(find.text('Choose heifer or bull'), findsOneWidget);
    await tapOn(tester, 'Heifer');
    await tapOn(tester, 'Save heifer calf for 0017');
    expect(book.farm.cattle, hasLength(5));
    await tapOn(tester, 'Undo');
    expect(book.farm.cattle, hasLength(4));

    await tapOn(tester, 'Open');
    await tapOn(tester, 'Sell');
    await tapOn(tester, 'Farmer');
    await tester.enterText(find.byType(TextField).first, 'A neighbour');
    await tester.pumpAndSettle();
    await tapOn(tester, 'Sell 0017');
    await tapOn(tester, 'Yes, sold');
    expect([for (final one in book.farm.cattle) one.tag], ['17', '18', '204'], reason: 'only 0017 is sold');
    await tapOn(tester, 'Undo');
    expect(book.farm.cattle, hasLength(4));
  });

  testWidgets('no birth for a bull, no sale by a worker, neither for one that is missing', (tester) async {
    final book = await smallFarm(MemoryStore());
    await openCard(tester, book, '204');
    expect(find.text('Birth'), findsNothing);
    expect(find.text('Sell'), findsOneWidget);
    await book.markMissing([animal(book, '18').id]);
    await openCard(tester, book, '18');
    expect(find.text('Birth'), findsNothing);
    expect(find.text('Sell'), findsNothing);
    await becomeWorker(book);
    await openCard(tester, book, '0017');
    expect(find.text('Birth'), findsOneWidget);
    expect(find.text('Sell'), findsNothing);
  });
}
