import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../pictures.dart';
import '../../stand_ins.dart';
import '../start/open_app.dart';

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

  testWidgets('three small jobs wait on the sample farm, and finding 0017 ticks one off', (tester) async {
    onPhone(tester);
    await openWork(tester);
    expect(find.text('3'), findsNWidgets(2), reason: 'beside the heading and on the button at the bottom');
    await savePicture(tester, 'app-for-ignus-first-jobs');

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
    expect(find.text('2'), findsNWidgets(2));
  });

  testWidgets('the second one gets a session of Group 2 with both jobs ready', (tester) async {
    onPhone(tester);
    await openWork(tester);
    await tap(tester, 'Weigh and vaccinate Group 2');
    expect(find.text('New session'), findsOneWidget);
    expect(mainButton(tester), ('Choose the vaccine bottle', false));
    expect(find.text('Used before'), findsNothing);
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
