import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/screens/herd/add_cattle.dart';
import 'package:stockman/screens/herd/sort_cattle.dart';
import 'package:stockman/screens/look/ear_tag.dart';
import 'package:stockman/screens/people/feedback.dart';

import '../pictures.dart';
import '../stand_ins.dart';
import 'herd/on_farm.dart' show openOnFarm;
import 'work/correct_test.dart' show giveDose, openHalfDone, someDone;
import 'work/pick_bottle_test.dart' show openBottles;
import 'work/session_page_test.dart';

/// The smallest phone that still gets apps, with letters 1.3 times as large and the bars of Android. What
/// was once cut off or out of reach there must stay repaired.
const _height = 600.0, _keyboard = 250.0;

void smallPhone(WidgetTester tester) {
  onPhone(tester, width: 320, height: _height, text: 1.3);
  tester.view.padding = const FakeViewPadding(top: 48, bottom: 48);
}

/// Taps a field and types, with the phone's own keyboard over the lower part of the screen.
Future<void> typeInField(WidgetTester tester, String words) async {
  await tester.tap(find.byType(TextField).last);
  tester.view.viewInsets = const FakeViewPadding(bottom: _keyboard * 2);
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField).last, words);
  await tester.pumpAndSettle();
}

/// Whether the whole button is in sight: above the keyboard, and not cut off by the edge of its popup.
bool inSight(WidgetTester tester, Finder button) {
  final part = tester.getRect(find.ancestor(of: button, matching: find.byType(Scrollable)).first);
  final keyboard = _height - tester.view.viewInsets.bottom / 2, at = tester.getRect(button);
  return at.top >= part.top && at.bottom <= part.bottom && at.bottom <= keyboard;
}

/// The texts in which a word is cut in two, or that end in dots.
List<String> cutWords(WidgetTester tester, Finder part) {
  final cut = <String>[];
  void visit(RenderObject one) {
    if (one is RenderParagraph && one.hasSize) {
      final longest = one.getMinIntrinsicWidth(double.infinity);
      if (one.didExceedMaxLines || longest > one.size.width + 0.5) cut.add(one.text.toPlainText());
    }
    one.visitChildren(visit);
  }

  visit(tester.renderObject(part));
  return cut;
}

/// The part of the page that scrolls: a popup, a sheet or the page itself.
Finder scrolls() => find.byType(SingleChildScrollView).last;

void main() {
  setUpAll(loadFonts);

  testWidgets('no word of a saved weight, a dose or a skip is cut in two', (tester) async {
    smallPhone(tester);
    await openWork(
      tester,
      fill: (book) async {
        final id = await startBoth(book);
        await weigh(book, id, '0017', 348.5);
        await giveDose(book, id, '0017');
        await book.skip(id, idOf(book, '0011'), const [Weigh()], reason: 'Animal absent');
      },
    );
    await openHalfDone(tester);
    for (final (tag, line) in [('0017', '348.5 kg'), ('0011', 'Animal absent')]) {
      await openAnimal(tester, tag);
      expect(find.textContaining(line), findsOneWidget);
      expect(cutWords(tester, scrolls()), isEmpty);
      await savePicture(tester, 'small-phones-saved-$tag');
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('the button of a skip stays above the keyboard and comes into sight with a reason', (
    tester,
  ) async {
    smallPhone(tester);
    await openWork(tester, fill: startBoth);
    await openHalfDone(tester);
    await openAnimal(tester, '17');
    await tester.tap(find.bySemanticsLabel('Skip weight'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Animal absent'));
    await tester.pumpAndSettle();
    expect(inSight(tester, button('Skip weight for 17')), isTrue);
    await typeInField(tester, 'Jumped the fence');
    expect(inSight(tester, button('Skip weight for 17')), isTrue);
    await savePicture(tester, 'small-phones-skip');
  });

  testWidgets('a reason to finish brings the button to finish into sight', (tester) async {
    smallPhone(tester);
    await openWork(tester, fill: someDone);
    await openHalfDone(tester);
    await tap(tester, 'Finish session');
    // The sheet goes on below the edge, and a bar at the side says so.
    final bar = find.ancestor(of: scrolls(), matching: find.byType(Scrollbar));
    expect(tester.widget<Scrollbar>(bar.first).thumbVisibility, isTrue);
    // Scrolled until the reason just shows, so that everything below it is out of sight.
    await Scrollable.ensureVisible(tester.element(find.text('Animal absent')), alignment: 1);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Animal absent'));
    await tester.pumpAndSettle();
    expect(inSight(tester, button('Skip 7 and finish')), isTrue);
    await savePicture(tester, 'small-phones-finish');
  });

  testWidgets('a dose by weight and its button stay above the keyboard', (tester) async {
    smallPhone(tester);
    await openWork(
      tester,
      fill: (book) async {
        const label = Label(job: 'vaccinate', dose: 1000, perKg: 50, noSlaughter: 21);
        await weigh(book, await startBoth(book, label: label), '0017', 348.5);
      },
    );
    await openHalfDone(tester);
    await openAnimal(tester, '0017');
    await tap(tester, 'Give to 0017');
    await typeInField(tester, '7');
    expect(inSight(tester, find.widgetWithText(FilledButton, 'Yes, vaccine given')), isTrue);
    await savePicture(tester, 'small-phones-dose');
  });

  testWidgets('cattle without a group and the hints for a bottle can be read whole', (tester) async {
    smallPhone(tester);
    await openWork(
      tester,
      fill: (book) => book.addCattle([const NewAnimal(tag: '9', colour: 'yellow', kind: 'cow')]),
    );
    await tap(tester, 'Start new session');
    expect(find.text('No group yet'), findsOneWidget);
    expect(cutWords(tester, find.byType(Scaffold).last), isEmpty);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await openBottles(tester);
    expect(find.text('Each animal'), findsOneWidget);
    expect(cutWords(tester, scrolls()), isEmpty);
    await savePicture(tester, 'small-phones-bottle');
  });

  testWidgets('a warning about a typed tag is seen above the keys, and the page does not jump', (
    tester,
  ) async {
    final book = await smallFarm(MemoryStore());
    tester.view.padding = const FakeViewPadding(top: 48, bottom: 48);
    await openOnFarm(tester, book, openAddCattle, width: 320, height: _height, text: 1.3);
    final empty = tester.getSize(find.byType(BlankTag).first);
    for (final key in ['2', '0', '4']) {
      await tester.tap(find.text(key).last);
      await tester.pumpAndSettle();
    }
    final big = find.byWidgetPredicate((one) => one is EarTag && one.width > 50);
    expect(tester.getSize(big), empty);
    expect(inSight(tester, find.text('Already in the herd')), isTrue);
    await savePicture(tester, 'small-phones-tag');
  });

  testWidgets('words of a button that take two lines stand in its middle', (tester) async {
    final book = await smallFarm(MemoryStore());
    await book.addCattle([const NewAnimal(tag: '9', colour: 'yellow', kind: 'cow')]);
    await openOnFarm(tester, book, openSortCattle, width: 320, height: _height, text: 1.3);
    final words = find.text('Type the tags, group by group'), box = tester.getRect(words);
    expect(box.height, greaterThan(40), reason: 'it takes two lines');
    expect(tester.renderObject<RenderParagraph>(words).textAlign, TextAlign.center);
    await savePicture(tester, 'small-phones-middle');
  });

  testWidgets('feedback has whole words, and Send stays above the keyboard', (tester) async {
    final book = await smallFarm(MemoryStore());
    await openOnFarm(tester, book, openFeedback, width: 320, height: _height, text: 1.3);
    expect(cutWords(tester, scrolls()), isEmpty);
    await tap(tester, 'I miss something');
    await typeInField(tester, 'A list of bulls');
    expect(inSight(tester, button('Send')), isTrue);
    await savePicture(tester, 'small-phones-feedback');
  });
}
