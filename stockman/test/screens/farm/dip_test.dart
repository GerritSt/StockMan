import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/attention.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/whole_group.dart';

import '../../pictures.dart';
import '../start/open_app.dart' show mainButton, phones, tap, type;
import '../work/session_page_test.dart' show idOf, openWork;
import 'open_farm.dart';

/// Group 1 has only 204. Group 2 has 0011, 0017, 17, 44 and N-02.
void main() {
  setUpAll(loadFonts);

  Future<void> withDip(FarmBook book) => book.saveProduct(
    name: 'Sample Dip',
    label: const Label(job: Use.dip, noSlaughter: 7),
  );

  Day? until(WidgetTester tester, String tag) {
    final book = bookOf(tester);
    return book.farm.animal(idOf(book, tag))!.noSlaughterUntil;
  }

  for (final (width, height, text) in phones) {
    testWidgets('a dip of two groups, without the one that was not dipped, $width by $height at $text', (
      tester,
    ) async {
      onPhone(tester, width: width, height: height, text: text);
      await openWork(
        tester,
        fill: (book) async {
          await withDip(book);
          await book.markMissing([idOf(book, '17')]);
        },
      );
      final book = bookOf(tester), today = book.today;
      await tap(tester, 'Dip');
      expect(mainButton(tester), ('Choose the groups', false));
      await tap(tester, 'Group 1');
      await tap(tester, 'Group 2');
      expect(find.text('Missing, so left out'), findsOneWidget);
      expect(mainButton(tester), ('Choose the product', false));
      await tap(tester, 'Sample Dip');
      expect(find.text('7'), findsOneWidget, reason: 'the days of last time');
      expect(mainButton(tester), ('Dip 5 cattle', true));
      if (width == 360 && text == 1) await savePicture(tester, 'dip-count-attention-dip');
      if (width == 320 && text == 1.3) await savePicture(tester, 'dip-count-attention-dip-small');

      await tap(tester, 'Nobody');
      await tapOn(tester, find.text('0011'));
      await tap(tester, '1 animal not dipped');
      await tap(tester, 'Dip 4 cattle');
      expect(find.text('4 cattle dipped?'), findsOneWidget);
      expect(find.text('Group 1, Group 2'), findsOneWidget);
      if (width == 360 && text == 1) await savePicture(tester, 'dip-count-attention-dip-sure');
      expect(until(tester, '0017'), isNull, reason: 'nothing is saved before the yes');
      await tap(tester, 'Yes, dipped');

      expect(find.text('Work'), findsWidgets);
      expect(find.text('4 cattle dipped'), findsOneWidget);
      expect([
        for (final tag in ['204', '0017', '44', 'N-02']) until(tester, tag),
      ], everyElement(today.plus(7)));
      expect((until(tester, '0011'), until(tester, '17')), (null, null));
      expect(book.farm.records.last.data['notDipped'], [idOf(book, '0011')]);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(until(tester, '0017'), isNull);
    });
  }

  testWidgets('a product that is not in the list is typed, and is there next time', (tester) async {
    onPhone(tester);
    await openWork(tester);
    await tap(tester, 'Dip');
    await tap(tester, 'Group 2');
    expect(mainButton(tester), ('Type the product', false));
    await type(tester, 'Name', 'New Dip');
    expect(mainButton(tester), ('Enter the days no slaughter', false));
    await type(tester, 'No slaughter', '0');
    await tap(tester, 'Yesterday');
    await tap(tester, 'Dip 5 cattle');
    expect(find.text('0 days'), findsOneWidget);
    await tap(tester, 'Yes, dipped');
    final book = bookOf(tester);
    expect((until(tester, '0017'), book.farm.records.last.on), (null, book.today.plus(-1)));

    await tap(tester, 'Dip');
    await tap(tester, 'New Dip');
    expect(find.text('As last time. Check the label.'), findsOneWidget);
  });

  testWidgets('a dip never makes a slaughter date earlier', (tester) async {
    onPhone(tester);
    late Day later;
    await openWork(
      tester,
      fill: (book) async {
        await withDip(book);
        await book.dip([book.farm.animal(idOf(book, '0017'))!.group!], medicine: 'Long Dip', noSlaughter: 60);
        later = book.today.plus(60);
      },
    );
    await tap(tester, 'Dip');
    await tap(tester, 'Group 2');
    await tap(tester, 'Sample Dip');
    await tap(tester, 'Dip 5 cattle');
    await tap(tester, 'Yes, dipped');
    expect(until(tester, '0017'), later);
  });

  testWidgets('when the phone can not save, everything that was filled in stays', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: withDip);
    await tap(tester, 'Dip');
    await tap(tester, 'Group 2');
    await tap(tester, 'Sample Dip');
    await tap(tester, 'Dip 5 cattle');
    final store = storeOf(tester), before = store.own.length;
    store.fails = true;
    await tap(tester, 'Yes, dipped');
    expect(find.text('Not saved. Try again.'), findsOneWidget);
    store.fails = false;
    await tester.tap(find.text('Yes, dipped'));
    await tester.tap(find.text('Yes, dipped'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(store.own, hasLength(before + 1), reason: 'two quick taps save once');
  });

  testWidgets('going back asks first, but only when something was filled in', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: withDip);
    await tap(tester, 'Dip');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Dip cattle'), findsNothing);

    await tap(tester, 'Dip');
    await tap(tester, 'Group 2');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('The dip is not saved'), findsOneWidget);
    await tap(tester, 'Keep recording');
    expect(mainButton(tester), ('Choose the product', false));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, 'Close without saving');
    expect(find.text('Dip cattle'), findsNothing);
  });

  testWidgets('a worker dips from the Work page, and from no page can change the herd', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: withDip, profile: Profile.worker);
    for (final words in ['Move a group', 'Buy cattle', 'Sell cattle']) {
      expect(find.text(words), findsNothing);
    }
    for (final words in ['Count', 'Birth']) {
      expect(find.text(words), findsOneWidget);
    }
    await savePicture(tester, 'dip-count-attention-worker');
    await tap(tester, 'Dip');
    await tap(tester, 'Group 2');
    await tap(tester, 'Sample Dip');
    await tap(tester, 'Dip 5 cattle');
    await tap(tester, 'Yes, dipped');
    expect(until(tester, '0017'), isNotNull);
    expect(find.text('Group 2 dipped'), findsOneWidget, reason: 'it stands under My work today');
  });
}
