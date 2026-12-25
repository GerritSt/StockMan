import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/list/farm_list.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/input/read_list.dart';
import 'package:stockman/screens/app.dart';

import '../../../pictures.dart';
import '../../../stand_ins.dart';
import '../../start/open_app.dart';
import '../two_phones.dart';

void main() {
  setUpAll(loadFonts);

  /// Anna on her sample farm, with the file open. What she saves comes into [saved] and what she sends into
  /// [sent].
  Future<void> open(
    WidgetTester tester, {
    MemoryFiles? files,
    Map<String, Uint8List>? saved,
    Map<String, Uint8List>? sent,
    bool agrees = true,
  }) async {
    await tester.pumpWidget(
      StockMan(
        key: UniqueKey(),
        phone: testPhone(
          files: files ?? MemoryFiles(),
          account: await anna(),
          saved: saved,
          sendFile: (name, bytes) async {
            sent?[name] = bytes;
            return agrees;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    if (find.text('Try a sample farm').evaluate().isNotEmpty) await tap(tester, 'Try a sample farm');
    await tester.tap(find.byTooltip('Your profile'));
    await tester.pumpAndSettle();
    await tap(tester, 'Take my records out');
  }

  Future<void> press(WidgetTester tester, String label) async {
    final button = find.byWidgetPredicate(
      (one) => one is Text && one.semanticsLabel == label || one is Tooltip && one.message == label,
    );
    await tester.scrollUntilVisible(button, 80, scrollable: find.byType(Scrollable).hitTestable().last);
    // In the middle, so that no heading lies over it.
    await Scrollable.ensureVisible(tester.element(button), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  List<ListSheet> read(Map<String, Uint8List> files) =>
      readList(files.keys.single, files.values.single).sheets;

  testWidgets('the file is shown and saved with everything in it', (tester) async {
    onPhone(tester);
    final saved = <String, Uint8List>{};
    await open(tester, saved: saved);
    final farm = openFarm(tester).farm;
    expect(find.text('4 sheets, with everything in it'), findsOneWidget);
    final gone = farm.gone.length;
    expect(
      find.text('${100 + gone} cattle, $gone of them sold or died. The first ones stand here.'),
      findsOneWidget,
    );
    expect(find.text('Put all back'), findsNothing);
    await savePicture(tester, 'records-out-cattle');
    await tap(tester, 'Medicine');
    await savePicture(tester, 'records-out-medicine');
    await tap(tester, 'Everything else');
    expect(find.text('More'), findsOneWidget);
    await tap(tester, 'Save the Excel file');
    expect(find.text('Excel file saved'), findsOneWidget);

    expect(saved.keys.single, 'Sample Farm, 4 Jan 2027.xlsx');
    final sheets = read(saved);
    expect([for (final sheet in sheets) sheet.name], ['Cattle', 'Weights', 'Medicine', 'Everything else']);
    expect(sheets.first.rows, hasLength(1 + farm.cattle.length + farm.gone.length));
  });

  testWidgets('columns are left out, moved and renamed, and the phone remembers it', (tester) async {
    onPhone(tester);
    final files = MemoryFiles(), saved = <String, Uint8List>{};
    await open(tester, files: files);
    final records = openFarm(tester).farm.records.length;
    await tap(tester, 'Change the columns');
    await savePicture(tester, 'records-out-columns');
    await press(tester, 'Leave Tag colour out');
    for (var i = 0; i < 4; i++) {
      await press(tester, 'Move Group up');
    }
    await press(tester, 'Rename Kind');
    expect(mainButton(tester), ('Type another name', false));
    await tester.enterText(find.byType(TextField), 'breed');
    await tester.pump();
    expect(mainButton(tester), ('Another column has this name', false));
    await tester.enterText(find.byType(TextField), 'Type');
    await tester.pump();
    await savePicture(tester, 'records-out-rename');
    await tap(tester, 'Call it Type');
    expect(find.text('Was Kind'), findsOneWidget);
    await savePicture(tester, 'records-out-columns-changed');
    await tap(tester, 'See the file');
    expect(find.text('4 sheets, 1 column left out'), findsOneWidget);
    await tap(tester, 'Weights');
    await tap(tester, 'Leave this sheet out');
    expect(find.text('3 sheets, without Weights, 1 column left out'), findsOneWidget);
    expect(find.text('This sheet is not in the file.'), findsOneWidget);
    await savePicture(tester, 'records-out-sheet-left-out');
    expect(openFarm(tester).farm.records, hasLength(records));

    // The app is closed and opened again.
    await open(tester, files: files, saved: saved);
    expect(find.text('3 sheets, without Weights, 1 column left out'), findsOneWidget);
    await tap(tester, 'Save the Excel file');
    final sheets = read(saved);
    expect([for (final sheet in sheets) sheet.name], ['Cattle', 'Medicine', 'Everything else']);
    expect(sheets.first.rows.first.cells.take(5), ['Tag', 'Type', 'Group', 'Breed', 'Born']);
    expect(sheets.first.rows[1].cells[2], startsWith('Group '));

    await tap(tester, 'Put all back');
    expect(find.text('4 sheets, with everything in it'), findsOneWidget);
    await open(tester, files: files);
    expect(find.text('4 sheets, with everything in it'), findsOneWidget);
  });

  testWidgets('without the tag it warns, and one sheet and one column have to stay', (tester) async {
    onPhone(tester);
    await open(tester);
    await tap(tester, 'Weights');
    await tap(tester, 'Change the columns');
    for (final column in ['Tag', 'Day', 'kg', 'Since last, kg']) {
      await press(tester, 'Leave $column out');
    }
    expect(find.text('Leave out'), findsNothing);
    expect(find.textContaining('Without the tag'), findsOneWidget);
    await press(tester, 'Put Day in');
    await tap(tester, 'See the file');
    expect(find.textContaining('Without the tag'), findsOneWidget);
    for (final sheet in ['Cattle', 'Medicine', 'Everything else']) {
      await tap(tester, sheet);
      await tap(tester, 'Leave this sheet out');
    }
    await tap(tester, 'Weights');
    await tap(tester, 'Leave this sheet out');
    expect(find.text('One sheet has to stay'), findsOneWidget);
    expect(
      find.text('1 sheet, without Cattle and Medicine and Everything else, 3 columns left out'),
      findsOneWidget,
    );
  });

  testWidgets('the same file is sent, and a sending that was stopped says so', (tester) async {
    onPhone(tester);
    final sent = <String, Uint8List>{};
    await open(tester, sent: sent, agrees: false);
    await tap(tester, 'Send it to someone');
    expect(read(sent), hasLength(4));
    expect(find.text('Not sent'), findsOneWidget);
  });

  for (final profile in [Profile.foreman, Profile.worker]) {
    testWidgets('a ${profile.name} does not see it', (tester) async {
      onPhone(tester);
      final (_, ben) = await farmOfTwo(tester, profile: profile);
      await ben.pickUp(tester);
      await tester.tap(find.byTooltip('Your profile'));
      await tester.pumpAndSettle();
      await scrollTo(tester, 'Where are my records?');
      await tester.drag(find.byType(ListView).last, const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(find.text('Send feedback'), findsOneWidget);
      expect(find.text('Take my records out'), findsNothing);
    });
  }

  for (final (width, height, text) in phones) {
    testWidgets('it fits at $width wide with text $text times', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      await open(tester);
      if (width == 320) await savePicture(tester, 'records-out-small');
      expect(find.text('Save the Excel file').hitTestable(), findsOneWidget);
      await tap(tester, 'Change the columns');
      if (width == 320) await savePicture(tester, 'records-out-columns-small');
      await press(tester, 'Leave Tag out');
      await press(tester, 'Rename Kind');
      tester.view.viewInsets = const FakeViewPadding(bottom: 270 * 2);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Type another name'));
      tester.view.viewInsets = FakeViewPadding.zero;
      await tap(tester, 'Cancel');
      await tap(tester, 'See the file');
      await tap(tester, 'Leave this sheet out');
      await tap(tester, 'Put this sheet back');
    });
  }
}
