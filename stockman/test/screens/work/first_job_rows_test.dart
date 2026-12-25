import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/dose.dart';
import 'package:stockman/farm/jobs/vaccinate.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/farm/take_over.dart';
import 'package:stockman/screens/look/page_bar.dart';

import '../../pictures.dart';
import '../../stand_ins.dart';
import '../start/open_app.dart';
import 'take_over_bar_test.dart' show openPhone, phoneTest, wait;

void main() {
  setUpAll(loadFonts);

  Future<void> openWork(WidgetTester tester, {String start = 'Try a sample farm'}) async {
    await openStockMan(tester, files: MemoryFiles(), account: await anna());
    await tap(tester, start);
    if (start != 'Try a sample farm') {
      await type(tester, 'Name of your farm', 'Sand River');
      await tap(tester, 'Start');
    }
    await tap(tester, 'Work');
  }

  /// Weighs, vaccinates, corrects and finishes, without the screens.
  Future<void> doAllThree(FarmBook book) async {
    const weigh = Weigh(), vaccinate = Vaccinate();
    final product = book.farm.productsFor(vaccinate).first;
    final bottle = Bottle(
      product: product.id,
      name: product.name,
      batch: '007',
      expires: '2027-06',
      label: product.label,
    );
    final id = await book.startSession(
      groups: [book.farm.groups[1].id],
      jobs: const [weigh, vaccinate],
      bottles: {vaccinate.id: bottle},
    );
    final animal = book.farm.session(id)!.animals.first;
    await book.record(id, animal, weigh, {Weigh.grams: 448000});
    await book.record(id, animal, vaccinate, Dose.dataOf(bottle));
    await book.correct(id, animal, weigh, {Weigh.grams: 438000}, reason: 'Entered wrong');
    await book.finishSession(id, reason: 'Only trying it out');
  }

  testWidgets('three small jobs wait on the sample farm, and finding 0017 ticks one off', (tester) async {
    onPhone(tester);
    await openWork(tester);
    // With the lame animal of the sample farm there are four.
    expect(find.text('4'), findsNWidgets(2), reason: 'beside the heading and on the button at the bottom');
    await savePicture(tester, 'first-jobs-work');

    await tap(tester, 'Find 0017');
    await tester.enterText(find.byType(TextField), '0017');
    await tester.pumpAndSettle();
    // The first one is in the list, and the last one is what was typed.
    await tester.tap(find.text('0017').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close search'));
    await tester.pumpAndSettle();
    expect(find.text('Find 0017'), findsNothing);
    expect(find.text('3'), findsNWidgets(2));
  });

  testWidgets('the second one gets a session of Group 2 with both jobs ready', (tester) async {
    onPhone(tester);
    await openWork(tester);
    await tap(tester, 'Weigh and vaccinate Group 2');
    expect(find.text('New session'), findsOneWidget);
    expect(mainButton(tester), ('Choose the vaccine bottle', false));
    expect(find.text('Used before'), findsNothing);
  });

  testWidgets('the number stays on the button at the bottom of the page of a group', (tester) async {
    onPhone(tester);
    await openWork(tester);
    await tap(tester, 'Farm');
    await tap(tester, 'Group 2');
    expect(find.descendant(of: find.byType(PageBar).last, matching: find.text('4')), findsOneWidget);
  });

  phoneTest('after Ben took over the session of Anna, the small job goes on with that one', (tester) async {
    final anna = await openPhone(tester, 'ben');
    final id = anna.book.farm.sessions.first.id;
    await tap(tester, 'Anna is busy with Group 2');
    await tap(tester, 'Take over');
    await tester.tap(find.widgetWithText(FilledButton, 'Take over'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await wait(tester);
    await anna.contact();
    await anna.book.giveUp(id);
    await anna.contact();
    await wait(tester);
    await tap(tester, 'Weigh and vaccinate Group 2');
    expect(find.text('New session'), findsNothing);
    expect(find.text('448'), findsOneWidget, reason: 'the weight that Anna saved');
  });

  testWidgets('after all three it asks once what they think, also after closing the app', (tester) async {
    onPhone(tester);
    final files = MemoryFiles(), account = await anna();
    await openStockMan(tester, files: files, account: account);
    await tap(tester, 'Try a sample farm');
    await tap(tester, 'Work');
    await doAllThree(openFarm(tester));
    await tester.pumpAndSettle();
    expect(find.text('Find 0017'), findsNothing);
    expect(find.text('You tried all three'), findsOneWidget);
    expect(find.text('2'), findsNWidgets(2), reason: 'only the lame animal waits as well');
    await savePicture(tester, 'send-code-tell-us');

    await tap(tester, 'Tell us what you think');
    expect(find.text('Send feedback'), findsOneWidget);
    await tap(tester, 'Cancel');
    expect(find.text('Tell us what you think'), findsNothing);
    expect(find.text('1'), findsNWidgets(2));

    await openStockMan(tester, files: files, account: account);
    await tap(tester, 'Work');
    expect(find.text('Needs attention'), findsOneWidget);
    expect(find.text('Tell us what you think'), findsNothing);
  });

  testWidgets('with a full phone the question still opens, and the row stays', (tester) async {
    onPhone(tester);
    final files = MemoryFiles();
    await openStockMan(tester, files: files, account: await anna());
    await tap(tester, 'Try a sample farm');
    await tap(tester, 'Work');
    await doAllThree(openFarm(tester));
    await tester.pumpAndSettle();
    files.stores.values.single.fails = true;
    await tap(tester, 'Tell us what you think');
    expect(find.text('Send feedback'), findsOneWidget);
    await tap(tester, 'Cancel');
    expect(find.text('Tell us what you think'), findsOneWidget);
  });

  testWidgets('a farm of your own has no small jobs', (tester) async {
    onPhone(tester);
    await openWork(tester, start: 'Start with my own cattle');
    expect(find.text('Find 0017'), findsNothing);
    expect(find.text('Nothing needs attention'), findsOneWidget);
  });

  for (final (width, height, text) in phones) {
    testWidgets('the small jobs fit at $width by $height with text $text times', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      await openWork(tester);
      expect(find.text('Find 0017'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
