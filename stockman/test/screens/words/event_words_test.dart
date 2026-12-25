import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/attention.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/farm/news.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/treatment.dart';
import 'package:stockman/farm/undo.dart';
import 'package:stockman/farm/whole_group.dart';
import 'package:stockman/screens/herd/animal_history.dart';
import 'package:stockman/screens/words/event_words.dart';
import 'package:stockman/screens/words/news_words.dart';

import '../../stand_ins.dart';

/// What the history of an animal, the Work page and the news say of the jobs outside a session.
void main() {
  late FarmBook book;
  late String cow, one;

  setUp(() async {
    book = await smallFarm(MemoryStore());
    cow = book.farm.cattle.singleWhere((animal) => animal.tag == '0017').id;
    one = book.farm.groups.first.id;
  });

  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;

  /// The last thing in the history of an animal, and in the news of the farm.
  String inHistory([String? animal]) {
    final event = historyOf(book.farm, animal ?? cow, book.today).last;
    // The last line says who wrote it down and when.
    return [event.title, ...event.lines.where((line) => !line.startsWith('Anna, '))].join(' | ');
  }

  String inNews() {
    final (title, line) = doneWords(book.farm, Done(book.farm.records.last), today: book.today);
    return line.isEmpty ? title : '$title | $line';
  }

  test('a treatment and its check', () async {
    await book.treat(
      cow,
      problem: 'Lame',
      medicine: 'Sample LA',
      given: 6500,
      noSlaughter: 14,
      checkAfter: 1,
    );
    expect(
      inHistory(),
      'Treated, lame | 6.5 ml Sample LA | No slaughter up to and including 18 Jan | Check again tomorrow',
    );
    expect(
      inNews(),
      '0017 treated, lame | 6.5 ml Sample LA. No slaughter up to and including 18 Jan. Check again tomorrow',
    );
    await book.answerCheck(cow, now: 'better');
    expect((inHistory(), inNews()), ('Lame, better', '0017 lame, better'));
  });

  test('missing, found and a reminder', () async {
    await book.markMissing([cow], caseNumber: '12/1/2027');
    expect((inHistory(), inNews()), ('Missing | Case 12/1/2027', '0017 missing | Case 12/1/2027'));
    await book.markFound(cow);
    expect((inHistory(), inNews()), ('Found', '0017 found'));
    await book.remind(cow, 'Phone the vet', on: book.today, time: '14:30');
    expect(inHistory(), 'Reminder set | Phone the vet, today at 14:30');
    await book.attentionDone(cow, Waits.reminder);
    expect(inHistory(), 'Reminder done | Phone the vet');
  });

  test('a birth is told of the mother and of the calf', () async {
    await book.recordBirth(cow, const [
      NewCalf(sex: NewCalf.female, tag: 'C-1', grams: 34000),
      NewCalf(sex: NewCalf.male, bornDead: true),
    ]);
    expect(inHistory(), 'Gave birth | Heifer calf, C-1, 34 kg | Bull calf, born dead');
    expect(inHistory(idOf('C-1')), 'Born | Mother 0017 | 34 kg');
    expect(inNews(), '2 calves of 0017 born | Heifer calf, C-1, 34 kg. Bull calf, born dead');
  });

  test('cattle that come and go', () async {
    await book.buyCattle(
      const [
        NewAnimal(tag: '901', colour: 'blue', kind: 'cow'),
        NewAnimal(tag: '902', colour: 'blue', kind: 'cow'),
      ],
      from: 'A neighbour',
      cents: 2500050,
    );
    expect(inHistory(idOf('901')), 'Bought | From A neighbour, R 25 000.50 for 2 cattle');
    expect(inNews(), '2 cattle bought | From A neighbour, R 25 000.50');

    await book.treat(cow, problem: 'Eye', medicine: 'Sample Eye', given: 5000, noSlaughter: 3);
    await book.sellCattle([cow, idOf('901')], to: 'auction', buyer: 'An auction');
    expect(inHistory(), 'Sold | To An auction | Before the slaughter date');
    expect(inNews(), '2 cattle sold | To An auction. Before the slaughter date of 1 animal');
    await book.returnToHerd(cow);
    expect((inHistory(), inNews()), ('Put back in the herd', '0017 put back in the herd'));
    await book.recordDeath(cow, cause: 'illness', note: 'In the river camp');
    expect(inHistory(), 'Died | Illness, In the river camp');
  });

  test('whole groups', () async {
    await book.dip([one], medicine: 'Sample Dip', noSlaughter: 7, notDipped: [idOf('18')]);
    expect(inHistory(), 'Dipped | Sample Dip | No slaughter up to and including 11 Jan');
    expect(
      inNews(),
      'Group 1 dipped | 2 cattle, Sample Dip. No slaughter up to and including 11 Jan. 1 animal not dipped',
    );
    expect(inHistory(idOf('18')), 'Joined the herd', reason: 'it was not dipped');
    for (final (counted, said) in const [
      (3, 'All 3 are there'),
      (2, '2 counted, 1 short'),
      (5, '5 counted, 2 too many'),
    ]) {
      await book.countGroup(one, counted);
      expect(inNews(), 'Group 1 counted | $said');
    }
  });

  test('what was undone says so in both places', () async {
    await book.undo(await book.treat(cow, problem: 'Lame'));
    expect(inHistory(), 'Treated, lame | No medicine');
    expect(inNews(), '0017 treated, lame, undone');
    await book.undo(await book.changeTag(cow, tag: '99', colour: 'blue'));
    expect(inNews(), '0017 is now 99, undone');
  });

  test('what waits says since when or for when', () {
    String said(Attention one) => attentionWords(one, today: const Day('2027-01-04'));
    expect(
      [
        const Attention(Waits.check, 'x', words: 'Lame', on: Day('2027-01-04')),
        const Attention(Waits.check, 'x', words: 'Lame', on: Day('2027-01-07')),
        const Attention(Waits.missing, 'x', on: Day('2026-12-14')),
        const Attention(Waits.reminder, 'x', words: 'Phone the vet', on: Day('2027-01-04')),
        const Attention(Waits.reminder, 'x', words: 'Phone the vet', on: Day('2027-01-04'), time: '14:30'),
        const Attention(Waits.noTag, 'x'),
      ].map(said),
      [
        'Lame, check today',
        'Lame, check 7 Jan',
        'Missing since 14 Dec',
        'Phone the vet',
        'Phone the vet, today at 14:30',
        'No tag yet',
      ],
    );
  });

  test('money has a space for the thousands', () {
    expect([1450000, 50, 100000000, 99900].map(priceWords), ['R 14 500', 'R 0.50', 'R 1 000 000', 'R 999']);
  });
}
