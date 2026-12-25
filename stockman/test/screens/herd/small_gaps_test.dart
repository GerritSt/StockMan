import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/farm/treatment.dart';
import 'package:stockman/screens/herd/animal_card.dart';
import 'package:stockman/screens/herd/herd_list.dart';
import 'package:stockman/screens/herd/herd_page.dart';
import 'package:stockman/screens/look/ear_tag.dart';

import '../../pictures.dart';
import '../app_test.dart' show button, designFarm, goTo, openApp;
import '../farm/open_farm.dart';
import '../together/two_phones.dart' show TwoPhones;

/// Small things that were missing on the Herd page: finding an old tag, changing a camp, and seeing Undo and
/// the cattle that have no group yet.
void main() {
  setUpAll(loadFonts);

  /// What the list says, row by row: the tag, and the older tag below it.
  List<String> found(WidgetTester tester) => [
    for (final row in find.byType(HerdRow).evaluate())
      [
        for (final tag in tester.widgetList<EarTag>(
          find.descendant(of: find.byWidget(row.widget), matching: find.byType(EarTag)),
        ))
          tag.tag,
        if ((row.widget as HerdRow).was case final was?) 'was $was',
      ].join(' '),
  ];

  testWidgets('an old tag finds the animal, after whoever carries that number now', (tester) async {
    onPhone(tester);
    await openApp(
      tester,
      fill: (book) async {
        await book.addCattle([
          for (final tag in ['0014', '17', '140', 'B-04']) NewAnimal(tag: tag, colour: 'blue', kind: 'cow'),
        ]);
        String idOf(String tag) => book.farm.cattle.singleWhere((one) => one.tag == tag).id;
        await book.changeTag(idOf('0014'), tag: '205', colour: 'green', reason: 'Lost');
        await book.changeTag(idOf('17'), tag: '206', colour: 'green', reason: 'Lost');
        await book.changeTag(idOf('B-04'), tag: '207', colour: 'green', reason: 'Lost');
        await book.addCattle([const NewAnimal(tag: '17', colour: 'yellow', kind: 'heifer')]);
      },
    );
    await goTo(tester, 'Herd');
    await tester.tap(find.byTooltip('Find a tag number').hitTestable());
    await tester.pumpAndSettle();
    for (final (typed, rows) in [
      ('0014', ['205 was 0014']),
      ('17', ['17', '206 was 17']),
      ('14', ['140', '205 was 0014']),
      ('b-04', ['207 was B-04']),
      ('20', ['205', '206', '207']),
    ]) {
      await tester.enterText(find.byType(TextField), typed);
      await tester.pumpAndSettle();
      expect(found(tester), rows, reason: typed);
    }
    await tester.enterText(find.byType(TextField), '17');
    await tester.pumpAndSettle();
    expect(find.text('Was 17'), findsOneWidget);
    await savePicture(tester, 'small-gaps-old-tag');
  });

  group('a camp', () {
    Future<void> open(WidgetTester tester, {double width = 360, double text = 1}) async {
      onPhone(tester, width: width, height: width == 320 ? 600 : 780, text: text);
      await openApp(
        tester,
        fill: (book) async {
          await designFarm(book);
          await book.addCamp('Dam');
        },
      );
      await goTo(tester, 'Herd');
      await tester.tap(find.byTooltip('Groups and camps'));
      await tester.pumpAndSettle();
      await tapOn(tester, find.text('Change a camp'));
    }

    testWidgets('gets another name, and its groups stay in it', (tester) async {
      await open(tester);
      await savePicture(tester, 'small-gaps-change-a-camp');
      await tapOn(tester, find.text('Valley').last);
      expect(tester.widget<FilledButton>(button('Type another name')).onPressed, isNull);
      expect(find.text('Group 2 stands here, so this camp can\'t be removed.'), findsOneWidget);
      await savePicture(tester, 'small-gaps-one-camp');
      await tester.enterText(find.byType(TextField), 'dam');
      await tester.pump();
      expect(tester.widget<FilledButton>(button('Dam is already a camp')).onPressed, isNull);
      await tester.enterText(find.byType(TextField), 'Low Valley');
      await tester.pump();
      await tapOn(tester, button('Call it Low Valley'));
      expect(find.text('Valley is now Low Valley'), findsOneWidget);
      final farm = bookOf(tester).farm;
      expect(farm.campName(farm.groups[1].camp), 'Low Valley');
    });

    testWidgets('goes only when it is empty', (tester) async {
      await open(tester);
      await tapOn(tester, find.text('Dam'));
      await tapOn(tester, find.text('Remove Dam'));
      expect(find.text('Dam is removed'), findsOneWidget);
      expect(bookOf(tester).farm.camps, hasLength(6));
    });

    for (final (width, text) in [(320.0, 1.3), (360.0, 1.3)]) {
      testWidgets('can be changed at $width wide with text $text times', (tester) async {
        await open(tester, width: width, text: text);
        await tapOn(tester, find.text('South').last);
        tester.view.viewInsets = const FakeViewPadding(bottom: 250 * 2);
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'Far South');
        await tester.pumpAndSettle();
        await tapOn(tester, button('Call it Far South'));
        expect(find.text('South is now Far South'), findsOneWidget);
      });
    }
  });

  for (final (width, text) in [(360.0, 1.0), (320.0, 1.0), (320.0, 1.3)]) {
    testWidgets('Undo stands above Add cattle, and new cattle are in sight, at $width and $text', (
      tester,
    ) async {
      onPhone(tester, width: width, height: width == 320 ? 600 : 780, text: text);
      await openApp(tester, fill: designFarm);
      await goTo(tester, 'Herd');
      await tester.drag(find.byType(HerdRow).first, const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(find.text('5 without a group').hitTestable(), findsNothing);

      await tester.tap(find.byTooltip('Add cattle').hitTestable());
      await tester.pumpAndSettle();
      await tapOn(tester, find.text('Bought'));
      final add = find.byType(TextField);
      expect(add, findsWidgets);
      final page = tester.element(add.first), pages = Navigator.of(page), book = bookOf(tester);
      final bought = await book.buyCattle([
        const NewAnimal(tag: '9001', colour: 'blue', kind: 'cow'),
      ], from: 'A neighbour');
      expect(bought.kind, 'bought');
      ScaffoldMessenger.of(page).showSnackBar(
        SnackBar(
          content: const Text('9001 added'),
          action: SnackBarAction(label: 'Undo', onPressed: () {}),
        ),
      );
      pages.pop();
      await tester.pumpAndSettle();
      expect(find.text('6 without a group').hitTestable(), findsOneWidget);
      final undo = tester.getRect(find.widgetWithText(SnackBar, '9001 added').hitTestable());
      final plus = tester.getRect(find.byTooltip('Add cattle').hitTestable());
      expect(tester.getRect(find.text('Undo')).overlaps(plus), isFalse);
      expect(undo.bottom, lessThanOrEqualTo(plus.top + 16), reason: 'the bar has room of its own below it');
      await savePicture(tester, 'small-gaps-undo-${width.round()}-$text');
    });
  }

  testWidgets('a sale before a slaughter date that nobody knew is told on Farm and on the card', (
    tester,
  ) async {
    final two = await TwoPhones.start(), anna = two.anna, ben = two.ben;
    await two.loseSignal();
    final sold = anna.animal('0017').id;
    await ben.book.treat(sold, problem: 'Lame', medicine: 'New LA', given: 6000, noSlaughter: 14);
    await anna.book.sellCattle([sold], to: 'auction', buyer: 'Karoo Auctions');
    await two.connect();
    await two.show(tester, anna);
    final warning = find.textContaining(
      '0017 was sold to Karoo Auctions, but may not be slaughtered up to and including',
    );
    expect(warning.hitTestable(), findsOneWidget);
    await savePicture(tester, 'watch-over-sold-too-early');
    await tapOn(tester, find.text('OK').hitTestable());
    expect(warning, findsNothing);

    openAnimal(tester.element(find.byType(HerdPage, skipOffstage: false)), sold);
    await tester.pumpAndSettle();
    expect(warning.hitTestable(), findsOneWidget, reason: 'the card says it as long as it is true');
    await savePicture(tester, 'watch-over-card-of-a-sold-animal');
    await tapOn(tester, find.byTooltip('Close').hitTestable());
    await two.end(tester);
  });
}
