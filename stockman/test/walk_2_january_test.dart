import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/vet_visit.dart';

import 'day_steps.dart';
import 'pictures.dart';
import 'screens/start/open_app.dart' show anna, openFarm, openStockMan;
import 'stand_ins.dart';

/// The steps for the Excel list and the visit of the vet in the test of 2 January, on the sample farm and
/// with the same file that Gerrit gets. The answers stand in docs/plans/stages/2-field-mvp.
void main() {
  setUpAll(loadFonts);

  final list = File('test/input/lists/walk-2-january.xlsx').readAsBytesSync();
  final photo = File('test/screens/work/vet/report.png').readAsBytesSync();

  for (final (width, height, text) in [(360.0, 780.0, 1.0), (320.0, 600.0, 1.3)]) {
    testWidgets('the steps for a list and the vet, $width wide with letters $text', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      final files = MemoryFiles(), account = await anna();
      Future<void> openApp() => openStockMan(
        tester,
        files: files,
        account: account,
        pickFile: () async => (name: 'walk-2-january.xlsx', bytes: list),
        takePhoto: ({required camera, required longest}) async => photo,
      );
      Farm farm() => openFarm(tester).farm;
      Animal tagged(String tag) => farm().cattle.firstWhere((one) => one.tag == tag);
      await openApp();
      await tapOn(tester, 'Try a sample farm');
      final before = farm().cattle.length, groups = farm().groups.length;

      // 37. Load the list. The app asks about one column, and leaves out 0017.
      await tapOn(tester, 'Herd');
      await tapOn(tester, find.byTooltip('Add cattle'));
      await tapOn(tester, 'From an Excel list');
      await tapOn(tester, 'Choose a file on this phone');
      expect(find.text('What is in the column Gedip?'), findsOneWidget);
      await tapOn(tester, 'Give it my own name');
      await tapOn(tester, 'Use this name');
      await tapOn(tester, 'The columns are right');
      expect(find.text('3 rows wait until you answer'), findsOneWidget);
      await tapOn(tester, 'Load 6 cattle');
      expect(farm().cattle, hasLength(before + 6));
      expect(farm().cattle.where((one) => one.tag == '0017'), hasLength(1));

      // 38. Answer both questions later, look at an animal, and take the load back.
      await tester.pump(const Duration(seconds: 11));
      await tester.pumpAndSettle();
      await tapOn(tester, 'Work');
      await tapOn(tester, '2 questions about your file');
      await tapOn(tester, '0706 is in the file twice');
      await tapOn(tester, 'Two different animals');
      await tapOn(tester, 'No tag in row 11');
      await tapOn(tester, 'Leave it out');
      expect(farm().cattle, hasLength(before + 8));
      await openApp();
      expect(farm().cattle, hasLength(before + 8));
      await tapOn(tester, 'Herd');
      await tapOn(tester, find.byTooltip('Add cattle'));
      await tapOn(tester, 'From an Excel list');
      await tapOn(tester, 'Take it back');
      await tapOn(tester, 'Take it back');
      expect(farm().cattle, hasLength(before));
      expect(farm().groups, hasLength(groups));
      while (find.text('Work').evaluate().isEmpty) {
        await goBack(tester);
      }

      // 39. The vet treats two cattle, and the report comes later.
      await tapOn(tester, 'Work');
      await tapOn(tester, 'Vet\'s visit');
      await tester.enterText(find.widgetWithText(TextField, 'Name of the vet'), 'Dr Sample');
      await tester.pumpAndSettle();
      await tapOn(tester, 'Sick animal');
      await tapOn(tester, 'Choose');
      await tapOn(tester, '0042');
      await tapOn(tester, '44');
      await tapOn(tester, 'Use 2 cattle');
      await tapOn(tester, 'Sample LA');
      await tapOn(tester, 'Comes later');
      await tapOn(tester, 'Save the visit for 2 cattle');
      expect(farm().vetVisits, isEmpty);
      await tapOn(tester, 'Yes, save the visit');
      expect(tagged('0042').noSlaughterUntil, isNotNull);
      expect(tagged('44').noSlaughterUntil, tagged('0042').noSlaughterUntil);
      await tester.pump(const Duration(seconds: 11));
      await tester.pumpAndSettle();
      expect(find.text('Report from Dr Sample'), findsOneWidget);

      // 40. The report comes.
      await tapOn(tester, 'Report from Dr Sample');
      await tapOn(tester, 'Add the report');
      await tapOn(tester, 'Take a photo');
      expect(farm().vetVisits.single.report, VetReport.photo);
      await openApp();
      expect(farm().vetVisits.single.report, VetReport.photo);
      expect(tester.takeException(), isNull);
    });
  }
}
