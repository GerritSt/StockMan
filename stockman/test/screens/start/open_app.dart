import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/account/account.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/screens/app.dart';
import 'package:stockman/screens/farm_scope.dart';
import 'package:stockman/sharing/farm_service.dart';

import '../../account/stand_in_account.dart';
import '../../stand_ins.dart';

/// Opens the whole app, as if it was closed before. Give the same [files] and [account] to come back to
/// the same phone.
Future<void> openStockMan(
  WidgetTester tester, {
  required MemoryFiles files,
  Account? account,
  FarmService? service,
  Clock? clock,
  SendText? sendText,
  SendFile? sendFile,
  PickFile? pickFile,
  TakePhoto? takePhoto,
}) async {
  await tester.pumpWidget(
    StockMan(
      key: UniqueKey(),
      phone: testPhone(
        files: files,
        account: account,
        service: service,
        clock: clock,
        sendText: sendText,
        sendFile: sendFile,
        pickFile: pickFile,
        takePhoto: takePhoto,
      ),
    ),
  );
  await tester.pumpAndSettle();
  // Pictures from the app need real time.
  await tester.runAsync(
    () => precacheImage(
      const AssetImage('assets/images/sample_farm.jpg'),
      tester.element(find.byType(Scaffold).first),
    ),
  );
  await tester.pumpAndSettle();
}

/// Someone new, signed in, without a farm.
Future<StandInAccount> anna() async {
  final account = StandInAccount();
  await account.register(name: 'Anna', email: 'anna@example.com', password: 'sample-pass');
  return account;
}

/// Scrolls to it when needed, and taps it.
Future<void> tap(WidgetTester tester, String words) async {
  await scrollTo(tester, words);
  await tester.ensureVisible(find.text(words).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(words).last);
  await tester.pumpAndSettle();
}

/// A list only builds the rows that are in sight.
Future<void> scrollTo(WidgetTester tester, String words) async {
  if (find.text(words).evaluate().isNotEmpty) return;
  await tester.scrollUntilVisible(
    find.text(words),
    120,
    scrollable: find.byType(Scrollable).hitTestable().first,
  );
  await tester.pumpAndSettle();
}

/// Types in the field with this name above it.
Future<void> type(WidgetTester tester, String field, String words) async {
  await tester.enterText(
    find.descendant(
      of: find.byWidgetPredicate((one) => one is Semantics && one.properties.label == field),
      matching: find.byType(TextField),
    ),
    words,
  );
  await tester.pumpAndSettle();
}

/// The words on the one main button of the page, and whether it can be tapped.
(String, bool) mainButton(WidgetTester tester) {
  final button = find.byType(FilledButton).last;
  final words = tester.widget<Text>(find.descendant(of: button, matching: find.byType(Text))).data!;
  return (words, tester.widget<FilledButton>(button).enabled);
}

/// The farm that is open now, also when another page lies over it.
FarmBook openFarm(WidgetTester tester) =>
    FarmScope.of(tester.element(find.byType(FarmPages, skipOffstage: false))).book;

/// Who stands on the last record of the open farm.
String lastRecorder(WidgetTester tester) {
  final farm = openFarm(tester).farm;
  return farm.personName(farm.records.last.person);
}

/// The sizes every page has to fit: a normal and a very small phone, also with large letters.
const phones = [(360.0, 780.0, 1.0), (360.0, 780.0, 1.3), (320.0, 600.0, 1.0), (320.0, 600.0, 1.3)];
