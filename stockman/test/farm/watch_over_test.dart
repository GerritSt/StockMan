import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/attention.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/farm/jobs/inspect.dart';
import 'package:stockman/farm/news.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/farm/treatment.dart';
import 'package:stockman/farm/undo.dart';
import 'package:stockman/screens/words/news_words.dart';

import '../stand_ins.dart';

/// What the app keeps an eye on by itself: a check that an inspection asked for, a heifer that calved, and
/// an animal that was sold before anyone knew of its last dose.
void main() {
  late FarmBook book;
  late DateTime now;

  setUp(() async {
    now = DateTime(2027, 1, 4, 8);
    final store = MemoryStore();
    book = await FarmBook.open(
      store,
      me: const Me(farm: 'farm', person: 'anna', device: 'phone-a'),
      clock: () => now,
      newId: easyIds(),
    );
    await book.startFarm(name: 'Sample farm', personName: 'Anna');
    final one = await book.addGroup('1');
    await book.addCattle([
      NewAnimal(tag: '0017', colour: 'blue', kind: 'cow', group: one),
      NewAnimal(tag: '17', colour: 'yellow', kind: 'heifer', group: one),
    ]);
  });

  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
  List<String> waits() => [
    for (final one in book.farm.attention(book.today)) '${book.farm.animal(one.of)!.tag} ${one.words}',
  ];

  group('an inspection', () {
    const inspect = Inspect();
    Data again(String part, [String? note]) => {
      Inspect.state: Inspect.checkAgain,
      Inspect.part: part,
      Inspect.note: ?note,
    };
    Future<String> session() => book.startSession(groups: [book.farm.groups.single.id], jobs: [inspect]);

    test('that says check again asks for it the next day, until it is corrected to OK', () async {
      final id = await session();
      await book.record(id, idOf('0017'), inspect, again('hoof'));
      expect(waits(), isEmpty);
      now = DateTime(2027, 1, 5, 8);
      expect(waits(), ['0017 Hoof']);
      await book.correct(id, idOf('0017'), inspect, {Inspect.state: Inspect.ok}, reason: 'Wrong animal');
      expect(waits(), isEmpty);
    });

    test('of something else asks with the words of the farmer', () async {
      final id = await session();
      await book.record(id, idOf('0017'), inspect, again('other', 'Thin'));
      await book.record(id, idOf('17'), inspect, again('other'));
      now = DateTime(2027, 1, 5, 8);
      expect(waits(), ['17 Inspected', '0017 Thin']);
      await book.answerCheck(idOf('0017'), now: 'better');
      expect(waits(), ['17 Inspected']);
    });

    test('that says OK leaves the check of a treatment alone', () async {
      await book.treat(idOf('0017'), problem: 'Lame', checkAfter: 1);
      final id = await session();
      await book.record(id, idOf('0017'), inspect, {Inspect.state: Inspect.ok});
      now = DateTime(2027, 1, 5, 8);
      expect(waits(), ['0017 Lame']);
    });

    test('asks nothing when its session was a mistake', () async {
      await book.treat(idOf('0017'), problem: 'Lame', checkAfter: 1);
      final id = await session();
      await book.record(id, idOf('0017'), inspect, again('eye'));
      await book.record(id, idOf('17'), inspect, again('eye'));
      await book.discardSession(id, reason: 'Wrong group');
      now = DateTime(2027, 1, 5, 8);
      expect(waits(), ['0017 Lame']);
    });
  });

  test(
    'a heifer becomes a cow with her first calf, also when it was born dead, and undo turns it back',
    () async {
      final heifer = idOf('17');
      final birth = await book.recordBirth(heifer, const [NewCalf(sex: NewCalf.female, bornDead: true)]);
      expect(book.farm.animal(heifer)!.kind, 'cow');
      await book.undo(birth);
      expect(book.farm.animal(heifer)!.kind, 'heifer');

      await book.recordBirth(idOf('0017'), const [NewCalf(sex: NewCalf.male)]);
      expect(book.farm.changes(idOf('0017'), What.kind), hasLength(1), reason: 'she was a cow already');
    },
  );

  group('sold before its slaughter date', () {
    late List<Received> service;
    late FarmBook ben;

    Future<void> connect(FarmBook phone) async {
      for (final record in phone.unsent) {
        service.add(Received(service.length + 1, record));
      }
      await phone.receive([...service]);
    }

    setUp(() async {
      service = [];
      await connect(book);
      ben = await openBook(MemoryStore(), device: 'phone-b', person: 'ben');
      await connect(ben);
      await ben.joinFarm(personName: 'Ben', profile: Profile.foreman);
      await connect(ben);
      await connect(book);
      await book.noticeSeen(book.farm.newsFor('anna').notices.single);
    });

    List<String> told(FarmBook phone) => [
      for (final notice in phone.farm.newsFor(phone.me.person).notices)
        noticeWords(phone.farm, notice, me: phone.me.person, today: const Day('2027-01-04')),
    ];
    const warning =
        '0017 was sold to Karoo Auctions, but may not be slaughtered up to and including 18 Jan. '
        'That was not known at the sale.';

    for (final sellerFirst in [true, false]) {
      test(
        'is told on both phones when ${sellerFirst ? 'the seller' : 'the other'} connects first',
        () async {
          final animal = idOf('0017');
          await ben.treat(
            animal,
            problem: 'Lame',
            medicine: 'New LA',
            given: 6000,
            noSlaughter: 14,
            on: book.today,
          );
          await book.sellCattle([animal], to: 'auction', buyer: 'Karoo Auctions');
          for (final phone in sellerFirst ? [book, ben, book] : [ben, book, ben]) {
            await connect(phone);
          }
          expect(told(book), [warning]);
          expect(told(ben), [warning]);

          await book.noticeSeen(book.farm.newsFor('anna').notices.single);
          expect(told(book), isEmpty);
          expect(told(ben), [warning], reason: 'he has to tap OK himself');
        },
      );
    }

    test('is not told when the seller knew it, or when the date had passed', () async {
      final animal = idOf('0017');
      await book.treat(animal, problem: 'Lame', medicine: 'New LA', given: 6000, noSlaughter: 14);
      await ben.treat(
        idOf('17'),
        problem: 'Eye',
        medicine: 'Other',
        given: 6000,
        noSlaughter: 3,
        on: book.today,
      );
      await book.sellCattle([animal], to: 'auction', buyer: 'Karoo Auctions');
      await book.sellCattle([idOf('17')], to: 'farmer', buyer: 'A neighbour', on: const Day('2027-01-12'));
      for (final phone in [book, ben, book]) {
        await connect(phone);
      }
      expect(told(book), isEmpty);
      expect(told(ben), isEmpty);
    });

    test('goes again when the sale is undone', () async {
      final animal = idOf('0017');
      await ben.treat(
        animal,
        problem: 'Lame',
        medicine: 'New LA',
        given: 6000,
        noSlaughter: 14,
        on: book.today,
      );
      final sale = await book.sellCattle([animal], to: 'auction', buyer: 'Karoo Auctions');
      for (final phone in [book, ben, book]) {
        await connect(phone);
      }
      await book.undo(sale);
      expect(told(book), isEmpty);
    });
  });
}
