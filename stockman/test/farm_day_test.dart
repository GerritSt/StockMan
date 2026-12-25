import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/account/account.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/vaccinate.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/screens/app.dart';

import 'account/stand_in_account.dart';
import 'day_steps.dart';
import 'pictures.dart';
import 'screens/start/open_app.dart' show openFarm, type;
import 'stand_ins.dart';

/// The whole small day that Ignus works through on 4 January, from making an account to the files. Every
/// step is a tap on the real pages, and in the middle the app is closed.
void main() {
  setUpAll(loadFonts);

  testWidgets('one person works through the whole day on one phone', (tester) async {
    onPhone(tester);
    final files = MemoryFiles(), account = StandInAccount(), saved = <String, Uint8List>{};
    Future<void> openApp() async {
      await tester.pumpWidget(
        StockMan(
          key: UniqueKey(),
          phone: testPhone(files: files, account: account, saved: saved),
        ),
      );
      await tester.pumpAndSettle();
    }

    await openApp();
    await tapOn(tester, 'Create an account');
    await type(tester, 'Your name', 'Anna');
    await type(tester, 'Email', 'anna@example.com');
    await type(tester, 'Password', 'sample-pass');
    await tapOn(tester, 'Create account');
    await tapOn(tester, 'Try a sample farm');

    // 0017 is not 17.
    await tapOn(tester, find.byTooltip('Find a tag number'));
    await tester.enterText(find.byType(TextField), '0017');
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('0017').first);
    expect(find.textContaining('Bonsmara'), findsWidgets);
    await goBack(tester);
    await goBack(tester);

    // Group 2 gets a name and goes to another camp, with its cattle.
    await tapOn(tester, 'Farm');
    await tapOn(tester, 'Group 2');
    await tapOn(tester, 'Rename');
    await tester.enterText(find.byType(TextField).last, 'Weaners');
    await tester.pumpAndSettle();
    await tapOn(tester, 'Call it Weaners');
    await tapOn(tester, 'Move');
    await tapOn(tester, 'River');
    await tapOn(tester, 'Move Weaners to River');
    await goBack(tester);

    // Two tags of their own, sorted into the group afterwards.
    await tapOn(tester, 'Herd');
    await tapOn(tester, find.byTooltip('Add cattle'));
    await tapOn(tester, 'Type the tags');
    await typeKeys(tester, '0900');
    await tapOn(tester, 'Add 0900 as a new cow');
    await typeKeys(tester, '901');
    await tapOn(tester, 'Add 901 as a new cow');
    await goBack(tester);
    await tapOn(tester, 'Put in a group');
    await tapOn(tester, 'Tick them in the list');
    await tapOn(tester, '0900');
    await tapOn(tester, '901');
    await tapOn(tester, 'Choose the group for 2 cattle');
    await tapOn(tester, 'Weaners');
    await tapOn(tester, 'Put 2 cattle in Weaners');
    while (find.byType(BackButton).evaluate().isNotEmpty) {
      await goBack(tester);
    }

    // Weigh and vaccinate them.
    await tapOn(tester, 'Work');
    await tapOn(tester, 'Weigh and vaccinate Weaners');
    await tapOn(tester, 'Choose');
    await tapOn(tester, 'Sample Vaccine');
    await tapOn(tester, 'It matches the bottle');
    await tapOn(tester, 'Use this bottle');
    await tapOn(tester, 'Start with 7 cattle');
    await tapOn(tester, find.text('0900').first);
    await typeKeys(tester, '348.5');
    await tapOn(tester, 'Save 348.5 kg for 0900');
    await tapOn(tester, 'Give to 0900');
    await tapOn(tester, 'Yes, vaccine given');

    // The phone stops in the middle of 901, without signal.
    await tapOn(tester, find.text('901').first);
    await typeKeys(tester, '41');
    account.problem = AccountProblem.noSignal;
    await openApp();
    await tapOn(tester, 'Work');
    await tapOn(tester, 'Continue Weaners, 1 of 7 done');
    await tapOn(tester, find.text('901').first);
    await typeKeys(tester, '412');
    await tapOn(tester, 'Save 412 kg for 901');
    await tapOn(tester, 'Give to 901');
    await tapOn(tester, 'Yes, vaccine given');
    await tapOn(tester, find.text('901').first);
    await tapOn(tester, find.widgetWithText(TextButton, 'Change').first);
    await typeKeys(tester, '312');
    await tapOn(tester, 'Change to 312 kg for 901');
    await tapOn(tester, 'Entered wrong');
    await tapOn(tester, 'Change 901 to 312 kg');

    // The others are skipped, with one reason.
    await tapOn(tester, 'Finish session');
    await tapOn(tester, 'Animal absent');
    await tapOn(tester, 'Skip 10 and finish');
    expect(find.text('Session finished'), findsOneWidget);
    await savePicture(tester, 'farm-day-finished');
    await tapOn(tester, 'Excel');
    await tapOn(tester, 'Word');
    expect(saved.keys, unorderedEquals(['Weaners, 4 January 2027.xlsx', 'Weaners, 4 January 2027.docx']));
    await tapOn(tester, 'Done');
    expect(find.text('Weaners, weigh and vaccinate'), findsOneWidget);

    // Opened once more without signal, everything is there exactly once.
    await openApp();
    final farm = openFarm(tester).farm, session = farm.sessions.first;
    final weaners = farm.groups.firstWhere((group) => group.name == 'Weaners');
    expect((farm.campName(weaners.camp), weaners.cattle.length), ('River', 7));
    expect((session.open, session.animals.length), (false, 7));
    String of(String tag) => farm.cattle.singleWhere((animal) => animal.tag == tag).id;
    Object? grams(String tag) => session.result(of(tag), const Weigh())!.data[Weigh.grams];
    expect((grams('0900'), grams('901')), (348500, 312000));
    expect(session.result(of('901'), const Weigh())!.earlier.single.data[Weigh.grams], 412000);
    for (final tag in ['0900', '901']) {
      expect(session.result(of(tag), const Vaccinate()), isNotNull);
      expect(
        farm.records.where((one) => one.about.contains(of(tag)) && one.kind == 'vaccinate'),
        hasLength(1),
      );
      expect(farm.animal(of(tag))!.noSlaughterUntil, isNotNull);
    }
    expect(session.skip(of('44'), const Weigh())!.reason, 'Animal absent');
  });
}
