import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/farm/treatment.dart';
import 'package:stockman/screens/herd/in_and_out/sell.dart';
import 'package:stockman/screens/herd/in_and_out/slaughter_dates.dart';

import '../../../pictures.dart';
import '../../../stand_ins.dart';
import '../herd_page_test.dart' show sampleFarm;
import '../on_farm.dart';
import 'forms.dart';

/// Treats an animal with a medicine after which it may not be slaughtered for some days.
Future<void> _treat(FarmBook book, String tag, int days) => book.treat(
  tagged(book, tag).id,
  problem: 'Eye',
  medicine: 'Sample $days',
  given: 5000,
  noSlaughter: days,
);

void main() {
  setUpAll(loadFonts);

  Future<void> openFor(WidgetTester tester, FarmBook book, List<String> tags) => openOnFarm(
    tester,
    book,
    (context) => openSell(context, [for (final tag in tags) tagged(book, tag).id]),
  );

  testWidgets('cattle are ticked, leave with their buyer and price, and come back with Undo', (tester) async {
    final book = await sampleFarm(), before = book.farm.cattle.length;
    await openOnFarm(tester, book, openSell);
    expect(find.text('Cattle to sell'), findsOneWidget);
    await tapOn(tester, '0008');
    await tapOn(tester, '0011');
    await savePicture(tester, 'cattle-in-out-pages-sell-0');
    await tapOn(tester, 'Use 2 cattle');
    expect(isOff(tester, 'Choose who it is sold to'), isTrue);
    await tapOn(tester, 'Auction');
    expect(isOff(tester, 'Enter the name of the buyer'), isTrue);
    await fillIn(tester, 'Name', 'Sample Auctions');
    await fillIn(tester, 'Total price', '14,500');
    expect(isOff(tester, 'Check the price'), isTrue);
    await fillIn(tester, 'Total price', '31 000');
    await savePicture(tester, 'cattle-in-out-pages-sell-1');

    await tapOn(tester, 'Sell 2 cattle');
    expect(find.text('2 cattle sold?'), findsOneWidget);
    expect(find.text('$before to ${before - 2}'), findsOneWidget);
    await savePicture(tester, 'cattle-in-out-pages-sell-2');
    expect(book.farm.cattle, hasLength(before));
    final id = tagged(book, '0008').id;
    await tapOn(tester, 'Yes, sold');
    expect(find.text('2 cattle sold'), findsOneWidget);
    final sold = book.farm.history(id).last;
    expect(book.farm.has(id), isFalse);
    expect(
      (sold.kind, sold.data['to'], sold.data['buyer'], sold.data['cents'], sold.data['early']),
      ('sold', 'auction', 'Sample Auctions', 3100000, null),
    );
    await undoIt(tester);
    expect(book.farm.cattle, hasLength(before));
  });

  testWidgets('an abattoir before the slaughter date needs a tick, for exactly those cattle', (tester) async {
    final book = await sampleFarm();
    await _treat(book, '0008', 21);
    await _treat(book, '0014', 28);
    await openFor(tester, book, ['0008', '0011']);
    final until = find.textContaining('0008: no slaughter up to and including');
    expect(until, findsOneWidget, reason: 'every buyer has to know');
    await fillIn(tester, 'Name', 'Sample Abattoir');
    await tapOn(tester, 'Farmer');
    expect(isOff(tester, 'Sell 2 cattle'), isFalse);
    await tapOn(tester, 'Abattoir');
    expect(isOff(tester, 'Check the slaughter date'), isTrue);
    await tapOn(tester, 'Sell before that date anyway');
    expect(isOff(tester, 'Sell 2 cattle'), isFalse);
    await savePicture(tester, 'cattle-in-out-pages-sell-3');

    // One more that is too early asks again.
    await tapOn(tester, 'Change the cattle');
    await tapOn(tester, '0014');
    await tapOn(tester, 'Use 3 cattle');
    expect(isOff(tester, 'Check the slaughter date'), isTrue);
    await tapOn(tester, 'Sell before that date anyway');
    // And so does another buyer in between.
    await tapOn(tester, 'Auction');
    await tapOn(tester, 'Abattoir');
    expect(isOff(tester, 'Check the slaughter date'), isTrue);
    await tapOn(tester, 'Sell before that date anyway');
    await tapOn(tester, 'Sell 3 cattle');
    expect(find.descendant(of: find.byType(BottomSheet), matching: until), findsOneWidget);
    await savePicture(tester, 'cattle-in-out-pages-sell-4');
    final early = [tagged(book, '0008').id, tagged(book, '0014').id];
    await tapOn(tester, 'Yes, sold');
    expect(book.farm.history(early.first).last.data['early'], early);
  });

  test('the slaughter dates stand in order, with the cattle of one day together', () async {
    final book = await sampleFarm();
    await _treat(book, '0008', 28);
    await _treat(book, '0011', 10);
    await _treat(book, '0014', 28);
    final all = [for (final animal in book.farm.cattle) animal.id], today = book.today;
    final lines = slaughterLines(book.farm, all, on: today, today: today);
    expect(lines.first, startsWith('0011: no slaughter up to and including '));
    expect(lines.last, startsWith('0008, 0014: no slaughter up to and including '));
    expect(slaughterLines(book.farm, all, on: today.plus(40), today: today), isEmpty);
  });

  testWidgets('nothing filled in is lost when the phone is full, or when someone goes back', (tester) async {
    final store = MemoryStore(), book = await smallFarm(store), before = book.farm.cattle.length;
    await openFor(tester, book, ['0017']);
    await tapOn(tester, 'Farmer');
    await fillIn(tester, 'Name', 'A neighbour');
    await tapOn(tester, 'Sell 0017');
    store.fails = true;
    await tapOn(tester, 'Yes, sold');
    expect(find.text('Not saved. Try again.'), findsOneWidget);
    expect(book.farm.cattle, hasLength(before));
    await tapOn(tester, 'Not yet');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('The sale is not saved'), findsOneWidget);
    await tapOn(tester, 'Close without saving');
    expect(find.text('Open'), findsOneWidget);
    expect(book.farm.cattle, hasLength(before));
  });

  testWidgets('one that left the herd meanwhile is not sold again', (tester) async {
    final book = await sampleFarm();
    await openFor(tester, book, ['0008']);
    await tapOn(tester, 'Farmer');
    await fillIn(tester, 'Name', 'A neighbour');
    await book.recordDeath(tagged(book, '0008').id, cause: 'Lightning');
    await tester.pumpAndSettle();
    expect(isOff(tester, 'Choose the cattle'), isTrue);
  });

  testWidgets('a worker can not sell, and it fits on a very small phone with large letters', (tester) async {
    final book = await sampleFarm();
    await _treat(book, '0008', 21);
    final ids = [
      for (final tag in ['0008', '0011']) tagged(book, tag).id,
    ];
    await openOnFarm(tester, book, (context) => openSell(context, ids), width: 320, height: 600, text: 1.3);
    await tapOn(tester, 'Abattoir');
    await savePicture(tester, 'cattle-in-out-pages-small-sell');
    await fillIn(tester, 'Name', 'Sample Abattoir');
    await tapOn(tester, 'Sell before that date anyway');
    await tapOn(tester, 'Sell 2 cattle');
    await savePicture(tester, 'cattle-in-out-pages-small-sell-2');
    await tapOn(tester, 'Not yet');
    await becomeWorker(book);
    await tester.pumpAndSettle();
    expect(isOff(tester, "You can't do this on this farm"), isTrue);
    expect(tester.takeException(), isNull);
  });
}
