import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/details.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/sessions.dart';

import '../../pictures.dart';
import '../start/open_app.dart' show mainButton, phones, tap;
import '../work/session_page_test.dart' show idOf, openWork;
import 'open_farm.dart';

/// Group 3 in Ridge has eight calves of 7 months. 036 is younger, nobody knows what 035 is, and 037 was castrated.
Future<void> _calves(FarmBook book) async {
  final group = await book.addGroup('3', camp: book.farm.camps.first), born = book.today.plus(-220);
  await book.addCattle([
    for (final tag in ['0009', '0014', '0021'])
      NewAnimal(tag: tag, colour: 'blue', kind: 'cow', group: group),
    NewAnimal(tag: '035', colour: 'yellow', kind: 'calf', group: group, born: born),
  ]);
  for (final (mother, tags, sex, days) in [
    ('0009', ['31', '031', '033'], NewCalf.female, 220),
    ('0014', ['032', '037', '038'], NewCalf.male, 220),
    ('0021', ['036'], NewCalf.male, 95),
  ]) {
    await book.recordBirth(idOf(book, mother), [
      for (final tag in tags) NewCalf(sex: sex, tag: tag, colour: 'yellow'),
    ], on: book.today.plus(-days));
  }
  await book.fixDetail(idOf(book, '037'), Detail.kind, steerCalf);
}

/// Scrolls from the top until it stands free of the headings that stay in view, and taps it.
Future<void> tapInList(WidgetTester tester, Finder finder) async {
  final list = find.byType(CustomScrollView);
  await tester.drag(list, const Offset(0, 3000));
  await tester.pumpAndSettle();
  for (var steps = 0; finder.hitTestable().evaluate().isEmpty && steps < 60; steps++) {
    await tester.dragFrom(tester.getCenter(list), const Offset(0, -40));
    await tester.pumpAndSettle();
  }
  expect(finder.hitTestable(), findsWidgets);
  await tester.tap(finder.hitTestable().first);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadFonts);

  Finder move(String words) => find.bySemanticsLabel(words);
  String kind(WidgetTester tester, String tag) => bookOf(tester).farm.animal(idOf(bookOf(tester), tag))!.kind;

  Future<void> type(WidgetTester tester, String keys) async {
    for (final key in keys.split('')) {
      await tester.tap(find.text(key).last);
      await tester.pump();
    }
  }

  for (final (width, height, text) in phones) {
    testWidgets('seven calves go and one stays, $width by $height at $text', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      await openWork(tester, fill: _calves);
      final small = width == 320 && text == 1.3, normal = width == 360 && text == 1;
      await tap(tester, 'Wean');
      expect(find.text('Going  8'), findsOneWidget);
      expect(find.text('Staying  0'), findsWidgets, reason: 'in view, also when the list is longer');
      expect(mainButton(tester), ('Is 035 a heifer or a bull?', false));
      if (normal) await savePicture(tester, 'wean-calves-list');
      if (small) await savePicture(tester, 'wean-calves-list-320-1.3');

      await tapInList(tester, move('036 stays'));
      expect(find.text('Going  7'), findsOneWidget);
      expect(find.text('Staying  1'), findsWidgets);
      await tapInList(tester, move('Weigh 031'));
      await type(tester, '214');
      if (normal) await savePicture(tester, 'wean-calves-weight');
      if (small) await savePicture(tester, 'wean-calves-weight-320-1.3');
      await tap(tester, '031 weighs 214 kg');
      expect(find.text('214'), findsOneWidget);
      await tapInList(tester, find.text('Heifer'));
      expect(mainButton(tester), ('Choose where they go', false));

      await tapInList(tester, find.text('Choose'));
      expect(find.text('They stay in Group 3'), findsOneWidget);
      if (normal) await savePicture(tester, 'wean-calves-where');
      await tap(tester, 'Group 1');
      expect(mainButton(tester), ('Wean 7 calves', true));
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(find.text('Staying  1'), findsOneWidget, reason: 'the heading at the bottom is gone');
      if (normal) await savePicture(tester, 'wean-calves-ready');
      if (small) await savePicture(tester, 'wean-calves-ready-320-1.3');
      expect(tester.takeException(), isNull);

      // Two quick taps save once.
      final before = storeOf(tester).own.length;
      await tester.tap(find.text('Wean 7 calves'));
      await tester.tap(find.text('Wean 7 calves'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(storeOf(tester).own, hasLength(before + 1));
      expect(find.text('7 calves weaned, now in Group 1'), findsOneWidget);
      if (normal) await savePicture(tester, 'wean-calves-saved');
      expect(
        [
          for (final tag in ['31', '031', '032', '035', '036', '037']) kind(tester, tag),
        ],
        ['heifer', 'heifer', 'bull', 'heifer', 'calf', 'steer'],
      );
      final farm = bookOf(tester).farm;
      expect(farm.lastWeight(idOf(bookOf(tester), '031'))!.data[Weigh.grams], 214000);
      expect(farm.lastWeight(idOf(bookOf(tester), '31')), isNull);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect((kind(tester, '031'), kind(tester, '035')), ('calf', 'calf'));
    });
  }

  testWidgets('a calf moves by its words too, and comes back without losing its weight', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: _calves);
    await tap(tester, 'Wean');
    await tapInList(tester, move('Weigh 31'));
    await type(tester, '205.5');
    await tap(tester, '31 weighs 205.5 kg');
    await tapInList(tester, find.text('Heifer calf'));
    expect(find.text('Going  7'), findsOneWidget);
    expect(find.text('205.5'), findsNothing, reason: 'a calf that stays is not weighed');
    await tapInList(tester, move('31 goes'));
    expect(find.text('205.5'), findsOneWidget);
    await tapInList(tester, find.text('205.5'));
    await tap(tester, 'Remove');
    expect(find.text('205.5'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('The weaning is not saved'), findsNothing, reason: 'nothing is filled in');
  });

  testWidgets('an odd weight is typed twice, and leaving asks first', (tester) async {
    onPhone(tester);
    await openWork(
      tester,
      fill: (book) async {
        await _calves(book);
        final session = await book.startSession(groups: [book.farm.groups.last.id], jobs: const [Weigh()]);
        await book.record(session, idOf(book, '31'), const Weigh(), const {Weigh.grams: 200000});
        await book.finishSession(session, reason: 'Later');
      },
    );
    await tap(tester, 'Wean');
    await tapInList(tester, move('Weigh 31'));
    await type(tester, '20.5');
    await tap(tester, '31 weighs 20.5 kg');
    expect(find.textContaining('Far from 200 kg'), findsOneWidget);
    await type(tester, '20.5');
    await tap(tester, '31 weighs 20.5 kg');
    expect(find.text('20.5'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('The weaning is not saved'), findsOneWidget);
    await tap(tester, 'Keep recording');
    expect(find.text('20.5'), findsOneWidget);
  });

  testWidgets('a phone that can\'t write says so, and all that was filled in stays', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: _calves);
    await tap(tester, 'Wean');
    await tapInList(tester, move('035 stays'));
    await tapInList(tester, find.text('Choose'));
    await tap(tester, 'They stay in Group 3');
    storeOf(tester).fails = true;
    await tap(tester, 'Wean 7 calves');
    expect(find.textContaining('Not saved'), findsOneWidget);
    expect(kind(tester, '031'), 'calf');
    storeOf(tester).fails = false;
    await tap(tester, 'Wean 7 calves');
    expect(find.text('7 calves weaned'), findsWidgets);
    expect((kind(tester, '031'), kind(tester, '035')), ('heifer', 'calf'));
  });

  testWidgets('a farm without calves says so', (tester) async {
    onPhone(tester);
    await openWork(tester);
    await tap(tester, 'Wean');
    expect(mainButton(tester), ('No group has calves', false));
  });
}
