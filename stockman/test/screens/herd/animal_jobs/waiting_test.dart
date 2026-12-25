import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/attention.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/treatment.dart';

import '../../../pictures.dart';
import '../../../stand_ins.dart';
import 'on_card.dart';

/// Missing and found, reminders, and looking at an animal again.
void main() {
  setUpAll(loadFonts);

  List<String> waits(FarmBook book) => [
    for (final one in book.farm.attention(today)) '${one.waits.name} ${book.farm.animal(one.of)!.tag}',
  ];

  testWidgets('missing with the day and a case number, and found again', (tester) async {
    final book = await smallFarm(MemoryStore());
    await openCard(tester, book, '0017');
    await tapOn(tester, 'Missing');
    await tapOn(tester, 'Yesterday');
    await fill(tester, 'Police case', '12/1/2027');
    await savePicture(tester, 'animal-jobs-missing');
    await tapOn(tester, 'Mark 0017 as missing');
    expect(find.text('0017 marked missing'), findsOneWidget);
    expect(waits(book), ['missing 0017']);
    expect(book.farm.cattle, hasLength(4), reason: 'it stays in the herd');

    await waitForMessage(tester);
    await tapOn(tester, 'Open');
    expect(find.text('Missing since yesterday'), findsOneWidget);
    expect(find.text('Case 12/1/2027'), findsOneWidget);
    expect(find.text('Missing'), findsOneWidget, reason: 'in the history, and no button any more');
    await tapOn(tester, 'Update');
    await savePicture(tester, 'animal-jobs-found');
    await tapOn(tester, 'Still missing, stop reminding me');
    expect(find.text('0017 stays missing, no more reminders'), findsOneWidget);
    expect(waits(book), isEmpty);
    await waitForMessage(tester);

    await tapOn(tester, 'Open');
    await tapOn(tester, 'Update');
    expect(find.text('Still missing, stop reminding me'), findsNothing);
    await tapOn(tester, 'Found');
    expect(find.text('0017 found'), findsOneWidget);
    expect(animal(book, '0017').isMissing, isFalse);
    await tapOn(tester, 'Undo');
    expect(animal(book, '0017').isMissing, isTrue);
  });

  testWidgets('a reminder for today waits at once, and is done or comes again', (tester) async {
    final book = await smallFarm(MemoryStore());
    await openCard(tester, book, '18');
    await tapOn(tester, 'Remind me');
    expect(isOff(tester, 'Type what to remember'), isTrue);
    await fill(tester, 'Remember', 'Call the vet');
    await savePicture(tester, 'animal-jobs-remind');
    await tapOn(tester, 'Remind me today');
    expect(find.text('Reminder for 18 today'), findsOneWidget);
    expect(waits(book), ['reminder 18']);

    await waitForMessage(tester);
    await tapOn(tester, 'Open');
    await tapOn(tester, 'Update');
    await tapOn(tester, '3 days');
    await savePicture(tester, 'animal-jobs-remind-again');
    await tapOn(tester, 'Remind me on 7 Jan');
    expect(waits(book), isEmpty);
    await waitForMessage(tester);
    await tapOn(tester, 'Open');
    expect(find.text('Call the vet, 7 Jan'), findsWidgets);

    // A second one would take the place of the first.
    await tapOn(tester, 'Remind me');
    expect(find.text('This takes the place of: Call the vet'), findsOneWidget);
    await tester.tap(find.byTooltip('Back to the card'));
    await tester.pumpAndSettle();
    await tapOn(tester, 'Update');
    await tapOn(tester, 'Done');
    expect(book.farm.attentionOf(animal(book, '18').id), isEmpty);
  });

  testWidgets('a reminder on a day and time of the farmer', (tester) async {
    final book = await smallFarm(MemoryStore());
    await openCard(tester, book, '18');
    await tapOn(tester, 'Remind me');
    await fill(tester, 'Remember', 'Call the vet');
    await tapOn(tester, 'Custom');
    expect(isOff(tester, 'Choose the day'), isTrue);
    await tapOn(tester, 'Day');
    await tester.tap(find.text('9'));
    await tester.pumpAndSettle();
    await tapOn(tester, 'OK');
    await tapOn(tester, 'Time');
    await tapOn(tester, 'OK');
    await tapOn(tester, 'Remind me on 9 Jan at 08:00');
    final reminder = book.farm.waiting(animal(book, '18').id, Waits.reminder)!;
    expect((reminder.on, reminder.time), (today.plus(5), '08:00'));
  });

  testWidgets('a check is answered on the card', (tester) async {
    final book = await smallFarm(MemoryStore());
    await book.treat(animal(book, '0017').id, problem: 'Lame', checkAfter: 0);
    await openCard(tester, book, '0017');
    expect(find.text('Lame, check today'), findsOneWidget);
    await tapOn(tester, 'Check');
    expect(find.text('Lame, how is it now?'), findsOneWidget);
    await tapOn(tester, 'Worse');
    expect(isOff(tester, 'Choose when to check again'), isTrue);
    await tapOn(tester, '3 days');
    await savePicture(tester, 'animal-jobs-check');
    await tapOn(tester, 'Save, worse');
    expect(find.text('0017 is worse'), findsOneWidget);
    expect(book.farm.waiting(animal(book, '0017').id, Waits.check)!.on, today.plus(3));

    await waitForMessage(tester);
    await tapOn(tester, 'Open');
    await tapOn(tester, 'Check');
    // A day that was picked for "worse" does not stay behind.
    await tapOn(tester, 'The same');
    await tapOn(tester, '7 days');
    await tapOn(tester, 'No check needed');
    await tapOn(tester, 'Save, no check needed');
    expect(find.text('No check needed for 0017'), findsOneWidget);
    expect(book.farm.attentionOf(animal(book, '0017').id), isEmpty);
  });

  testWidgets('what waits stands on the card and in the herd list, and fits on a small phone', (
    tester,
  ) async {
    final book = await smallFarm(MemoryStore()), cow = animal(book, '0017').id;
    await book.treat(cow, problem: 'Lame', medicine: 'New LA', given: 5000, noSlaughter: 14, checkAfter: 0);
    await book.remind(cow, 'Call the vet about her udder', on: today, time: '14:30');
    await openCard(tester, book, '0017');
    await savePicture(tester, 'animal-jobs-waits');
    for (final job in ['Remind me', 'Missing', 'Check']) {
      await openCard(tester, book, '0017', width: 320, height: 560, text: 1.3);
      await tapOn(tester, job);
      await savePicture(tester, 'animal-jobs-small-${job.split(' ').first.toLowerCase()}');
    }
    await openCard(tester, book, '0017', width: 320, height: 560, text: 1.3);
    await tapOn(tester, find.text('Update'));
    await savePicture(tester, 'animal-jobs-small-update');
    expect(find.text('Or remind me again in'), findsOneWidget);
  });
}
