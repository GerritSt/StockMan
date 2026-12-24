import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/screens/farm/pick_cattle.dart';
import 'package:stockman/screens/look/ear_tag.dart';

import '../../pictures.dart';
import '../../stand_ins.dart';
import '../herd/herd_page_test.dart' show sampleFarm;
import '../herd/on_farm.dart';

void main() {
  setUpAll(loadFonts);

  List<String>? picked;
  Future<void> open(WidgetTester tester, FarmBook book, List<Animal> cattle, {bool tickAll = true}) =>
      openOnFarm(tester, book, (context) async {
        picked = await pickCattle(
          context,
          title: 'Cattle to try',
          cattle: cattle,
          tickAll: tickAll,
          button: (n) => 'Use $n',
        );
      });

  testWidgets('a filter and a heading help in a long list, and what was ticked stays', (tester) async {
    final book = await sampleFarm(), all = book.farm.cattle;
    await open(tester, book, all);
    await tapOn(tester, '0008');
    await tapOn(tester, find.byTooltip('Filter'));
    await tapOn(tester, 'Bulls');
    final bulls = all.where((animal) => animal.kind == 'bull').length;
    await tapOn(tester, 'Show $bulls cattle');
    await tapOn(tester, 'Tick these $bulls');
    expect(find.text('Use ${bulls + 1}'), findsOneWidget, reason: 'the cow stays ticked');
    await tapOn(tester, 'Weight');
    await tapOn(tester, 'Use ${bulls + 1}');
    expect(picked, hasLength(bulls + 1));
  });

  testWidgets('a page can want each animal ticked by itself', (tester) async {
    final book = await sampleFarm();
    await open(tester, book, book.farm.cattle, tickAll: false);
    expect(find.textContaining('Tick these'), findsNothing);
    expect(find.byTooltip('Filter'), findsNothing);
  });

  testWidgets('only the cattle to choose from are shown and found', (tester) async {
    final book = await smallFarm(MemoryStore());
    final some = book.farm.cattle.where((animal) => animal.tag != '17').toList();
    await open(tester, book, some);
    expect(find.byTooltip('Filter'), findsNothing, reason: 'a short list is seen at once');
    expect(find.byType(EarTag), findsNWidgets(some.length));
    await tapOn(tester, find.byTooltip('Find a tag number'));
    await tester.enterText(find.byType(TextField), '17');
    await tester.pumpAndSettle();
    expect(tester.widgetList<EarTag>(find.byType(EarTag)).map((tag) => tag.tag), ['0017']);
  });
}
