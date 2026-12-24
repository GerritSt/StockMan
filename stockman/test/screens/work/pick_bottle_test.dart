import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/jobs/vaccinate.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/farm/farm_book.dart';

import '../../pictures.dart';
import 'session_page_test.dart';

/// A finished session, so that Sample Vaccine with batch 007 was used before.
Future<void> usedBefore(FarmBook book, {String expires = '2027-05'}) async {
  final id = await startBoth(book, expires: expires);
  await book.finishSession(id, reason: 'Another day');
}

/// Opens the popup from the page of a new session.
Future<void> openBottles(WidgetTester tester) async {
  await tap(tester, 'Start new session');
  await tap(tester, 'Group 2');
  await tap(tester, 'Vaccinate');
  // With large letters the bottle comes below the bottom of the page.
  final page = find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first;
  await tester.scrollUntilVisible(find.text('Choose the bottle'), 100, scrollable: page);
  await tap(tester, 'Choose the bottle');
}

Future<void> fillIn(WidgetTester tester, String name, String text) async {
  final all = find.byType(TextField);
  final wanted = find.byWidgetPredicate((one) => one is Semantics && one.properties.label == name);
  final into = find.descendant(of: wanted, matching: all);
  await tester.ensureVisible(into);
  await tester.enterText(into, text);
  await tester.pumpAndSettle();
}

Future<void> pick(WidgetTester tester, String menu, String choice) async {
  final open = find.ancestor(of: find.text(menu), matching: find.byType(DropdownButtonFormField<int>));
  await tester.ensureVisible(open);
  await tester.tap(open);
  await tester.pumpAndSettle();
  await tap(tester, choice);
}

/// The bottle of the session that starts with what was picked.
Future<Bottle> startWithIt(WidgetTester tester) async {
  await tap(tester, 'Use this bottle');
  await tap(tester, 'Start with 5 cattle');
  return sessionOf(tester).bottle(const Vaccinate())!;
}

void main() {
  setUpAll(loadFonts);

  testWidgets('a new vaccine asks for all of the label, and is in the list next time', (tester) async {
    onPhone(tester);
    await openWork(tester);
    await openBottles(tester);
    expect(find.text('New vaccine'), findsOneWidget, reason: 'nothing was used before');
    await fillIn(tester, 'Product', 'Sample Vaccine 2');
    await fillIn(tester, 'Batch', '0042');
    await pick(tester, 'Month', 'Jun');
    await pick(tester, 'Year', '2028');
    await fillIn(tester, 'Give, ml', '2,5');
    await fillIn(tester, 'Youngest, months', '3');
    expect(canTap(tester, 'Fill in the vaccine bottle'), isFalse, reason: 'the days are still missing');
    await fillIn(tester, 'Days no slaughter', '0');
    expect(canTap(tester, 'Compare the bottle'), isFalse);
    for (final words in ['Batch 0042', 'Jun 2028', '2.5 ml each', 'From 3 months']) {
      expect(find.text(words), findsOneWidget);
    }
    await tap(tester, 'It matches the bottle');

    // Any change must be compared again.
    await fillIn(tester, 'Batch', '0043');
    expect(canTap(tester, 'Compare the bottle'), isFalse);
    await tap(tester, 'It matches the bottle');
    final bottle = await startWithIt(tester);
    expect((bottle.name, bottle.batch, bottle.expires), ('Sample Vaccine 2', '0043', '2028-06'));
    expect((bottle.label.dose, bottle.label.perKg), (2500, null));
    expect((bottle.label.youngest, bottle.label.noSlaughter), (3, 0));
    final farm = bookOf(tester).farm;
    expect(farm.productsFor(const Vaccinate()).single.lastBottle!.batch, '0043');
  });

  testWidgets('another bottle of the same vaccine only asks for the batch and expiry', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: usedBefore);
    await openBottles(tester);
    expect(find.text('Batch 007, expires May 2027', findRichText: true), findsOneWidget);
    await tap(tester, 'Sample Vaccine');
    await tap(tester, 'It is another bottle');
    expect(find.byType(TextField), findsOneWidget);
    await fillIn(tester, 'Batch', '008');
    await pick(tester, 'Month', 'Jul');
    await pick(tester, 'Year', '2027');
    await tap(tester, 'It matches the bottle');
    final bottle = await startWithIt(tester);
    expect((bottle.batch, bottle.expires, bottle.label.dose), ('008', '2027-07', 2000));
    expect(bookOf(tester).farm.productsFor(const Vaccinate()), hasLength(1));
  });

  testWidgets('a changed label is kept for the next time', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: usedBefore);
    await openBottles(tester);
    await tap(tester, 'Sample Vaccine');
    await tap(tester, 'Change');
    await fillIn(tester, 'Give, ml', '1');
    await fillIn(tester, 'For every, kg', '50');
    expect(find.text('1 ml for every 50 kg'), findsOneWidget);
    await tap(tester, 'It matches the bottle');
    final bottle = await startWithIt(tester);
    expect((bottle.label.dose, bottle.label.perKg, bottle.batch), (1000, 50, '007'));
    expect(bookOf(tester).farm.productsFor(const Vaccinate()).single.label.perKg, 50);
  });

  testWidgets('an expired bottle warns and can still be used', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: (book) => usedBefore(book, expires: '2026-09'));
    await openBottles(tester);
    expect(find.text('Batch 007, expired Sep 2026', findRichText: true), findsOneWidget);
    await tap(tester, 'Sample Vaccine');
    expect(find.text('This bottle has expired. Check with your vet.'), findsOneWidget);
    await tap(tester, 'It matches the bottle');
    await tap(tester, 'Use this bottle');
    expect(find.text('Expired'), findsOneWidget);
    expect(canTap(tester, 'Start with 5 cattle'), isTrue);
  });

  testWidgets('a name that is already used and a phone that is full say so', (tester) async {
    onPhone(tester);
    final store = await openWork(tester, fill: usedBefore);
    await openBottles(tester);
    await tap(tester, 'A new vaccine');
    await fillIn(tester, 'Product', 'sample vaccine');
    await fillIn(tester, 'Batch', '1');
    await pick(tester, 'Month', 'Jun');
    await pick(tester, 'Year', '2028');
    await fillIn(tester, 'Give, ml', '2');
    await fillIn(tester, 'Days no slaughter', '0');
    await tap(tester, 'It matches the bottle');
    await tap(tester, 'Use this bottle');
    expect(find.text('This name is already used.'), findsOneWidget);
    await fillIn(tester, 'Product', 'Sample Vaccine 2');
    await tap(tester, 'It matches the bottle');
    store.fails = true;
    await tap(tester, 'Use this bottle');
    expect(find.text('Not saved. Try again.'), findsOneWidget);
    store.fails = false;
    await tap(tester, 'Use this bottle');
    expect(find.text('Sample Vaccine 2, batch 1'), findsOneWidget);
  });

  testWidgets('back goes to the list, and closing picks nothing', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: usedBefore);
    await openBottles(tester);
    await tap(tester, 'Sample Vaccine');
    await tap(tester, 'It matches the bottle');
    await tester.tap(find.byTooltip('Back').last);
    await tester.pumpAndSettle();
    expect(find.text('Used before'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(canTap(tester, 'Choose the vaccine bottle'), isFalse);
  });

  for (final (width, height, text, name) in [(360.0, 780.0, 1.0, ''), (320.0, 600.0, 1.3, '-small')]) {
    testWidgets('pictures at $width wide with text $text times', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      debugDisableShadows = false;
      Future<void> picture(String what) => savePicture(tester, 'group-session-$what$name');
      await openWork(tester, fill: usedBefore);
      await openBottles(tester);
      await picture('vaccines');
      await tap(tester, 'A new vaccine');
      await picture('new-vaccine');
      await tester.tap(find.byTooltip('Back').last);
      await tester.pumpAndSettle();
      await tap(tester, 'Sample Vaccine');
      await picture('same-bottle');
      await tap(tester, 'It is another bottle');
      await picture('new-bottle');
      await tester.tap(find.byTooltip('Back').last);
      await tester.pumpAndSettle();
      await tap(tester, 'Sample Vaccine');
      await tap(tester, 'It matches the bottle');
      await tap(tester, 'Use this bottle');
      await tap(tester, 'Weigh');
      await tester.drag(find.byType(ListView), const Offset(0, -900));
      await picture('ready');
      debugDisableShadows = true;
    });
  }
}
