import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/screens/app.dart';
import 'package:stockman/screens/look/number_pad.dart';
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

  Future<void> openApp(WidgetTester tester, {Map<String, Uint8List>? saved, bool firstTime = false}) async {
    final phone = testPhone(files: FarmFiles(folder), saved: saved);
    await tester.pumpWidget(StockMan(key: UniqueKey(), phone: phone));
    if (firstTime) {
      await waitFor(tester, find.text('Try a sample farm'));
      await tester.tap(find.text('Try a sample farm'));
    }
    await waitFor(tester, find.text('Work'));
  }

  /// Taps the first one, such as the newest session.
  Future<void> tap(WidgetTester tester, String text, {required Finder shows}) async {
    await tester.tap(find.text(text).first);
    await tester.pumpAndSettle();
    await waitFor(tester, shows);
  }

  testWidgets('weigh 0017, close the app, find the weight again and make the Excel file', (tester) async {
    onPhone(tester);
    await openApp(tester, firstTime: true);
    await tap(tester, 'Work', shows: find.text('Start new session'));
    await tap(tester, 'Start new session', shows: find.text('Which cattle'));
    await tap(tester, 'Group 1', shows: find.text('Choose the jobs'));
    await tap(tester, 'Weigh', shows: find.text('Start with 11 cattle'));
    await tap(tester, 'Start with 11 cattle', shows: find.text('0017'));
    await tap(tester, '0017', shows: find.byType(NumberPad));
    for (final key in '348.5'.split('')) {
      await tester.tap(find.descendant(of: find.byType(NumberPad), matching: find.text(key)));
    }
    await tester.pump();

    await savePicture(tester, 'first-slice-weigh');

    // Two quick taps, before the first one is done.
    final save = find.text('Save 348.5 kg for 0017');
    await tester.tap(save);
    await tester.tap(save, warnIfMissed: false);
    await waitFor(tester, find.text('348.5'));

    final saved = <String, Uint8List>{};
    await openApp(tester, saved: saved);
    await tap(tester, 'Work', shows: find.textContaining('Continue Group 1'));
    await tap(tester, 'Continue Group 1, 1 of 11 done', shows: find.text('0017'));
    expect(find.text('348.5'), findsOneWidget);

    await savePicture(tester, 'first-slice-session');

    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tap(tester, 'Excel', shows: find.text('Excel file saved'));
    final zip = ZipDecoder().decodeBytes(saved['Group 1, 4 January 2027.xlsx']!);
    final sheet = utf8.decode(zip.findFile('xl/worksheets/sheet1.xml')!.content);
    expect('348.5'.allMatches(sheet), hasLength(1));
    expect(sheet, contains('>0017<'));
  });
}
