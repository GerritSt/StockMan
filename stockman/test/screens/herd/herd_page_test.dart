import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/attention.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/farm/treatment.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/sample_farm.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/screens/farm_scope.dart';
import 'package:stockman/screens/herd/herd_filter.dart';
import 'package:stockman/screens/herd/herd_list.dart';
import 'package:stockman/screens/herd/herd_page.dart';
import 'package:stockman/screens/look/ear_tag.dart';
import 'package:stockman/screens/look/look.dart';
import 'package:stockman/sharing/farm_service.dart';
import 'package:stockman/sharing/farm_sharing.dart';

import '../../pictures.dart';
import '../../stand_ins.dart';

Future<FarmBook> sampleFarm() async {
  final book = await openBook(MemoryStore());
  await book.startFarm(name: 'Sample Farm', personName: 'Anna', sample: true);
  await book.addSampleHerd();
  return book;
}

Future<void> showHerd(WidgetTester tester, FarmBook book, {Widget page = const HerdPage()}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: farmTheme(),
      debugShowCheckedModeBanner: false,
      builder: (_, page) => OpenFarm(book: book, sharing: FarmSharing(book, const NoService()), child: page!),
      home: page,
    ),
  );
  await tester.pumpAndSettle();
}

/// The tags in view, from top to bottom.
List<String> tags(WidgetTester tester) => [
  for (final tag in tester.widgetList<EarTag>(find.byType(EarTag))) tag.tag,
];

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// The heading with this name, not a word in the list.
Finder heading(String title) =>
    find.descendant(of: find.byType(PinnedHeaderSliver), matching: find.text(title));

void main() {
  setUpAll(loadFonts);

  testWidgets('a tap on a heading sorts, and a second tap turns it around', (tester) async {
    onPhone(tester);
    final book = await sampleFarm();
    await showHerd(tester, book);
    expect(tags(tester).take(4), ['0008', '0011', '0014', '17']);
    await tap(tester, heading('Tag'));
    expect(tags(tester).first, 'N-05');

    await tap(tester, heading('Weight'));
    expect(tags(tester).take(3), ['C-14', 'C-11', '0042']);
    await tap(tester, heading('Weight'));
    expect(tags(tester).take(3), ['B-04', 'B-07', '31']);

    await tap(tester, heading('Kind'));
    expect(tags(tester).take(3), ['0008', '0011', '0017']);
    await tap(tester, heading('Kind'));
    expect(tags(tester).take(3), ['0340', 'C-11', 'C-14']);

    await tap(tester, heading('Group'));
    expect(tags(tester).take(3), ['0008', '0011', '0014']);
    await tap(tester, heading('Group'));
    expect(tags(tester).first, '0301');
  });

  testWidgets('cattle without a weight or group stay at the end, both ways', (tester) async {
    final book = await smallFarm(MemoryStore());
    await book.addCattle([const NewAnimal(tag: '5', colour: 'blue', kind: 'cow')]);
    final session = await book.startSession(groups: [book.farm.groups.first.id], jobs: const [Weigh()]);
    for (final (tag, kg) in [('0017', 334), ('17', 305)]) {
      final id = book.farm.cattle.firstWhere((animal) => animal.tag == tag).id;
      await book.record(session, id, const Weigh(), {Weigh.grams: kg * 1000});
    }
    await showHerd(tester, book);
    await tap(tester, heading('Weight'));
    expect(tags(tester), ['17', '0017', '5', '18', '204']);
    await tap(tester, heading('Weight'));
    expect(tags(tester), ['0017', '17', '5', '18', '204']);
    await tap(tester, heading('Group'));
    expect(tags(tester).last, '5');
    await tap(tester, heading('Group'));
    expect(tags(tester), ['204', '17', '0017', '18', '5']);

    await tap(tester, find.byTooltip('Filter'));
    expect(find.text('Sold or dead'), findsNothing, reason: 'none left this herd yet');
  });

  testWidgets('the filter only filters, and each filter in use has a label that takes it off', (
    tester,
  ) async {
    onPhone(tester, height: 720);
    debugDisableShadows = false;
    final book = await sampleFarm();
    await showHerd(tester, book);
    await tap(tester, heading('Weight'));
    await tap(tester, find.byTooltip('Filter'));
    await savePicture(tester, 'herd-and-animal-filter');
    await tap(tester, find.widgetWithText(OutlinedButton, 'Group 3'));
    await tap(tester, find.widgetWithText(OutlinedButton, 'Heifers'));
    await tap(tester, find.text('Show 2 cattle'));

    // Still by weight.
    expect(tags(tester), ['22', '0029']);
    expect(find.text('2 of 100 cattle'), findsOneWidget);
    expect(find.text('5 without a group'), findsNothing);
    await savePicture(tester, 'herd-and-animal-filtered');

    await tap(tester, find.bySemanticsLabel('Remove Heifers'));
    expect(find.text('7 of 100 cattle'), findsOneWidget);
    await tap(tester, find.byTooltip('Filter'));
    await tap(tester, find.text('Clear the filters'));
    await tap(tester, find.text('Show 100 cattle'));
    expect(find.text('100 cattle'), findsOneWidget);
    expect(find.text('Needs attention'), findsNothing);
    debugDisableShadows = true;
  });

  testWidgets('a search for 17 shows both animals apart, and a tap opens the right card', (tester) async {
    onPhone(tester, height: 720);
    debugDisableShadows = false;
    await showHerd(tester, await sampleFarm());
    await tap(tester, find.byTooltip('Find a tag number'));
    await tester.enterText(find.byType(TextField), '17');
    await tester.pumpAndSettle();
    expect(tags(tester), ['17', '0017', '0117', '0217', '0317']);
    await savePicture(tester, 'herd-and-animal-search');
    await tap(tester, find.text('0017'));
    expect(find.text('0017, not 17'), findsOneWidget);
    expect(find.text('Bonsmara cow'), findsOneWidget);
    await tap(tester, find.byTooltip('Close'));

    // A keyboard starts with small letters.
    await tester.enterText(find.byType(TextField), 'b-0');
    await tester.pumpAndSettle();
    expect(tags(tester), ['B-04', 'B-07']);
    debugDisableShadows = true;
  });

  testWidgets('100 cattle, and only the rows in view are built', (tester) async {
    onPhone(tester);
    final book = await sampleFarm();
    await showHerd(tester, book);
    expect(book.farm.cattle, hasLength(100));
    expect(tags(tester).length, inInclusiveRange(8, 20));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -20000));
    await tester.pumpAndSettle();
    expect(find.text('N-05').hitTestable(), findsOneWidget);
    expect(tags(tester).length, inInclusiveRange(8, 20));
    // The headings stay. Add cattle is only a plus, with its name for a screen reader.
    expect(heading('Weight').hitTestable(), findsOneWidget);
    expect(find.text('Add cattle').hitTestable(), findsNothing);
    final plus = tester.getSize(find.byTooltip('Add cattle'));
    expect(plus.shortestSide, inInclusiveRange(48, 56), reason: 'easy to hit, and small');
  });

  test('sorting by weight and finding a tag stay far under 100 ms with 100 cattle', () async {
    final book = await sampleFarm(), farm = book.farm;
    final watch = Stopwatch()..start();
    final byWeight = (HerdView()..sortBy(HerdColumn.weight)).cattleOf(farm, book.today);
    final found = farm.find('17');
    expect(watch.elapsedMilliseconds, lessThan(100));
    expect((byWeight.first.tag, found.first.tag), ('C-14', '17'));
  });

  testWidgets('one tag on two animals is marked, and the filter finds both', (tester) async {
    onPhone(tester);
    final book = await smallFarm(MemoryStore());
    // Two phones can do this while they don't know of each other. One phone refuses it.
    await book.save(
      Act.changeHerd,
      (_) => const Entry(
        'cattle-added',
        about: ['other'],
        changes: [
          Change('other', What.type, Type.animal),
          Change('other', What.tag, '18'),
          Change('other', What.colour, 'green'),
          Change('other', What.kind, 'steer'),
        ],
      ),
    );
    await showHerd(tester, book);
    expect(find.text('To check, two phones disagree'), findsNWidgets(2));
    await tap(tester, find.byTooltip('Filter'));
    await tap(tester, find.widgetWithText(OutlinedButton, 'Needs attention'));
    await tap(tester, find.text('Show 2 cattle'));
    expect(tags(tester), ['18', '18']);
    // The tags are the same, so the colour and kind tell which one was opened.
    await tap(tester, find.text('Steer'));
    expect(find.text('No group yet'), findsOneWidget);
  });

  testWidgets('another page can use the rows to pick cattle', (tester) async {
    final book = await smallFarm(MemoryStore());
    final picked = <String>[];
    await showHerd(
      tester,
      book,
      page: Scaffold(
        body: Column(
          children: [
            const HerdHeadings(last: SizedBox(width: 38)),
            for (final animal in book.farm.cattle)
              HerdRow(animal, onTap: () => picked.add(animal.tag), last: const SizedBox(width: 38)),
          ],
        ),
      ),
    );
    await tap(tester, find.text('0017'));
    expect(picked, ['0017']);
    expect(find.text('0017, not 17'), findsNothing);
  });

  testWidgets('shows in the list until when an animal may not be slaughtered', (tester) async {
    onPhone(tester, height: 720);
    debugDisableShadows = false;
    final book = await smallFarm(MemoryStore());
    final cow = book.farm.cattle.firstWhere((animal) => animal.tag == '17').id;
    await book.save(
      Act.recordWork,
      (_) => Entry('dosed', about: [cow], changes: [Change(cow, What.noSlaughterUntil, '2027-01-25')]),
    );
    await showHerd(tester, book);
    expect(find.text('No slaughter up to and including 25 Jan'), findsOneWidget);
    await savePicture(tester, 'herd-and-animal-slaughter');
    debugDisableShadows = true;
  });

  testWidgets('opens for one group, with its label and a way back', (tester) async {
    onPhone(tester);
    final book = await sampleFarm();
    final group = book.farm.groups[1].id;
    await showHerd(
      tester,
      book,
      page: Builder(
        builder: (context) =>
            TextButton(onPressed: () => openHerdOfGroup(context, group), child: const Text('See the cattle')),
      ),
    );
    await tap(tester, find.text('See the cattle'));
    expect(tags(tester), ['0042', '44', 'A-27', 'N-02', 'N-05']);
    expect(find.bySemanticsLabel('Remove Group 2'), findsOneWidget);
    await tap(tester, find.byType(BackButton));
    expect(find.text('See the cattle'), findsOneWidget);
  });

  testWidgets('a farmer can add and sort, a worker only looks', (tester) async {
    onPhone(tester);
    final book = await sampleFarm();
    await showHerd(tester, book);
    expect(find.text('5 without a group'), findsOneWidget);
    await tap(tester, find.byTooltip('Add cattle'));
    await savePicture(tester, 'cattle-in-out-pages-add');
    await tap(tester, find.text('Type the tags'));
    expect(find.text('0 added'), findsOneWidget);
    await tap(tester, find.byType(BackButton));
    await tap(tester, find.text('Put in a group'));
    expect(find.text('5 cattle without a group'), findsOneWidget);
    await tap(tester, find.text('Close'));
    await tap(tester, find.byTooltip('Groups and camps'));
    await tap(tester, find.text('New camp'));
    expect(find.text('Your camps'), findsOneWidget);
    await tap(tester, find.text('Cancel'));

    await book.save(
      Act.changePeople,
      (_) => Entry('profile-changed', changes: [Change('anna', What.profile, Profile.worker.name)]),
    );
    await tester.pumpAndSettle();
    for (final words in ['5 without a group', 'Put in a group']) {
      expect(find.text(words), findsNothing);
    }
    expect(find.byTooltip('Add cattle'), findsNothing);
    expect(find.byTooltip('Groups and camps'), findsNothing);
    await tap(tester, heading('Weight'));
    await tap(tester, find.text('C-14'));
    expect(find.text('Angus calf'), findsOneWidget);
  });

  testWidgets('the filter finds the cattle that need attention, and those that were sold or died', (
    tester,
  ) async {
    onPhone(tester);
    final book = await sampleFarm();
    String id(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
    await showHerd(tester, book);
    final waiting = book.farm.attention(book.today).map((one) => one.of).toSet().length;
    await book.treat(id('0017'), problem: 'Eye', checkAfter: 0);
    await book.sellCattle([id('0008')], to: 'auction', buyer: 'Sample Auctions');
    await book.recordDeath(id('0011'), cause: 'Lightning');
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Filter'));
    await tap(tester, find.text('Needs attention'));
    await tap(tester, find.text('Show ${waiting + 1 == 1 ? '1 animal' : '${waiting + 1} cattle'}'));
    expect(tags(tester), contains('0017'));

    await tap(tester, find.byTooltip('Filter'));
    await tap(tester, find.text('Sold or dead'));
    await savePicture(tester, 'cattle-in-out-pages-filter');
    await tap(tester, find.text('Show 3 cattle'));
    // 0126 was sold before in the sample farm.
    expect(tags(tester), ['0008', '0011', '0126']);
    expect(find.textContaining('Sold'), findsWidgets);
    expect(find.textContaining('Died'), findsOneWidget);
    await savePicture(tester, 'cattle-in-out-pages-gone');
    await tap(tester, find.bySemanticsLabel('Remove Sold or dead'));
    expect(tags(tester).first, '0014');
  });

  for (final (width, height, text) in [(360.0, 720.0, 1.0), (320.0, 600.0, 1.3)]) {
    testWidgets('fits at $width wide with text $text times', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      debugDisableShadows = false;
      await showHerd(tester, await sampleFarm());
      await savePicture(tester, 'herd-and-animal-list${text == 1 ? '' : '-small'}');
      await tap(tester, heading('Weight'));
      await tap(tester, heading('Weight'));
      await savePicture(tester, 'herd-and-animal-weight${text == 1 ? '' : '-small'}');
      await tap(tester, find.byTooltip('Filter'));
      await tap(tester, find.widgetWithText(OutlinedButton, 'Group 3'));
      debugDisableShadows = true;
    });
  }
}
