import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm.dart';
import 'package:stockman/farm/records_out.dart';

import 'day_steps.dart';
import 'pictures.dart';
import 'screens/start/open_app.dart' show anna, openFarm, openStockMan;
import 'stand_ins.dart';

/// The steps for old weights in the test of 2 January, on the sample farm and with the same file that Gerrit
/// gets. The answers stand in docs/plans/stages/2-field-mvp.
void main() {
  setUpAll(loadFonts);

  final list = File('test/input/lists/walk-old-weights.xlsx').readAsBytesSync();

  for (final (width, height, text) in [(360.0, 780.0, 1.0), (320.0, 600.0, 1.3)]) {
    testWidgets('the steps for old weights, $width wide with letters $text', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      final files = MemoryFiles(), account = await anna();
      Future<void> openApp() => openStockMan(
        tester,
        files: files,
        account: account,
        pickFile: () async => (name: 'old-weights-for-2-january.xlsx', bytes: list),
      );
      Farm farm() => openFarm(tester).farm;
      List<String> weights(String tag) => [
        for (final one in farm().weightsOut(farm().cattle.firstWhere((one) => one.tag == tag).id))
          '${one.record.on.text} ${one.grams / 1000}',
      ];
      Future<void> openList() async {
        await tapOn(tester, 'Herd');
        await tapOn(tester, find.byTooltip('Add cattle'));
        await tapOn(tester, 'From an Excel list');
      }

      await openApp();
      await tapOn(tester, 'Try a sample farm');
      final before = farm().cattle.length, old = weights('0017');

      // 51. Load the list. It asks for one day and about one weight, on the sheet itself.
      await openList();
      await tapOn(tester, 'Choose a file on this phone');
      expect(find.text('When was Gewig Mrt 2026 weighed?'), findsOneWidget);
      await tapOn(tester, 'Pick the day');
      await tester.tap(find.text('14').last);
      await tester.pumpAndSettle();
      await tapOn(tester, 'OK');
      expect(find.text('Did 0713 weigh 3420 kg?'), findsOneWidget);
      await tapOn(tester, 'Leave it out');
      await tapOn(tester, 'The columns are right');
      await tapOn(tester, 'Load 7 cattle and 23 old weights');
      expect(farm().cattle, hasLength(before + 7));

      // 52. The old weights stand on their own days, and the newest weight of 0017 is still the one of StockMan.
      expect(weights('0017'), [
        old.first,
        old.last,
        '2026-06-20 448.0',
        '2026-03-14 434.0',
        '2025-11-12 421.0',
      ]);
      expect(weights('0713'), ['2026-03-14 352.0', '2025-11-12 338.0']);
      await openApp();
      expect(weights('0713'), hasLength(2));

      // 53. Take back only the old weights, and then the cattle too.
      await openList();
      await tapOn(tester, 'Take it back');
      await tapOn(tester, 'Only the 23 old weights');
      expect(farm().cattle, hasLength(before + 7));
      expect(weights('0017'), old);
      expect(weights('0711'), isEmpty);
      await tapOn(tester, 'Take it back');
      await tapOn(tester, 'Take it back');
      expect(farm().cattle, hasLength(before));
    });
  }
}
