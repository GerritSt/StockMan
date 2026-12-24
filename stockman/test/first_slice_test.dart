import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/screens/app.dart';
import 'package:stockman/screens/farm/farm_page.dart';
import 'package:stockman/screens/farm/group_page.dart';
import 'package:stockman/screens/herd/add_cattle.dart';
import 'package:stockman/screens/herd/animal_card.dart';
import 'package:stockman/screens/herd/sort_cattle.dart';
import 'package:stockman/screens/people/join_farm.dart';
import 'package:stockman/screens/people/people_page.dart';
import 'package:stockman/screens/people/profile_page.dart';
import 'package:stockman/screens/together/question_cards.dart';
import 'package:stockman/screens/work/finish_session.dart';
import 'package:stockman/screens/work/new_session.dart';
import 'package:stockman/screens/work/pick_bottle.dart';
import 'package:stockman/storage/farm_files.dart';

import 'pictures.dart';
import 'stand_ins.dart';

void main() {
  late Directory folder;
  setUpAll(loadFonts);
  setUp(() => folder = Directory.systemTemp.createTempSync('stockman'));
  tearDown(() => folder.deleteSync(recursive: true));

  /// Real files need real time, which a widget test does not give by itself. Other tests of screens use
  /// `MemoryFiles` and don't need this.
  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 1000 && finder.evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 1)));
      await tester.pump(const Duration(milliseconds: 10));
    }
    expect(finder, findsWidgets);
    await tester.pumpAndSettle();
  }

  Future<void> openApp(WidgetTester tester, {Map<String, Uint8List>? saved}) async {
    final phone = testPhone(files: FarmFiles(folder), saved: saved);
    await tester.pumpWidget(StockMan(key: UniqueKey(), phone: phone));
    await waitFor(tester, find.text('Work'));
  }

  Future<void> tap(WidgetTester tester, String text, {required Finder shows}) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
    await waitFor(tester, shows);
  }

  testWidgets('weigh 0017, close the app, find the weight again and make the Excel file', (tester) async {
    onPhone(tester);
    await openApp(tester);
    await tap(tester, 'Work', shows: find.text('New session'));
    await tap(tester, 'New session', shows: find.text('Start weighing'));
    await tap(tester, 'Group 1', shows: find.text('Group 1'));
    await tap(tester, 'Start weighing', shows: find.text('0017'));
    await tap(tester, '0017', shows: find.byType(TextField));
    await tester.enterText(find.byType(TextField), '348,5');
    await tester.pump();

    await savePicture(tester, 'first-slice-weigh');

    // Two quick taps, before the first one is done.
    final save = find.text('Save 348.5 kg for 0017');
    await tester.tap(save);
    await tester.tap(save, warnIfMissed: false);
    await waitFor(tester, find.text('348.5 kg'));

    final saved = <String, Uint8List>{};
    await openApp(tester, saved: saved);
    await tap(tester, 'Work', shows: find.text('Weigh'));
    await tap(tester, 'Weigh', shows: find.text('0017'));
    final row = find.ancestor(of: find.text('0017'), matching: find.byType(ListTile));
    expect(find.descendant(of: row, matching: find.text('348.5 kg')), findsOneWidget);

    await savePicture(tester, 'first-slice-session');

    await tap(tester, 'Excel', shows: find.text('Excel file saved'));
    final zip = ZipDecoder().decodeBytes(saved['stockman-2027-01-04.xlsx']!);
    final sheet = utf8.decode(zip.findFile('xl/worksheets/sheet1.xml')!.content);
    expect('348.5'.allMatches(sheet), hasLength(1));
    expect(sheet, contains('>0017<'));
  });

  testWidgets('every screen opens through its own way in', (tester) async {
    await openApp(tester);
    final ways = <String, Future<Object?> Function(BuildContext)>{
      'Group': (context) => openGroup(context, 'x'),
      'New group': openNewGroup,
      'New camp': openNewCamp,
      'Animal': (context) => openAnimal(context, 'x'),
      'Add cattle': openAddCattle,
      'Unknown tag': (context) => openUnknownTag(context, tag: '99', sessionId: 'x'),
      'Sort cattle': openSortCattle,
      'New session': openNewSession,
      'Bottle': pickBottle,
      'Finish session': (context) => openFinish(context, 'x'),
      'Profile': openProfile,
      'People': openPeople,
      'Join a farm': openJoinFarm,
      'First tag': (context) => openFirstTag(context, 'x'),
    };
    for (final MapEntry(key: title, value: open) in ways.entries) {
      open(tester.element(find.byType(FarmPage)));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, title), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });
}
