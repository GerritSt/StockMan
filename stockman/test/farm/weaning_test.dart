import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/checks.dart';
import 'package:stockman/farm/details.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/farm/undo.dart';
import 'package:stockman/farm/weaning.dart';
import 'package:stockman/farm/work_done.dart';
import 'package:stockman/screens/herd/animal_history.dart';
import 'package:stockman/screens/words/event_words.dart';

import '../screens/herd/on_farm.dart' show becomeWorker;
import '../stand_ins.dart';

void main() {
  late MemoryStore store;
  late FarmBook book;
  late String cows, weaners;

  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
  Animal animal(String tag) => book.farm.animal(idOf(tag))!;
  int? grams(String tag) => book.farm.lastWeight(idOf(tag))?.data[Weigh.grams] as int?;
  Future<Record> wean(
    Map<String, int?> calves, {
    String? to,
    Map<String, String> sexes = const {},
    Day? on,
  }) => book.wean(
    [
      for (final MapEntry(key: tag, value: kg) in calves.entries)
        WeanedCalf(idOf(tag), sex: sexes[tag], grams: kg == null ? null : kg * 1000),
    ],
    from: cows,
    to: to ?? weaners,
    on: on,
  );

  /// 0014 has 031, a heifer calf, and 0021 has 032, a bull calf. Of 033 nobody knows it, and 034 was castrated.
  setUp(() async {
    book = await openBook(store = MemoryStore());
    await book.startFarm(name: 'Sample farm', personName: 'Anna', sample: true);
    cows = await book.addGroup('1', camp: await book.addCamp('Ridge'));
    weaners = await book.addGroup('4', camp: await book.addCamp('River'));
    await book.addCattle([
      for (final tag in ['0014', '0021']) NewAnimal(tag: tag, colour: 'yellow', kind: 'cow', group: cows),
      for (final tag in ['033', '034']) NewAnimal(tag: tag, colour: 'yellow', kind: 'calf', group: cows),
    ]);
    final born = book.today.plus(-220);
    await book.recordBirth(idOf('0014'), const [NewCalf(sex: NewCalf.female, tag: '031')], on: born);
    await book.recordBirth(idOf('0021'), const [NewCalf(sex: NewCalf.male, tag: '032')], on: born);
    await book.fixDetail(idOf('034'), Detail.kind, steerCalf);
  });

  test(
    'calves become heifers, bulls and steers in one record, and the one that stays keeps all it had',
    () async {
      final before = store.own.length;
      await wean({'031': 214, '032': null, '034': null});
      expect(store.own, hasLength(before + 1));
      for (final book in [book, await openBook(store)]) {
        String kind(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).kind;
        expect(
          [
            for (final tag in ['031', '032', '034', '033', '0014']) kind(tag),
          ],
          [
            'heifer', 'bull', 'steer', 'calf', 'cow', //
          ],
        );
        expect([for (final one in book.farm.group(weaners)!.cattle) one.tag], ['031', '032', '034']);
        expect([for (final one in book.farm.calvesIn(cows)) one.tag], ['033']);
      }
    },
  );

  test('a calf that is neither yet has to be a heifer or a bull first', () async {
    await expectLater(wean({'033': null}), throwsA(FarmProblem.empty));
    await wean({'033': null}, sexes: {'033': NewCalf.female});
    expect((animal('033').kind, animal('033').sex), ('heifer', NewCalf.female));
  });

  test('its weight counts as any other weight, on the day it was weaned', () async {
    final day = book.today.plus(-2);
    await wean({'031': 214, '032': null}, on: day);
    expect((grams('031'), grams('032')), (214000, null));
    expect(book.farm.lastWeight(idOf('031'))!.latest.on, day);
    Check? check(int kg) =>
        checkWeight(book.farm, animal: idOf('031'), grams: kg * 1000, others: const {}, day: book.today);
    expect(check(220), isNull);
    expect(check(21)!.typeAgain, isTrue, reason: 'far from 214 kg');
    // And in a session that comes later.
    final session = await book.startSession(groups: [weaners], jobs: const [Weigh()]);
    final odd = checkResult(
      book.farm,
      session: session,
      animal: idOf('031'),
      job: const Weigh(),
      data: const {Weigh.grams: 21000},
    );
    expect(odd.single.facts['last'], 214000);
  });

  test('it can be undone, taken back with a reason, and done again', () async {
    final record = await wean({'031': 214, '033': null}, sexes: {'033': NewCalf.male});
    await book.undo(record);
    expect((animal('031').kind, animal('031').group, grams('031')), ('calf', cows, null));
    expect(animal('033').sex, isNull);

    final again = await wean({'031': 210});
    await book.takeBackLater(again, reason: 'Did not happen');
    expect((grams('031'), book.farm.workDone.any((one) => one.record.kind == 'weaned')), (null, false));
    await book.putBack(again);
    expect((animal('031').kind, grams('031')), ('heifer', 210000));
  });

  test('it is not taken back when a calf moved on since', () async {
    final record = await wean({'031': 214, '032': null});
    await book.sellCattle([idOf('032')], to: 'farmer', buyer: 'Sample Buyer');
    expect(book.whyNotTakeBack(record), isNull, reason: 'the sale changed nothing that weaning changed');
    await book.fixDetail(idOf('031'), Detail.kind, 'cow');
    expect(book.whyNotTakeBack(record), FarmProblem.inUse);
  });

  test('a calf whose mother was sold is weaned like the others', () async {
    await book.sellCattle([idOf('0014')], to: 'farmer', buyer: 'Sample Buyer');
    await wean({'031': 214});
    expect((animal('031').kind, grams('031')), ('heifer', 214000));
  });

  test('they can stay in their group', () async {
    final record = await wean({'031': null}, to: cows);
    expect((animal('031').kind, animal('031').group), ('heifer', cows));
    expect(record.changes.where((change) => change.what == What.group), isEmpty);
  });

  test('a calf that another phone weaned meanwhile stops all of it', () async {
    await wean({'031': null});
    final before = store.own.length;
    await expectLater(wean({'031': null, '032': null}), throwsA(FarmProblem.gone));
    await expectLater(wean({}), throwsA(FarmProblem.empty));
    expect(store.own, hasLength(before));
  });

  test('a worker does not wean', () async {
    await becomeWorker(book);
    await expectLater(wean({'031': null}), throwsA(FarmProblem.notAllowed));
  });

  test('the calf, its mother and the farm each say it in their own words', () async {
    final record = await wean({'031': 214, '032': null});
    String last(String tag) {
      final event = historyOf(book.farm, idOf(tag), book.today).last;
      // The last line says who and when.
      return [event.title, ...event.lines.sublist(0, event.lines.length - 1)].join(', ');
    }

    expect(last('031'), 'Weaned, 214 kg, Now a heifer, Group 1 to Group 4');
    expect(last('032'), 'Weaned, Now a bull, Group 1 to Group 4');
    expect(last('0014'), 'Calf 031 weaned, 214 kg');
    final (title, lines) = eventWords(book.farm, record, today: book.today)!;
    expect('$title, ${lines.single}', '2 calves weaned, Group 1 to Group 4');
  });
}
