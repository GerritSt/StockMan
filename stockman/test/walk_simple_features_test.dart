import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/input/read_list.dart';

import 'day_steps.dart';
import 'pictures.dart';
import 'screens/start/open_app.dart' show anna, openFarm, openStockMan;
import 'stand_ins.dart';

/// The steps for the simple features in the test of 2 January, on the sample farm. The answers stand in
/// docs/plans/stages/2-field-mvp.
void main() {
  setUpAll(loadFonts);

  /// What the sender of a file gets, and then opens in Excel.
  Map<String, List<List<String>>> sheetsOf(Map<String, Uint8List> sent) => {
    for (final sheet in readList(sent.keys.last, sent.values.last).sheets)
      sheet.name: [for (final row in sheet.rows) row.cells],
  };

  for (final (width, height, text) in [(360.0, 780.0, 1.0), (320.0, 600.0, 1.3)]) {
    testWidgets('the steps for the simple features, $width wide with letters $text', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      final files = MemoryFiles(), account = await anna(), sent = <String, Uint8List>{};
      Future<void> openApp() => openStockMan(
        tester,
        files: files,
        account: account,
        sendFile: (name, bytes) async {
          sent[name] = bytes;
          return true;
        },
      );
      Farm farm() => openFarm(tester).farm;
      Animal tagged(String tag) => farm().cattle.firstWhere((one) => one.tag == tag);
      Future<void> tap(Object what) async {
        await tapOn(tester, what);
        // Nothing can be tapped for a moment after a job was saved.
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();
      }

      /// In the middle of the list, so that no heading lies over it.
      Future<void> tapInList(String label) async {
        final button = find.bySemanticsLabel(label);
        await Scrollable.ensureVisible(tester.element(button), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      Future<void> toWork() async {
        while (find.text('Work').evaluate().isEmpty) {
          await goBack(tester);
        }
        await tap('Work');
      }

      await openApp();
      await tap('Try a sample farm');

      // 41. Put a detail right, and take it back.
      await tap('Herd');
      await tap(find.byTooltip('Find a tag number'));
      await tester.enterText(find.byType(TextField), '0029');
      await tester.pumpAndSettle();
      await tap(find.text('0029').first);
      await tap('Fix details');
      await tap(find.bySemanticsLabel('Change kind'));
      await tap('Cow');
      await tap('0029 is a cow');
      expect(tagged('0029').kind, 'cow');
      expect(find.text('Kind was Heifer, now Cow'), findsWidgets);
      await tap('Undo');
      expect(tagged('0029').kind, 'heifer');

      // 42. Brand and castrate in a session.
      await toWork();
      await tap('Start new session');
      await tap('Group 3');
      await tap('Brand');
      await tap('Castrate');
      await tester.enterText(find.byType(TextField), 'KB3');
      await tester.pumpAndSettle();
      await tap('Start with 7 cattle');
      await tap(find.text('B-07').first);
      await tap('B-07 is branded KB3');
      await tap('B-07 is castrated');
      expect(tagged('B-07').kind, 'steer');
      await tap('Finish session');
      await tap('Animal absent');
      await tap(find.textContaining(RegExp(r'^Skip \d+ and finish')));
      await tap('Done');

      // 43. Wean one calf, and the other stays.
      await toWork();
      await tap('Wean');
      await tap('Choose');
      await tap('Group 3');
      await tap(find.bySemanticsLabel('C-14 stays'));
      await tap(find.bySemanticsLabel('Weigh C-11'));
      await typeKeys(tester, '152');
      await tap('C-11 weighs 152 kg');
      await tap('Heifer');
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 2000));
      await tester.pumpAndSettle();
      await tap('Choose');
      await tap('Group 1');
      await tap('Wean 1 calf');
      expect((tagged('C-11').kind, tagged('C-14').kind), ('heifer', 'calf'));
      expect(farm().group(tagged('C-11').group!)!.name, '1');
      expect(farm().lastWeight(tagged('C-11').id)!.data[Weigh.grams], 152000);
      await tester.pump(const Duration(seconds: 11));
      await tester.pumpAndSettle();

      // 44. Everything in one file, sent as it is.
      await tap(find.byTooltip('Settings'));
      await tap('My records');
      await tap('Get my records in Excel');
      expect(find.text('4 sheets, with everything in it'), findsOneWidget);
      await tap('Send it to someone');
      final whole = sheetsOf(sent);
      expect(whole.keys, ['Cattle', 'Weights', 'Medicine', 'Everything else']);
      final cattle = whole['Cattle']!, brand = cattle.first.indexOf('Brand');
      Iterable<String> row(String tag) => cattle.firstWhere((row) => row.first == tag);
      expect(row('0017').elementAt(2), 'Cow');
      expect((row('B-07').elementAt(2), row('B-07').elementAt(brand)), ('Steer', 'KB3'));
      expect(whole['Weights']!.where((row) => row.first == 'C-11').first[2], '152');
      expect(whole['Everything else']!.any((row) => row[0] == 'C-11' && row[2] == 'Weaned'), isTrue);

      // 45. The farmer's own file, also after the app was closed.
      await tap('Change the columns');
      await tapInList('Leave Tag colour out');
      await tapInList('Rename Kind');
      await tester.enterText(find.byType(TextField), 'Type');
      await tester.pumpAndSettle();
      await tap('Call it Type');
      await tap('See the file');
      await tap(find.text('Weights').last);
      await tap('Leave this sheet out');
      await openApp();
      await tap(find.byTooltip('Settings'));
      await tap('My records');
      await tap('Get my records in Excel');
      expect(find.text('3 sheets, without Weights, 1 column left out'), findsOneWidget);
      await tap('Send it to someone');
      final own = sheetsOf(sent);
      expect(own.keys, ['Cattle', 'Medicine', 'Everything else']);
      expect(own['Cattle']!.first.take(3), ['Tag', 'Type', 'Breed']);
      await tap('Put all back');
      expect(find.text('4 sheets, with everything in it'), findsOneWidget);
      await goBack(tester);

      // 46. Another password.
      Future<void> fill(String field, String words) async {
        await tester.enterText(
          find.descendant(
            of: find.byWidgetPredicate((one) => one is Semantics && one.properties.label == field),
            matching: find.byType(TextField),
          ),
          words,
        );
        await tester.pumpAndSettle();
      }

      await tester.drag(find.byType(ListView).last, const Offset(0, 2000));
      await tester.pumpAndSettle();
      await tap('Your details');
      await tap(find.bySemanticsLabel('Change password'));
      await fill('Old password', 'not-this-one');
      await fill('New password, at least 8 characters', 'another-pass');
      await tap('Change the password');
      expect(find.text('The old password is wrong.'), findsOneWidget);
      await fill('Old password', 'sample-pass');
      await tap('Change the password');
      expect(find.text('Your password is changed'), findsOneWidget);
      expect(farm().cattle, isNotEmpty);
      expect(tester.takeException(), isNull);
    });
  }
}
