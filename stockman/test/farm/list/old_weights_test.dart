import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/list/farmer_words.dart';
import 'package:stockman/farm/list/list_animal.dart';
import 'package:stockman/farm/list/list_check.dart';
import 'package:stockman/farm/list/list_table.dart';
import 'package:stockman/farm/list/load_list.dart';
import 'package:stockman/farm/list/loads.dart';
import 'package:stockman/farm/list/old_weights.dart';
import 'package:stockman/farm/list/reading_plan.dart';
import 'package:stockman/farm/list/suggest_columns.dart';
import 'package:stockman/farm/news.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/farm/records_out.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/farm/undo.dart';
import 'package:stockman/farm/work_done.dart';

import '../../stand_ins.dart';
import 'lists.dart';

/// Three cows with everything that a list can have: two days, a month, a word, an odd weight and a comma.
const _list = '''
  Oormerk nr | Geslag | Gebore | Gewig 12/11/2025 | Gewig Mrt 2026 | Gewig 2026-06-20
  50 | Koei | 5/3/2020 | 412 | 431,5 | 448 kg
  51 | Koei | 5/3/2020 | 380 | siek | 3900
  52 | Koei | 1/1/2026 | 300 | 330 | 120''';

void main() {
  late MemoryStore store;
  late FarmBook book;
  setUp(() async => book = await smallFarm(store = MemoryStore()));

  Animal animal(FarmBook book, String tag) => book.farm.cattle.singleWhere((one) => one.tag == tag);

  /// The weights of an animal, the last day first.
  List<String> weights(String tag, [FarmBook? on]) => [
    for (final one in (on ?? book).farm.weightsOut(animal(on ?? book, tag).id))
      '${one.record.on.text} ${one.grams / 1000}',
  ];

  ListCheck check(String list, {Map<String, String> answers = const {}}) =>
      ListCheck(book.farm, rowsOf(list), answers: answers);

  Future<String> load(String list, {Map<String, String> answers = const {}, FarmBook? on}) =>
      (on ?? book).loadList(rowsOf(list), file: 'beeste.xlsx', plan: planOf(tableOf(list)), answers: answers);

  List<String> asked(ListCheck check) => [for (final one in check.unanswered) one.key];
  Map<String, int> out(ListCheck check) => {
    for (final MapEntry(key: why, value: weights) in check.weights.out.entries) why.name: weights.length,
  };

  group('the day in a heading', () {
    ({String? day, String? near, DayMisses? misses}) read(String heading, {bool monthFirst = false}) {
      final said = dayInHeading(heading, today: listDay, monthFirst: monthFirst);
      return (day: said.day?.text, near: said.near?.text, misses: said.misses);
    }

    for (final heading in [
      'Gewig 12/11/2025', 'Weight 2025-11-12', 'Gewig (12.11.25)', 'kg 12 Nov 2025', '12-11-2025', //
      'Gewig 12 November 25', 'Weight 12Nov 2025', 'Geweeg op 12 11 2025',
    ]) {
      test('$heading is a whole day', () => expect(read(heading).day, '2025-11-12'));
    }

    test('with the month first it is another day', () {
      expect(read('Weight 11/12/2025', monthFirst: true).day, '2025-11-12');
    });

    test('without a year the farmer starts at the last such day', () {
      expect(read('Gewig 12/11'), (day: null, near: '2026-11-12', misses: DayMisses.year));
      expect(read('Gewig 3/1'), (day: null, near: '2027-01-03', misses: DayMisses.year));
      expect(read('Weight 5 Jan'), (day: null, near: '2026-01-05', misses: DayMisses.year));
      expect(read('Weight 29/2'), (day: null, near: '2024-02-29', misses: DayMisses.year));
    });

    test('a month or a year is never made the first of it', () {
      expect(read('Gewig Mrt 2025'), (day: null, near: '2025-03-01', misses: DayMisses.date));
      expect(read('Gewig 03/2025'), (day: null, near: '2025-03-01', misses: DayMisses.date));
      expect(read('Weight June'), (day: null, near: '2026-06-01', misses: DayMisses.date));
      expect(read('Gewig 2025'), (day: null, near: '2025-01-01', misses: DayMisses.month));
    });

    test('no day at all, and a day that is still to come', () {
      for (final heading in ['Gewig', 'Speengewig', 'Gewig 205 dae', 'Weight (kg)', 'Gewig 31/02/2025x']) {
        expect(read(heading).day, isNull, reason: heading);
      }
      expect(read('Gewig').misses, DayMisses.all);
      expect(read('Gewig 12/11/2027'), (day: null, near: '2027-01-04', misses: DayMisses.passed));
    });
  });

  test('a weight is copied to the gram, and anything else is no weight', () {
    expect(
      [
        for (final text in ['348', '348,5', '348.25 kg', '43KG', '1205', '348.5512']) gramsOf(text),
      ],
      [348000, 348500, 348250, 43000, 1205000, 348551],
    );
    for (final text in ['siek', '-', '0', '', '-12', '1.234', '348 lb', '12/11', '3 48', '98765']) {
      expect(gramsOf(text), isNull, reason: text);
    }
  });

  group('the columns', () {
    Map<String, String> read(String list) {
      final table = tableOf(list), all = suggestColumns(table);
      return {
        for (final column in table.columns)
          column.heading:
              '${all[column.key]!.use.field?.name ?? all[column.key]!.use.ownName ?? 'out'}'
              '${all[column.key]!.sure ? '' : '?'}',
      };
    }

    test('a column with days beside a weight is known, and Datum alone is that only beside a weight', () {
      expect(read('Tag | Weight | Weighed on\n1 | 300 | 2025-11-12'), {
        'Tag': 'tag',
        'Weight': 'weight',
        'Weighed on': 'weighedOn',
      });
      expect(read('Nr | Datum | Kg\n1 | 12/11/2025 | 300')['Datum'], 'weighedOn');
      expect(read('Nr | Datum | Ras\n1 | 12/11/2025 | Angus')['Datum'], 'born?');
    });

    test('a heading that is only a day, with weights below it, is asked about', () {
      expect(read('Nr | 2025-11-12 | Ras\n1 | 300 | Angus\n2 | 310 | Angus')['2025-11-12'], 'weight?');
    });

    test('a birth weight stays in the words of the farmer', () async {
      expect(read('Nr | Geboortegewig | Ras\n1 | 38 | Angus')['Geboortegewig'], 'Geboortegewig');
      await load('Nr | Geboortegewig | Ras\n90 | 38 | Angus');
      expect(book.farm.detailsOf(animal(book, '90').id), {'Geboortegewig': '38'});
      expect(weights('90'), isEmpty);
    });
  });

  test('what is clear loads, what is not waits, and nothing goes without a word', () {
    final now = check(_list);
    expect(now.ready, hasLength(3));
    expect(asked(now), ['day:gewig mrt 2026', 'odd:Koeie:3:gewig 2026 06 20']);
    // 52 was born in 2026, and 120 is less than half of nothing that counts.
    expect(now.weights.ready.map((one) => '${one.weight.tag} ${one.on.text} ${one.grams}'), [
      '50 2025-11-12 412000',
      '50 2026-06-20 448000',
      '51 2025-11-12 380000',
      '52 2026-06-20 120000',
    ]);
    expect(out(now), {'notAWeight': 1, 'beforeBirth': 1});
    expect(now.weights.waiting, hasLength(3));
  });

  test('an answer about a day can make another weight odd', () {
    final now = check(_list, answers: {'day:gewig mrt 2026': '2026-03-14'});
    // 120 after 330 is less than half.
    expect(asked(now), ['odd:Koeie:3:gewig 2026 06 20', 'odd:Koeie:4:gewig 2026 06 20']);
    final around = now.unanswered.last.around;
    expect(
      [for (final one in around) (one.on.text, one.grams, one.asked)],
      [('2026-03-14', 330000, false), ('2026-06-20', 120000, true)],
    );
  });

  test('the cattle and their weights come in together, on the day of each weighing', () async {
    final id = await load(
      _list,
      answers: {
        'day:gewig mrt 2026': '2026-03-14',
        'odd:Koeie:3:gewig 2026 06 20': Says.leaveOut,
        'odd:Koeie:4:gewig 2026 06 20': Says.load,
      },
    );
    expect(weights('50'), ['2026-06-20 448.0', '2026-03-14 431.5', '2025-11-12 412.0']);
    expect(weights('51'), ['2025-11-12 380.0']);
    expect(weights('52'), ['2026-06-20 120.0', '2026-03-14 330.0']);
    final now = book.farm.loads.single;
    expect((now.id, now.cattle.length, now.weights, now.canTakeBack), (id, 3, 6, true));
    expect(now.check.questions.where((one) => !now.answers.containsKey(one.key)), isEmpty);
    // One line of work, and one more in the news for the other phone.
    expect(book.farm.workDone.where((work) => work.load != null), hasLength(1));
    final told = book.farm.summed(book.farm.records.where((one) => loadOf(one) != null));
    expect([for (final one in told) one.record.kind], [weightsLoaded, 'cattle-added']);
    expect(book.farm.records.where((one) => one.kind == oldWeights).map((one) => one.on.text), [
      '2025-11-12',
      '2026-03-14',
      '2026-06-20',
    ]);
    book = await openBook(store);
    expect(weights('50'), hasLength(3));
  });

  test('questions about weights wait, and are answered after the app was closed', () async {
    final id = await load(_list);
    expect(book.farm.loads.single.weights, 4);
    book = await openBook(store);
    ListLoad now() => book.farm.loads.single;
    final [day, odd] = now().check.unanswered.toList();
    expect((day.about, day.weights.length), (Asks.day, 2));
    expect(await book.answerList(id, day, '2026-03-14'), (cattle: 0, weights: 2));
    expect(weights('50'), ['2026-06-20 448.0', '2026-03-14 431.5', '2025-11-12 412.0']);
    expect(await book.answerList(id, odd, Says.load), (cattle: 0, weights: 1));
    expect(weights('51').first, '2026-06-20 3900.0');
    expect(now().check.unanswered, isEmpty);
    await expectLater(book.answerList(id, odd, Says.load), throwsA(FarmProblem.alreadyDone));
    // It is still one line of work, now with all of them.
    expect(book.farm.workDone.where((work) => work.load != null), hasLength(1));
    expect(now().weights, 7);
  });

  test('weights kept as a note stand on the animal and are no weighing', () async {
    final id = await load(_list, answers: {'day:gewig mrt 2026': Says.note});
    expect(book.farm.detailsOf(animal(book, '50').id), {'Gewig Mrt 2026': '431,5'});
    expect(weights('50'), hasLength(2));
    await book.takeBackWeights(id);
    expect(book.farm.detailsOf(animal(book, '50').id), isEmpty);

    final later = await load('Nr | Ras | Speengewig\n80 | Angus | 210');
    final ask = book.farm.loads.first.check.unanswered.single;
    await book.answerList(later, ask, Says.note);
    expect(book.farm.detailsOf(animal(book, '80').id), {'Speengewig': '210'});
  });

  test('a farm whose cattle are in already gets only the weights', () async {
    await load(_list.split('\n').map((line) => line.split('|').take(3).join('|')).join('\n'));
    expect(book.farm.cattle, hasLength(4 + 3));
    final cattle = book.farm.cattle.map((one) => one.id).toSet();
    await load(_list);
    expect(book.farm.cattle.map((one) => one.id).toSet(), cattle);
    expect(weights('50'), hasLength(2));
    final now = book.farm.loads.first;
    expect((now.file, now.cattle.length, now.weights), ('beeste.xlsx', 0, 4));
    expect(book.farm.workDone.first.record.kind, weightsLoaded);
    expect(now.check.unanswered, hasLength(2));

    // The same list again has nothing new.
    final again = check(_list);
    expect((again.ready.length, again.weights.ready.length, out(again)['known']), (0, 0, 4));
    // Taking this one back leaves the cattle of the first.
    await book.takeBackLoad(now.id);
    expect((book.farm.cattle.length, weights('50').length), (4 + 3, 0));
    expect(book.farm.loads.single.canTakeBack, isTrue);
  });

  test('only the old weights go back, at any time, and then they load again', () async {
    final id = await load(_list);
    final session = await book.startSession(groups: const [], withoutGroup: true, jobs: const [Weigh()]);
    await book.record(session, animal(book, '50').id, const Weigh(), {Weigh.grams: 455000});
    expect(book.farm.loads.single.canTakeBack, isFalse);
    await book.takeBackWeights(id);
    expect(weights('50'), ['2027-01-04 455.0'], reason: 'a weight from the crush stays');
    expect((book.farm.loads.single.weights, book.farm.loads.single.check.unanswered.length), (0, 0));
    await expectLater(book.takeBackWeights(id), throwsA(FarmProblem.alreadyDone));

    await load(_list);
    expect(book.farm.cattle, hasLength(4 + 3));
    expect(weights('50'), ['2027-01-04 455.0', '2026-06-20 448.0', '2025-11-12 412.0']);
  });

  test('after only the weights went back, the cattle can still go', () async {
    final id = await load(_list);
    await book.takeBackWeights(id);
    expect(book.farm.loads.single.canTakeBack, isTrue);
    await book.takeBackLoad(id);
    expect((book.farm.cattle.length, book.farm.loads.length), (4, 0));
    await load(_list);
    expect(weights('50'), hasLength(2));
  });

  test('one wrong old weight goes, with its reason, and comes back when that was the mistake', () async {
    await load(_list);
    final cow = animal(book, '50').id;
    final wrong = book.farm.weightsOut(cow).first.record;
    final back = await book.takeBackOldWeight(wrong, cow, reason: 'Filled in wrong');
    expect(weights('50'), ['2025-11-12 412.0']);
    expect(weights('52'), hasLength(1), reason: 'the others of that day stay');
    expect(book.farm.lastWeight(cow)!.data[Weigh.grams], 412000);
    expect(book.farm.loads.single.weights, 3);
    await expectLater(
      book.takeBackOldWeight(wrong, cow, reason: 'Entered twice'),
      throwsA(FarmProblem.alreadyDone),
    );
    await book.undo(back);
    expect(weights('50'), hasLength(2));
  });

  test('a dose and the check on a weight use the newest day, not what was loaded last', () async {
    final session = await book.startSession(groups: [animal(book, '18').group!], jobs: const [Weigh()]);
    final cow = animal(book, '18').id;
    await book.record(session, cow, const Weigh(), {Weigh.grams: 500000});
    await load('Tag | Weight 12/11/2025\n18 | 300\n17 | 280');
    expect(weights('18'), ['2027-01-04 500.0', '2025-11-12 300.0']);
    expect(book.farm.lastWeight(cow)!.data[Weigh.grams], 500000);
    expect(book.farm.lastWeight(animal(book, '17').id)!.data[Weigh.grams], 280000);
  });

  test('a weight that StockMan has of that day stays, whatever the list says', () async {
    final session = await book.startSession(groups: [animal(book, '18').group!], jobs: const [Weigh()]);
    await book.record(session, animal(book, '18').id, const Weigh(), {Weigh.grams: 500000});
    final now = check('Tag | Weight 4/1/2027\n18 | 510');
    expect(now.weights.ready, isEmpty);
    expect(out(now), {'otherThatDay': 1});
  });

  test('a list with a row for each weighing', () async {
    const list = '''
      Nr | Datum | Kg
      17 | 14/08/2024 | 268
      17 | 14/08/2024 | 286
      17 | 03/12/2024 | 301
      18 | 14/08/2024 | 410
      18 | 14/08/2024 | 410
      18 | | 411
      18 | 14/08/2028 | 411
      0061 | 14/08/2024 | 352
      0061 | 03/12/2024 | 371
      ~18 | 05/05/2024 | 400
      Totaal | | 3000''';
    final now = check(list);
    expect((now.ready.length, now.noAnimal.length), (0, 1));
    expect(
      [for (final one in now.unanswered) (one.about, one.weights.length)],
      [(Asks.notInHerd, 2), (Asks.sameDay, 2)],
    );
    expect(out(now), {'sameTwice': 1, 'noDay': 1, 'toCome': 1, 'crossedOut': 1});

    final right = now.unanswered.last;
    final id = await load(list, answers: {right.key: right.weights.first.id});
    expect(weights('17'), ['2024-12-03 301.0', '2024-08-14 268.0']);
    expect(weights('18'), ['2024-08-14 410.0']);

    // The tag that was not in the herd is added later, with both its weights.
    final ask = book.farm.loads.single.check.unanswered.single;
    expect(await book.answerList(id, ask, Says.load), (cattle: 1, weights: 2));
    expect(weights('0061'), ['2024-12-03 371.0', '2024-08-14 352.0']);
    expect(book.farm.loads.single.check.unanswered, isEmpty);
  });

  test('cattle on one sheet and their weighings on another are one list', () async {
    final table = ListTable([
      sheetOf('Oormerk | Ras | Geslag\n70 | Angus | Koei\n71 | Angus | Koei', name: 'Beeste'),
      sheetOf(
        'Nr | Datum | Gewig\n70 | 1/6/2026 | 400\n71 | 1/6/2026 | 420\n70 | 1/9/2026 | 415',
        name: 'Weeg',
      ),
    ]);
    final plan = planOf(table), rows = readAnimals(table, plan, today: listDay);
    final now = ListCheck(book.farm, rows);
    expect((now.ready.length, now.weights.ready.length, now.questions.length), (2, 3, 0));
    await book.loadList(rows, file: 'beeste.xlsx', plan: plan);
    expect(weights('70'), ['2026-09-01 415.0', '2026-06-01 400.0']);
  });

  test(
    'weights of cattle that stay out stay out too, and those of a row with a question wait with it',
    () async {
      const list = '''
      Tag | Breed | Sex | Status | Weight 1/6/2026
      60 | Angus | Cow | Sold | 400
      61 | Angus | Cow | | 410
      61 | Nguni | Cow | | 420
       | Angus | Cow | | 430''';
      final now = check(list);
      expect(now.weights.ready, isEmpty);
      expect(out(now), {'cattleOut': 1});
      expect(now.weights.withTheirRow, hasLength(3));
      final id = await load(list.replaceFirst('61 |', '59 | Angus | Cow | | 390\n      61 |'));
      final [twice, noTag] = book.farm.loads.single.check.unanswered.toList();
      expect(await book.answerList(id, noTag, Says.load), (cattle: 1, weights: 1));
      expect(await book.answerList(id, twice, twice.rows.last.id), (cattle: 1, weights: 1));
      expect(weights('61'), ['2026-06-01 420.0']);

      // A calf without a tag is known again by its row, so only its weights come back.
      await book.takeBackWeights(id);
      await load(list, answers: {twice.key: twice.rows.last.id});
      final untagged = book.farm.cattle.singleWhere((one) => one.tag.isEmpty);
      expect(book.farm.weightsOut(untagged.id).single.grams, 430000);
    },
  );

  test('two phones: the same weights once, and each can find another one wrong without signal', () async {
    final service = <Received>[];
    Future<void> connect(FarmBook book) async {
      for (final record in book.unsent) {
        service.add(Received(service.length + 1, record));
      }
      await book.receive([...service]);
    }

    await load(_list);
    await connect(book);
    final other = await openBook(MemoryStore(), device: 'phone-ben', person: 'ben');
    await connect(other);
    await other.joinFarm(personName: 'Ben', profile: Profile.farmer);
    expect(weights('50', other), weights('50'));
    final day = book.farm.records.lastWhere((one) => one.kind == oldWeights);
    await book.takeBackOldWeight(day, animal(book, '50').id, reason: 'Filled in wrong');
    await other.takeBackOldWeight(day, animal(other, '52').id, reason: 'Filled in wrong');
    for (final one in [book, other, book]) {
      await connect(one);
    }
    for (final one in [book, other]) {
      expect((weights('50', one).length, weights('52', one).length), (1, 0));
    }
  });

  test('two phones that load the same weights without signal count them once', () async {
    final service = <Received>[];
    Future<void> connect(FarmBook book) async {
      for (final record in book.unsent) {
        service.add(Received(service.length + 1, record));
      }
      await book.receive([...service]);
    }

    await connect(book);
    final other = await openBook(MemoryStore(), device: 'phone-ben', person: 'ben');
    await connect(other);
    await other.joinFarm(personName: 'Ben', profile: Profile.farmer);
    await connect(other);
    await connect(book);
    const list = 'Tag | Weight 12/11/2025 | Weight 1/6/2026\n18 | 300 | 340';
    await load(list);
    await load(list, on: other);
    for (final one in [book, other, book]) {
      await connect(one);
    }
    for (final one in [book, other]) {
      expect(weights('18', one), ['2026-06-01 340.0', '2025-11-12 300.0']);
    }
    await book.takeBackWeights(book.farm.loads.first.id);
    expect(weights('18'), hasLength(2), reason: 'the other load still has them');
  });

  test('when the phone can\'t save, neither the cattle nor the weights are there', () async {
    store.fails = true;
    await expectLater(load(_list), throwsA(anything));
    expect((book.farm.cattle.length, book.farm.loads.length), (4, 0));
  });

  test('a list of 5000 cattle with eight weighings loads in parts that can be sent', () async {
    final heads = [for (var m = 1; m <= 8; m++) 'Gewig 1/$m/2026'].join(' | ');
    final rows = rowsOf(
      'Oormerk | Ras | $heads | Speengewig\n'
      '${[
        for (var i = 0; i < 5000; i++) 'K-$i | Angus | ${[for (var m = 0; m < 8; m++) 300 + i % 90 + m * 5].join(' | ')} | 210',
      ].join('\n')}',
    );
    final watch = Stopwatch()..start();
    final plan = planOf(tableOf('Oormerk | Ras\n1 | Angus'));
    final id = await book.loadList(rows, file: 'groot.xlsx', plan: plan);
    final loaded = watch.elapsed;
    expect(book.farm.loads.single.weights, 40000);
    expect(
      store.own.map((one) => '${one.toLine()}'.length).reduce((a, b) => a > b ? a : b),
      lessThan(900000),
    );
    final ask = book.farm.loads.single.check.unanswered.single;
    expect(ask.weights, hasLength(5000));
    expect(loaded, lessThan(const Duration(seconds: 15)));
    await book.takeBackWeights(id);
    expect(book.farm.cattle, hasLength(5004));
  });

  test('the plan of a list with days beside the weights is kept for the next one', () {
    final table = tableOf('Tag | Breed | Weight | Weighed on\n1 | Angus | 300 | 1/6/2026');
    final kept = ReadingPlan.fromData(planOf(table).toData());
    expect(kept.columns['weighed on']!.field, ListField.weighedOn);
    expect(isWeighingSheet(table, kept, 'Koeie'), isFalse);
  });
}
