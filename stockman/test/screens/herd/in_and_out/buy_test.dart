import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/screens/herd/in_and_out/buy.dart';
import 'package:stockman/screens/herd/in_and_out/price.dart';

import '../../../pictures.dart';
import '../../../stand_ins.dart';
import '../herd_page_test.dart' show sampleFarm;
import '../on_farm.dart';
import 'forms.dart';

final _tag = find.widgetWithText(TextField, 'Tag number');

Future<void> _add(WidgetTester tester, String tag) async {
  await tester.ensureVisible(_tag);
  await tester.enterText(_tag, tag);
  await tester.pumpAndSettle();
  await tapOn(tester, find.widgetWithText(OutlinedButton, 'Add'));
}

void main() {
  setUpAll(loadFonts);

  test('a price is read as farmers write it, and never guessed', () {
    for (final (typed, cents) in [
      ('14500', 1450000),
      ('R 14 500', 1450000),
      ('14500,5', 1450050),
      ('14500.05', 1450005),
      // It can be fourteen rand fifty or fourteen thousand five hundred.
      ('14.500', null),
      ('14,500', null),
      ('0', null),
      ('-5', null),
      ('ten', null),
      ('', null),
    ]) {
      expect(centsOf(typed), cents, reason: typed);
    }
  });

  testWidgets(
    'two cattle from one seller join a group, with the number before saving, and go again with Undo',
    (tester) async {
      final book = await sampleFarm(), before = book.farm.cattle.length;
      await openOnFarm(tester, book, openBuy);
      expect(isOff(tester, 'Add the cattle'), isTrue);
      await savePicture(tester, 'cattle-in-out-pages-buy-0');

      await tester.enterText(_tag, '0450');
      await tester.pumpAndSettle();
      expect(isOff(tester, 'Choose the kind for 0450'), isTrue);
      await tapOn(tester, 'Heifer');
      // It was typed and not added. It may not be forgotten.
      expect(isOff(tester, 'Tap Add for 0450'), isTrue);
      await tapOn(tester, find.widgetWithText(OutlinedButton, 'Add'));
      await _add(tester, '0451');
      await fillIn(tester, 'Bought from', 'Sample Stud');
      await tapOn(tester, 'Group 2');
      await fillIn(tester, 'Total price', '28 500');
      await savePicture(tester, 'cattle-in-out-pages-buy-1');
      await tapOn(tester, 'Add 2 cattle to Group 2');
      expect(find.text('Add 2 cattle?'), findsOneWidget);
      expect(find.text('$before to ${before + 2}'), findsOneWidget);
      expect(find.text('R 28 500'), findsOneWidget);
      await savePicture(tester, 'cattle-in-out-pages-buy-2');
      expect(book.farm.cattle, hasLength(before));

      await tapOn(tester, 'Yes, add them');
      expect(find.text('2 cattle added to Group 2'), findsOneWidget);
      final one = tagged(book, '0450'), bought = book.farm.history(one.id).single;
      expect((one.kind, book.farm.group(one.group!)!.name), ('heifer', '2'));
      expect((bought.kind, bought.data['from'], bought.data['cents']), ('bought', 'Sample Stud', 2850000));
      await undoIt(tester);
      expect(book.farm.cattle, hasLength(before));
    },
  );

  testWidgets('a tag is never used twice, and an animal can be taken off the list', (tester) async {
    final book = await sampleFarm();
    await openOnFarm(tester, book, openBuy);
    await tapOn(tester, 'Cow');
    await _add(tester, '0450');
    for (final (tag, words) in [('0450', '0450 is entered twice'), ('0017', '0017 is already in the herd')]) {
      await tester.enterText(_tag, tag);
      await tester.pumpAndSettle();
      expect(isOff(tester, words), isTrue);
    }
    await tester.enterText(_tag, '');
    await tapOn(tester, 'Remove');
    expect(isOff(tester, 'Add the cattle'), isTrue);
  });

  testWidgets('nothing typed is lost when the phone is full, or when someone goes back', (tester) async {
    final store = MemoryStore(), book = await smallFarm(store), before = book.farm.cattle.length;
    await openOnFarm(tester, book, openBuy);
    await tapOn(tester, 'Cow');
    await _add(tester, '0450');
    await fillIn(tester, 'Bought from', 'Sample Stud');
    await tapOn(tester, 'Add 0450');
    store.fails = true;
    await tapOn(tester, 'Yes, add 0450');
    expect(find.text('Not saved. Try again.'), findsOneWidget);
    expect(book.farm.cattle, hasLength(before));
    await tapOn(tester, 'Not yet');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('The purchase is not saved'), findsOneWidget);
    await tapOn(tester, 'Keep recording');

    store.fails = false;
    await tapOn(tester, 'Add 0450');
    await tapOn(tester, 'Yes, add 0450');
    expect(find.text('0450 added'), findsOneWidget);
    expect(tagged(book, '0450').group, isNull);
  });

  testWidgets('a worker can not buy, and the button says why', (tester) async {
    final book = await sampleFarm();
    await becomeWorker(book);
    await openOnFarm(tester, book, openBuy);
    expect(isOff(tester, "You can't do this on this farm"), isTrue);
  });

  testWidgets('it fits on a very small phone with large letters', (tester) async {
    final book = await sampleFarm();
    await openOnFarm(tester, book, openBuy, width: 320, height: 600, text: 1.3);
    await tapOn(tester, 'Heifer');
    await _add(tester, 'WWWWWWWW');
    await fillIn(tester, 'Bought from', 'A stud with a very long name in the Eastern Free State');
    await savePicture(tester, 'cattle-in-out-pages-small-buy');
    await tapOn(tester, 'Add WWWWWWWW');
    await savePicture(tester, 'cattle-in-out-pages-small-buy-2');
    expect(tester.takeException(), isNull);
  });
}
