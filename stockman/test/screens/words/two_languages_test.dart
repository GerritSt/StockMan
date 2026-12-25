import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/words/words.dart';

import '../../account/stand_in_account.dart';
import '../../afrikaans.dart';
import '../../day_steps.dart';
import '../../pictures.dart';
import '../../stand_ins.dart';
import '../people/two_phones.dart';
import '../start/open_app.dart' show anna, openFarm, openStockMan;

void main() {
  setUpAll(loadFonts);
  tearDown(() => language = Language.english);

  testWidgets('the first page asks the language, and the profile changes it, on this phone only', (
    tester,
  ) async {
    onPhone(tester);
    final files = MemoryFiles();
    await openStockMan(tester, files: files, account: StandInAccount());
    expect(find.text('Your herd, on your phone.'), findsOneWidget);
    await tapOn(tester, 'Afrikaans');
    expect(find.text(tr('Your herd, on your phone.')), findsOneWidget);
    expect(find.text('Your herd, on your phone.'), findsNothing);
    expect(files.chosenLanguage, 'af');
    await savePicture(tester, 'afrikaans/first-page');

    await openStockMan(tester, files: files, account: await anna());
    await tapOn(tester, tr('Try a sample farm'));
    final told = openFarm(tester).farm.records.length;
    await tapOn(tester, find.byTooltip(tr('Your profile')));
    await tapOn(tester, 'Taal (Language)');
    await savePicture(tester, 'afrikaans/choose-language');
    await tapOn(tester, 'English');
    expect(files.chosenLanguage, 'en');
    // The page that was open stays open, and only its words change.
    expect(find.text('Profile'), findsWidgets);
    expect(openFarm(tester).farm.records, hasLength(told));
  });

  /// The same work, as someone with the app in [spoken] does it. Gives what was written down.
  Future<List<String>> work(WidgetTester tester, Language spoken) async {
    onPhone(tester);
    final (_, ben) = await farmOfTwo(tester, profile: Profile.farmer);
    ben.service.noSignal = true;
    await ben.pickUp(tester);
    final before = openFarm(tester).farm.records.length;
    language = spoken;
    for (final way in [
      ['Herd', '(Groups and camps)', 'New group', 'Make Group 7'],
      ['Herd', '0017', 'Missing', 'Mark 0017 as missing'],
      ['Herd', '0011', 'Death', 'Illness', 'Record the death of 0011', 'Yes, 0011 died'],
      ['Work', 'Dip', 'Group 2', 'Sample Dip', 'Dip 5 cattle', 'Yes, dipped'],
    ]) {
      await ben.pickUp(tester);
      for (final step in way) {
        final sign = step.startsWith('(') ? step.substring(1, step.length - 1) : null;
        await tapOn(tester, sign == null ? inThisLanguage(step) : find.byTooltip(inThisLanguage(sign)));
        await tester.pump(const Duration(milliseconds: 500));
      }
    }
    final farm = openFarm(tester).farm;
    final places = <String, int>{};
    // An animal or a group has another long name on every farm. Its place in the farm is the same.
    String same(String line) => line.replaceAllMapped(
      RegExp(r'id-\d+-\d+'),
      (one) => '#${places.putIfAbsent(one[0]!, () => places.length)}',
    );
    return [
      for (final one in farm.records.skip(before))
        same('${one.kind} ${one.about} ${one.data} ${one.changes.map((it) => it.toLine())} ${one.reason}'),
    ];
  }

  testWidgets('the same work gives the same records in both languages', (tester) async {
    final english = await work(tester, Language.english);
    language = Language.english;
    final afrikaans = await work(tester, Language.afrikaans);
    expect(english.length, greaterThanOrEqualTo(4));
    expect(afrikaans, english);
  });
}
