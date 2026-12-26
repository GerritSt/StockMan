import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/words/words.dart';

import '../afrikaans.dart';
import '../day_steps.dart';
import '../pictures.dart';
import 'people/two_phones.dart';
import 'start/open_app.dart' show phones;

/// Opens every page as farmer, foreman and worker, on a normal and a very small phone, in both languages. A test
/// of Flutter fails by itself when something doesn't fit.
void main() {
  setUpAll(loadFonts);
  tearDown(() => language = Language.english);

  /// The way to each page: what to tap, one after another. Each way starts on the page with the buttons.
  const forEveryone = {
    'work': ['Work'],
    'find': ['Work', '(Find a tag number)'],
    'new-session': ['Work', 'Start new session'],
    'bottles': ['Work', 'Start new session', 'Group 2', 'Vaccinate', 'Choose'],
    'bottle': ['Work', 'Start new session', 'Group 2', 'Vaccinate', 'Choose', 'Sample Vaccine'],
    'dip': ['Work', 'Dip', 'Group 2', 'Other'],
    'dip-sure': ['Work', 'Dip', 'Group 2', 'Sample Dip', 'Dip 5 cattle'],
    'count': ['Work', 'Count', 'Group 2', 'Tap once for each animal'],
    'herd': ['Herd'],
    'filter': ['Herd', '(Filter)'],
    'animal': ['Herd', '0017'],
    'settings': ['Work', '(Settings)'],
    'account': ['Work', '(Settings)', 'Your details'],
    'language': ['Work', '(Settings)', 'Language'],
    'my-records': ['Work', '(Settings)', 'My records'],
    'another-farm': ['Work', '(Settings)', 'Another farm'],
    'feedback': ['Work', '(Settings)', 'Talk to us'],
    'about': ['Work', '(Settings)', 'StockMan 1.0.0'],
    'birth': ['Work', 'Birth'],
    'treat': ['Herd', '0017', 'Treat', 'Lame', 'Sample LA'],
    'new-tag': ['Herd', '0017', 'New tag'],
    'remind': ['Herd', '0017', 'Remind me'],
    'missing': ['Herd', '0017', 'Missing'],
  };
  const forFarmers = {
    'records-out': ['Work', '(Settings)', 'My records', 'Get my records in Excel'],
    'columns': ['Work', '(Settings)', 'My records', 'Get my records in Excel', 'Change the columns'],
  };
  const forWhoChangesTheHerd = {
    'earlier-work': ['Work', 'All earlier work'],
    'move-from-work': ['Work', 'Move a group'],
    'dip-of-group': ['Farm', 'Group 2', 'Dip'],
    'wean': ['Work', 'Wean'],
    'vet-visit': ['Work', "Vet's visit"],
    'farm': ['Farm'],
    'group': ['Farm', 'Group 2'],
    'move': ['Farm', 'Group 2', 'Move'],
    'rename': ['Farm', 'Group 2', 'Rename'],
    'add-to-group': ['Farm', 'Group 2', 'Add cattle'],
    'add-how': ['Herd', '(Add cattle)'],
    'add-cattle': ['Herd', '(Add cattle)', 'Type the tags'],
    'buy': ['Herd', '(Add cattle)', 'Bought'],
    'choose-file': ['Herd', '(Add cattle)', 'From an Excel list'],
    'sort': ['Herd', 'Put in a group'],
    'groups-and-camps': ['Herd', '(Groups and camps)'],
    'new-group': ['Herd', '(Groups and camps)', 'New group'],
    'new-camp': ['Herd', '(Groups and camps)', 'New camp'],
    'change-group': ['Herd', '0017', 'Change group'],
    'sell': ['Work', 'Sell cattle', '0017', 'Use 1 animal'],
    'death': ['Herd', '0017', 'Death'],
    'invite': ['Work', '(Settings)', 'Photo, people and medicine', 'People on the farm', 'Invite someone'],
  };

  for (final (spoken, profile) in [
    for (final spoken in Language.values)
      for (final profile in Profile.values) (spoken, profile),
  ]) {
    for (final (width, height, text) in phones) {
      testWidgets(
        'every page of a ${profile.name} fits in ${spoken.title}, $width by $height with letters $text',
        (tester) async {
          onPhone(tester, width: width, height: height, text: text);
          final (_, ben) = await farmOfTwo(tester, profile: profile);
          ben.service.noSignal = true;
          language = spoken;
          final farm = [
            'Work',
            '(Settings)',
            profile == Profile.worker ? 'People and medicine' : 'Photo, people and medicine',
          ];
          final ways = {
            ...forEveryone,
            'farm-settings': farm,
            'people': [...farm, 'People on the farm'],
            'person': [...farm, 'People on the farm', 'Anna'],
            'medicine': [...farm, 'Medicine we use'],
            'new-product': [...farm, 'Medicine we use', 'Add a product'],
            'product': [...farm, 'Medicine we use', 'Sample Vaccine'],
            if (profile != Profile.worker) ...forWhoChangesTheHerd,
            if (profile == Profile.farmer) ...forFarmers,
          };
          for (final MapEntry(key: name, value: way) in ways.entries) {
            await ben.pickUp(tester);
            for (final step in way) {
              final sign = step.startsWith('(') ? step.substring(1, step.length - 1) : null;
              await tapOn(tester, sign == null ? inThisLanguage(step) : find.byTooltip(inThisLanguage(sign)));
            }
            expect(tester.takeException(), isNull, reason: name);
            expect(leftInEnglish(tester), isEmpty, reason: name);
            final picture = 'every-page-${profile.name}-$name-${width.round()}-$text';
            await savePicture(tester, spoken == Language.english ? picture : 'afrikaans/$picture');
          }
        },
      );
    }
  }

  /// Anna and Ben put Group 2 in different camps. These pages then get rows that are not there otherwise.
  const whileTheyDisagree = {
    'work': ['Work'],
    'vet-visit': ['Work', "Vet's visit"],
    'farm': ['Farm'],
    'group': ['Farm', 'Group 2'],
    'question': ['Work', 'Where is Group 2?'],
    'animal': ['Herd', '0017'],
  };
  for (final (width, height, text) in phones) {
    testWidgets('the pages fit while two phones disagree, $width by $height with letters $text', (
      tester,
    ) async {
      onPhone(tester, width: width, height: height, text: text);
      final (anna, ben) = await farmOfTwo(tester, profile: Profile.foreman);
      for (final (phone, camp) in [(anna, 'River'), (ben, 'Ridge')]) {
        phone.service.noSignal = true;
        await phone.pickUp(tester);
        for (final step in ['Farm', 'Group 2', 'Move', camp, 'Move Group 2 to $camp']) {
          await tapOn(tester, step);
        }
      }
      for (final phone in [anna, ben]) {
        phone.service.noSignal = false;
        await phone.pickUp(tester);
        for (var i = 0; i < 3; i++) {
          await tester.pump(const Duration(seconds: 16));
          await tester.pumpAndSettle();
        }
      }
      for (final MapEntry(key: name, value: way) in whileTheyDisagree.entries) {
        await ben.pickUp(tester);
        for (final step in way) {
          await tapOn(tester, step);
        }
        expect(tester.takeException(), isNull, reason: name);
        await savePicture(tester, 'disagree-$name-${width.round()}-$text');
      }
    });
  }
}
