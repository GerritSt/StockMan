import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/people.dart';

import '../day_steps.dart';
import '../pictures.dart';
import 'people/two_phones.dart';
import 'start/open_app.dart' show phones;

/// Opens every page as farmer, foreman and worker, on a normal and a very small phone. A test of Flutter
/// fails by itself when something doesn't fit.
void main() {
  setUpAll(loadFonts);

  /// The way to each page: what to tap, one after another. Each way starts on the page with the buttons.
  const forEveryone = {
    'work': ['Work'],
    'find': ['Work', '(Find a tag number)'],
    'new-session': ['Work', 'Start new session'],
    'bottles': ['Work', 'Start new session', 'Group 2', 'Vaccinate', 'Choose the bottle'],
    'bottle': ['Work', 'Start new session', 'Group 2', 'Vaccinate', 'Choose the bottle', 'Sample Vaccine'],
    'herd': ['Herd'],
    'filter': ['Herd', '(Filter)'],
    'animal': ['Herd', '0017'],
    'profile': ['Work', '(Your profile)'],
    'people': ['Work', '(Your profile)', 'People'],
    'person': ['Work', '(Your profile)', 'People', 'Anna'],
    'medicine': ['Work', '(Your profile)', 'Medicine'],
    'feedback': ['Work', '(Your profile)', 'Send feedback'],
  };
  const forWhoChangesTheHerd = {
    'earlier-work': ['Work', 'All earlier work'],
    'farm': ['Farm'],
    'group': ['Farm', 'Group 2'],
    'move': ['Farm', 'Group 2', 'Move'],
    'rename': ['Farm', 'Group 2', 'Rename'],
    'add-to-group': ['Farm', 'Group 2', 'Add cattle'],
    'add-cattle': ['Herd', 'Add cattle'],
    'sort': ['Herd', 'Put in a group'],
    'groups-and-camps': ['Herd', '(Groups and camps)'],
    'new-group': ['Herd', '(Groups and camps)', 'New group'],
    'new-camp': ['Herd', '(Groups and camps)', 'New camp'],
    'change-group': ['Herd', '0017', 'Change group'],
    'invite': ['Work', '(Your profile)', 'People', 'Invite someone'],
  };

  for (final profile in Profile.values) {
    for (final (width, height, text) in phones) {
      testWidgets('every page of a ${profile.name} fits, $width by $height with letters $text', (
        tester,
      ) async {
        onPhone(tester, width: width, height: height, text: text);
        final (_, ben) = await farmOfTwo(tester, profile: profile);
        ben.service.noSignal = true;
        final ways = {...forEveryone, if (profile != Profile.worker) ...forWhoChangesTheHerd};
        for (final MapEntry(key: name, value: way) in ways.entries) {
          await ben.pickUp(tester);
          for (final step in way) {
            final sign = step.startsWith('(') ? step.substring(1, step.length - 1) : null;
            await tapOn(tester, sign == null ? step : find.byTooltip(sign));
          }
          expect(tester.takeException(), isNull, reason: name);
          await savePicture(tester, 'every-page-${profile.name}-$name-${width.round()}-$text');
        }
      });
    }
  }
}
