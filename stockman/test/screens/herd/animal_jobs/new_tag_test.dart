import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/attention.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/record.dart';

import '../../../pictures.dart';
import '../../../stand_ins.dart';
import 'on_card.dart';

/// 18 loses its tag, as when two phones used the same one. Gives the ID of the animal.
Future<String> withoutTag(FarmBook book) async {
  final cow = animal(book, '18').id;
  await book.save(
    Act.answerQuestions,
    (_) => Entry('question-answered', about: [cow], changes: [Change(cow, What.tag, '')]),
  );
  return cow;
}

void main() {
  setUpAll(loadFonts);

  testWidgets('a new tag keeps the animal, warns for look-alikes and can be undone', (tester) async {
    final book = await smallFarm(MemoryStore()), cow = animal(book, '0017').id;
    // 18 had 99 before.
    await book.changeTag(animal(book, '18').id, tag: '99', colour: 'blue');
    await book.changeTag(animal(book, '99').id, tag: '18', colour: 'blue');
    await openCard(tester, book, '0017');
    await tapOn(tester, 'New tag');
    expect(isOff(tester, 'Type the new number'), isTrue);
    await type(tester, '18');
    await tester.pumpAndSettle();
    expect(isOff(tester, '18 is already in the herd'), isTrue);
    for (var i = 0; i < 2; i++) {
      await tapOn(tester, find.byIcon(Icons.backspace_outlined));
    }
    await type(tester, '99');
    await tester.pumpAndSettle();
    expect(find.text('18 had this number before'), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await tapOn(tester, find.byIcon(Icons.backspace_outlined));
    }
    await type(tester, '0204');
    await tester.pumpAndSettle();
    expect(find.text('204 is also in the herd'), findsOneWidget);
    expect(isOff(tester, 'Choose what happened to 0017'), isTrue);
    await tapOn(tester, 'Lost');
    await tapOn(tester, find.bySemanticsLabel('Green tag'));
    await savePicture(tester, 'animal-jobs-new-tag');
    await tapOn(tester, 'Give 0017 the tag 0204');

    expect(find.text('0017 is now 0204'), findsOneWidget);
    expect((book.farm.animal(cow)!.tag, book.farm.animal(cow)!.colour), ('0204', 'green'));
    await tester.pumpAndSettle();
    await waitForMessage(tester);
    await tapOn(tester, 'Open');
    expect(find.text('Was 0017'), findsNWidgets(2), reason: 'below its tag, and in the history');
    expect(find.text('Lost'), findsOneWidget);
  });

  testWidgets('undo gives the old tag back', (tester) async {
    final book = await smallFarm(MemoryStore()), cow = animal(book, '0017').id;
    await openCard(tester, book, '0017');
    await tapOn(tester, 'New tag');
    await type(tester, '55');
    await tester.pumpAndSettle();
    await tapOn(tester, 'Wrong');
    await tapOn(tester, 'Give 0017 the tag 55');
    await tapOn(tester, 'Undo');
    expect(book.farm.animal(cow)!.tag, '0017');
    expect(book.farm.oldTags(cow), isEmpty);
  });

  testWidgets('the tag of an animal that died is not given to another one', (tester) async {
    final book = await smallFarm(MemoryStore());
    await book.recordDeath(animal(book, '18').id, cause: 'illness');
    await openCard(tester, book, '0017');
    await tapOn(tester, 'New tag');
    await type(tester, '18');
    await tester.pumpAndSettle();
    expect(isOff(tester, '18 left the herd, use another'), isTrue);
  });

  testWidgets('a worker can give the first tag as well', (tester) async {
    final book = await smallFarm(MemoryStore()), cow = await withoutTag(book);
    await becomeWorker(book);
    await openCard(tester, book, '');
    expect(find.text('Tag 18 went to another animal'), findsOneWidget);
    await tapOn(tester, 'Update');
    await tapOn(tester, 'Type the tag number');
    expect(find.text('Was 18'), findsOneWidget);
    expect(find.text('Old tag'), findsNothing, reason: 'there is none');
    await type(tester, '181');
    await tester.pumpAndSettle();
    await tapOn(tester, 'Save tag 181');
    expect(book.farm.animal(cow)!.tag, '181');
    await waitForMessage(tester);
    await tapOn(tester, 'Open');
    expect(find.text('First tag 181'), findsOneWidget);
  });

  testWidgets('an animal can stay without a tag', (tester) async {
    final book = await smallFarm(MemoryStore()), cow = await withoutTag(book);
    await openCard(tester, book, '');
    await tapOn(tester, 'Update');
    await tapOn(tester, 'It stays without a tag');
    expect(find.text('This animal stays without a tag'), findsOneWidget);
    expect(book.farm.attention(today), isEmpty);
    await waitForMessage(tester);
    await tapOn(tester, 'Open');
    expect(find.text('No tag yet'), findsOneWidget);
    expect(find.text('Update'), findsNothing);
    expect(book.farm.waiting(cow, Waits.noTag)!.quiet, isTrue);
  });

  testWidgets('it fits on a small phone', (tester) async {
    final book = await smallFarm(MemoryStore());
    await openCard(tester, book, '0017', width: 320, height: 560, text: 1.3);
    await tapOn(tester, 'New tag');
    await type(tester, '0204');
    await tester.pumpAndSettle();
    await savePicture(tester, 'animal-jobs-new-tag-small');
    await tapOn(tester, 'Damaged');
    expect(button('Give 0017 the tag 0204').hitTestable(), findsOneWidget);
  });
}
