import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/breed.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/dose.dart';
import 'package:stockman/farm/jobs/vaccinate.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/sample_farm.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/screens/farm_scope.dart';
import 'package:stockman/screens/herd/animal_card.dart';
import 'package:stockman/screens/look/ear_tag.dart';
import 'package:stockman/screens/look/look.dart';
import 'package:stockman/sharing/farm_service.dart';
import 'package:stockman/sharing/farm_sharing.dart';

import '../../pictures.dart';
import '../../stand_ins.dart';
import 'on_farm.dart' show tapOn, type;

String idOf(FarmBook book, String tag) => book.farm.cattle.firstWhere((animal) => animal.tag == tag).id;

/// Opens the card of an animal over an empty page.
Future<void> showCard(WidgetTester tester, FarmBook book, String animal) async {
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      theme: farmTheme(),
      debugShowCheckedModeBanner: false,
      builder: (_, page) => OpenFarm(book: book, sharing: FarmSharing(book, const NoService()), child: page!),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(onPressed: () => openAnimal(context, animal), child: const Text('Open')),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

/// All words on the card from top to bottom, without the button behind it.
List<String> wordsOn(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(find.byType(Text)))
    if ((text.data ?? text.textSpan!.toPlainText()) case final words when words != 'Open') words,
];

const _label = Label(job: 'vaccinate', dose: 2000, noSlaughter: 21);

Future<Bottle> newBottle(FarmBook book) async => Bottle(
  product: await book.saveProduct(name: 'Sample Vaccine', label: _label),
  name: 'Sample Vaccine',
  batch: '007',
  expires: '2027-06',
  label: _label,
);

void main() {
  setUpAll(loadFonts);

  testWidgets('names the tag, kind, breed, group and camp, and the tag that looks alike', (tester) async {
    onPhone(tester);
    final book = await smallFarm(MemoryStore());
    await book.addBreed(idOf(book, '0017'), Breed.eighths({'Bonsmara': 5, 'Angus': 3}));
    await showCard(tester, book, idOf(book, '0017'));

    final tag = tester.widget<EarTag>(find.byType(EarTag));
    expect((tag.tag, tag.colour), ('0017', 'yellow'));
    for (final words in ['Bonsmara × Angus cow', 'Group 1', 'Hill', '0017, not 17']) {
      expect(find.text(words), findsOneWidget);
    }
    expect(find.textContaining('⅝ Bonsmara, ⅜ Angus'), findsWidgets);

    await showCard(tester, book, idOf(book, '17'));
    expect(find.text('17, not 0017'), findsOneWidget);
    expect(find.textContaining('Not known'), findsOneWidget);
    await showCard(tester, book, idOf(book, '204'));
    expect(find.textContaining(', not '), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(EarTag), findsNothing);
  });

  testWidgets('tells the history, the newest first, with what was corrected and taken back', (tester) async {
    onPhone(tester);
    final book = await smallFarm(MemoryStore()), cow = idOf(book, '0017');
    final [one, two] = [for (final group in book.farm.groups) group.id];
    const weigh = Weigh(), vaccinate = Vaccinate();
    final bottle = await newBottle(book);
    final session = await book.startSession(
      groups: [one],
      jobs: const [weigh, vaccinate],
      bottles: {vaccinate.id: bottle},
    );
    await book.record(session, cow, weigh, {Weigh.grams: 438000});
    await book.correct(session, cow, weigh, {Weigh.grams: 348500}, reason: 'Entered wrong');
    await book.record(session, cow, vaccinate, Dose.dataOf(bottle, given: 6500));
    await book.takeBack(session, cow, vaccinate, reason: 'Wrong animal');
    // What is left is skipped while finishing, and that stands in the history too.
    await book.finishSession(session, reason: 'Rain');
    await book.moveGroup(one, camp: book.farm.group(two)!.camp!);
    await book.sortInto(two, [cow]);
    // Its old group moves on without it.
    await book.moveGroup(one, camp: await book.addCamp('Dam'));
    await showCard(tester, book, cow);

    final words = wordsOn(tester).where((one) => !RegExp(r'^(Today|Anna, \d\d:\d\d)$').hasMatch(one));
    // Below the breed and its button.
    expect(words.skipWhile((one) => !one.startsWith('Breed')).skip(2), [
      'Put in Group 2',
      'From Group 1',
      'Moved to Valley',
      'With Group 1',
      'Vaccinate skipped',
      'Rain',
      'Not vaccinated after all',
      'Was 6.5 ml Sample Vaccine, batch 007: Wrong animal',
      'Weighed',
      '348.5 kg',
      'Was 438 kg: Entered wrong',
      'Joined the herd',
    ]);
    // The dose was taken back, so nothing keeps it from slaughter.
    expect(find.textContaining('No slaughter'), findsNothing);
  });

  testWidgets('a discarded session stays in the history and does not count', (tester) async {
    final book = await smallFarm(MemoryStore()), cow = idOf(book, '17');
    final session = await book.startSession(groups: [book.farm.groups.first.id], jobs: const [Weigh()]);
    await book.record(session, cow, const Weigh(), {Weigh.grams: 305000});
    await book.discardSession(session, reason: 'Practice');
    await showCard(tester, book, cow);
    expect(find.text('305 kg'), findsOneWidget);
    expect(find.text('Does not count, the session was discarded'), findsOneWidget);
  });

  testWidgets('says until when it may not be slaughtered', (tester) async {
    final book = await smallFarm(MemoryStore()), cow = idOf(book, '17');
    final bottle = await newBottle(book);
    final session = await book.startSession(
      groups: [book.farm.groups.first.id],
      jobs: const [Vaccinate()],
      bottles: {'vaccinate': bottle},
    );
    await book.record(session, cow, const Vaccinate(), Dose.dataOf(bottle));
    await showCard(tester, book, cow);
    expect(find.text('No slaughter until 25 Jan'), findsOneWidget);
    expect(find.text('Sample Vaccine, batch 007'), findsOneWidget);
  });

  testWidgets('those that stay behind did not move along, and the new group is named', (tester) async {
    final book = await smallFarm(MemoryStore()), stays = idOf(book, '17');
    final [one, two] = [for (final group in book.farm.groups) group];
    await book.moveGroup(one.id, camp: two.camp!, stay: [stays], stayInNew: '3');
    await showCard(tester, book, stays);
    expect(find.text('Put in Group 3'), findsOneWidget);
    expect(find.textContaining('Moved to'), findsNothing);
    await showCard(tester, book, idOf(book, '0017'));
    expect(find.text('Moved to Valley'), findsOneWidget);
  });

  testWidgets('an animal that lost its tag can get its first one, but not from a worker', (tester) async {
    final book = await smallFarm(MemoryStore()), cow = idOf(book, '18');
    await book.save(
      Act.answerQuestions,
      (_) => Entry('question-answered', about: [cow], changes: [Change(cow, What.tag, '')]),
    );
    await showCard(tester, book, cow);
    expect(find.text('No tag yet'), findsOneWidget);
    expect(find.text('Tag 18 went to another animal'), findsOneWidget);
    await tester.tap(find.widgetWithText(OutlinedButton, 'First tag'));
    await tester.pumpAndSettle();
    expect(find.text('Cow, was 18'), findsOneWidget);

    await type(tester, '181');
    await tester.pumpAndSettle();
    await tapOn(tester, 'Save tag 181');
    expect(find.text('First tag 181'), findsOneWidget);
    await book.changeTag(cow, tag: '182', colour: 'blue', reason: 'Lost');
    await tester.pumpAndSettle();
    expect(find.text('New tag 182'), findsOneWidget);
    expect(find.text('Was 181'), findsOneWidget);

    await book.changeTag(cow, tag: '18', colour: 'blue');
    await book.save(
      Act.changePeople,
      (_) => Entry(
        'profile-changed',
        changes: [Change('anna', What.profile, Profile.worker.name), Change(cow, What.tag, '')],
      ),
    );
    await showCard(tester, book, cow);
    expect(find.text('No tag yet'), findsOneWidget);
    expect(find.byType(OutlinedButton), findsNothing);
  });

  testWidgets('one animal that two phones added has the history of both', (tester) async {
    final book = await smallFarm(MemoryStore()), cow = idOf(book, '17'), twin = idOf(book, '18');
    final session = await book.startSession(groups: [book.farm.groups.first.id], jobs: const [Weigh()]);
    await book.record(session, twin, const Weigh(), {Weigh.grams: 305000});
    await book.save(
      Act.answerQuestions,
      (_) => Entry(
        'question-answered',
        about: [cow, twin],
        changes: [Change(twin, What.sameAs, cow), Change(twin, What.left, 'same')],
      ),
    );
    await showCard(tester, book, cow);
    expect(find.text('305 kg'), findsOneWidget);
    expect(find.text('Was added twice'), findsOneWidget);
    // Both were added in one go here, so that is told once.
    expect(find.text('Joined the herd'), findsOneWidget);
  });

  testWidgets('older work names the person when there are more people on the farm', (tester) async {
    final book = await openBook(MemoryStore());
    await book.startFarm(name: 'Sample Farm', personName: 'Anna', sample: true);
    await book.addSampleHerd();
    await showCard(tester, book, idOf(book, '0017'));
    expect(find.text('Anna'), findsNothing);
    await book.save(
      Act.changePeople,
      (_) => const Entry(
        'person-joined',
        changes: [Change('ben', What.type, Type.person), Change('ben', What.name, 'Ben')],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Anna'), findsNWidgets(5));
  });

  testWidgets('something that a newer app recorded is not hidden', (tester) async {
    final book = await smallFarm(MemoryStore()), cow = idOf(book, '18');
    await book.save(Act.changeHerd, (_) => Entry('horns-removed', about: [cow]));
    await showCard(tester, book, cow);
    expect(find.text('Update the app to see this'), findsOneWidget);
  });

  for (final (width, height, text) in [(360.0, 720.0, 1.0), (320.0, 600.0, 1.3)]) {
    testWidgets('fits at $width wide with text $text times', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      debugDisableShadows = false;
      final book = await openBook(MemoryStore());
      await book.startFarm(name: 'Sample Farm', personName: 'Anna', sample: true);
      await book.addSampleHerd();
      for (final tag in ['0014', '0023', '0017']) {
        await showCard(tester, book, idOf(book, tag));
      }
      expect(find.text('0017, not 17'), findsOneWidget);
      await savePicture(tester, 'herd-and-animal-card${text == 1 ? '' : '-small'}');
      debugDisableShadows = true;
    });
  }
}
