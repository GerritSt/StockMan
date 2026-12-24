import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/vaccinate.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/farm/take_over.dart';
import 'package:stockman/sharing/farm_service.dart';
import 'package:stockman/sharing/farm_sharing.dart';

import '../sharing/stand_in_service.dart';
import '../stand_ins.dart';

const _weigh = Weigh();

/// Someone with a phone on the farm. It sends and fetches only when the test says so.
class _Person {
  _Person(this.name, Online online) : service = online.as(name);

  final String name;
  final StandInService service;
  late FarmBook book;

  Future<void> open(MemoryStore store) async =>
      book = await openBook(store, device: 'phone-$name', person: name);

  Future<void> contact() => FarmSharing(book, service).contact();
  bool mayRecord(String session) => book.mayRecordIn(session);
}

void main() {
  late Online online;
  late _Person anna, ben, cleo;
  late String session;

  /// Anna weighs Group 1. Ben and Cleo have the whole farm on their phones.
  Future<void> begin() async {
    online = Online();
    [anna, ben, cleo] = [
      for (final name in ['anna', 'ben', 'cleo']) _Person(name, online),
    ];
    final store = MemoryStore();
    (await smallFarm(store)).close();
    await anna.open(store);
    session = await anna.book.startSession(groups: [anna.book.farm.groups.first.id], jobs: const [_weigh]);
    for (final person in [ben, cleo]) {
      final code = await FarmSharing(anna.book, anna.service).invite(Profile.farmer);
      await person.service.joinFarm(code, person: person.name);
      await person.open(MemoryStore());
      await FarmSharing(person.book, person.service).fetchFarm();
      await person.book.joinFarm(personName: person.name, profile: Profile.farmer);
      await person.contact();
    }
    await anna.contact();
    await ben.contact();
    // From here on nothing goes by itself.
    for (final person in [anna, ben, cleo]) {
      FarmSharing(person.book, person.service).pause();
      person.service.noSignal = true;
    }
  }

  Future<void> contact(_Person person) async {
    person.service.noSignal = false;
    try {
      await person.contact();
    } on ServiceProblem {
      // Someone who was taken off the farm.
    }
    person.service.noSignal = true;
  }

  Future<void> remove(_Person who, {required _Person by}) async {
    by.service.noSignal = false;
    await by.service.changePerson('farm', who.name, null);
    await by.book.removePerson(who.name);
    by.service.noSignal = true;
  }

  List<String> recorders() => [
    for (final person in [anna, ben, cleo])
      if (person.mayRecord(session)) person.name,
  ];

  String firstAnimal(FarmBook book) => book.farm.session(session)!.animals.first;
  Future<void> weigh(_Person person, int kg) =>
      person.book.record(session, firstAnimal(person.book), _weigh, {Weigh.grams: kg * 1000});

  setUp(begin);
  tearDown(() {
    for (final person in [anna, ben, cleo]) {
      person.book.close();
    }
  });

  test('Ben asks, Anna gives it up, and Ben goes on with all that was saved', () async {
    await weigh(anna, 448);
    expect(recorders(), ['anna']);
    await expectLater(weigh(ben, 450), throwsA(FarmProblem.notYours));

    await ben.book.takeOver(session);
    expect(ben.book.farm.waitingFor(session), ['ben']);
    await expectLater(ben.book.takeOver(session), throwsA(FarmProblem.alreadyDone));
    await contact(ben);
    expect(recorders(), ['anna'], reason: 'Anna has not answered');
    await contact(anna);
    await anna.book.giveUp(session);
    expect(recorders(), isEmpty, reason: 'it is on its way');
    await expectLater(weigh(anna, 449), throwsA(FarmProblem.notYours));
    await contact(anna);
    await contact(ben);
    expect(recorders(), ['ben']);
    expect(ben.book.farm.waitingFor(session), isEmpty);
    expect(ben.book.farm.session(session)!.result(firstAnimal(ben.book), _weigh)!.data, {
      Weigh.grams: 448000,
    });
    await ben.book.finishSession(session, reason: 'Rain');
  });

  test('Ben stops waiting and Anna keeps it', () async {
    await ben.book.takeOver(session);
    await contact(ben);
    await contact(anna);
    await ben.book.stopWaiting(session);
    await contact(ben);
    await contact(anna);
    await expectLater(anna.book.giveUp(session), throwsA(FarmProblem.gone));
    expect(recorders(), ['anna']);
    await expectLater(ben.book.stopWaiting(session), throwsA(FarmProblem.gone));
  });

  test('Ben stops waiting while Anna gives it up: then it is Ben\'s', () async {
    await ben.book.takeOver(session);
    await contact(ben);
    await contact(anna);
    await ben.book.stopWaiting(session);
    await anna.book.giveUp(session);
    await contact(ben);
    await contact(anna);
    await contact(ben);
    expect(recorders(), ['ben']);
  });

  test('the first one who asked gets it, and the other can ask again', () async {
    await ben.book.takeOver(session);
    await cleo.book.takeOver(session);
    await contact(cleo);
    await contact(ben);
    await contact(anna);
    expect(anna.book.farm.waitingFor(session), ['cleo', 'ben']);
    await anna.book.giveUp(session);
    await contact(anna);
    await contact(ben);
    await contact(cleo);
    expect(recorders(), ['cleo']);
    expect(ben.book.farm.waitingFor(session), isEmpty);
    await ben.book.takeOver(session);
    expect(ben.book.farm.waitingFor(session), ['ben']);
  });

  test('a question to Anna that comes after she gave it up does not take it from Cleo', () async {
    await cleo.book.takeOver(session);
    await ben.book.takeOver(session);
    await contact(cleo);
    await contact(anna);
    await anna.book.giveUp(session);
    await contact(anna);
    await contact(ben);
    await contact(cleo);
    expect(recorders(), ['cleo']);
    expect(cleo.book.farm.waitingFor(session), isEmpty);
  });

  test('a finished session is not taken over, also when the question was on its way', () async {
    await ben.book.takeOver(session);
    await anna.book.finishSession(session, reason: 'Rain');
    await contact(ben);
    await contact(anna);
    await contact(ben);
    expect(recorders(), isEmpty);
    expect(ben.book.farm.session(session)!.open, isFalse);
    await expectLater(cleo.book.takeOver(session).then((_) => contact(cleo)), completes);
    await expectLater(ben.book.takeOver(session), throwsA(FarmProblem.gone));
  });

  test('when Anna is off the farm, the first one the service hears from has it', () async {
    await remove(anna, by: ben);
    await contact(ben);
    await contact(cleo);
    await ben.book.takeOver(session);
    await cleo.book.takeOver(session);
    expect(recorders(), ['anna'], reason: 'her phone does not know it yet, and can send nothing more');
    await expectLater(weigh(ben, 448), throwsA(FarmProblem.notYours));
    await contact(cleo);
    expect(cleo.mayRecord(session), isTrue);
    await contact(ben);
    expect((ben.mayRecord(session), cleo.mayRecord(session)), (false, true));
    expect(ben.book.farm.session(session)!.recorder, 'cleo');
  });

  test('what Anna gives up after she was taken off the farm does not count', () async {
    await cleo.book.takeOver(session);
    await contact(cleo);
    await contact(anna);
    await contact(ben);
    // The record comes first here, so the service still accepts what Anna sends.
    await ben.book.removePerson('anna');
    await contact(ben);
    await anna.book.giveUp(session);
    await contact(anna);
    await contact(ben);
    await contact(cleo);
    expect(recorders(), isEmpty);
    expect(cleo.book.farm.session(session)!.recorder, 'anna');
  });

  test('a session that was taken without signal stays Anna\'s when she is back on the farm first', () async {
    await remove(anna, by: ben);
    await contact(ben);
    await contact(cleo);
    await cleo.book.takeOver(session);
    ben.service.noSignal = anna.service.noSignal = false;
    await anna.service.joinFarm(await ben.service.invite('farm', Profile.worker), person: 'anna');
    await contact(anna);
    await anna.book.joinFarm(personName: 'Anna', profile: Profile.worker);
    await contact(anna);
    await contact(cleo);
    expect(recorders(), ['anna']);
  });

  test('a worker takes over too', () async {
    await anna.book.changeProfile('ben', Profile.worker);
    await contact(anna);
    await contact(ben);
    await ben.book.takeOver(session);
    await contact(ben);
    await contact(anna);
    await anna.book.giveUp(session);
    await contact(anna);
    await contact(ben);
    expect(recorders(), ['ben']);
  });

  test('never two at once, in 300 mornings where everyone does something at any moment', () async {
    final changed = <String>{};
    for (var morning = 0; morning < 300; morning++) {
      if (morning > 0) await begin();
      final chance = Random(morning), all = [anna, ben, cleo], done = <String>[];
      final gone = <_Person>{};
      for (var step = 0; step < 40; step++) {
        final person = all[chance.nextInt(3)];
        final (what, action) = switch (chance.nextInt(12)) {
          < 5 => ('contact', () => contact(person)),
          < 7 => ('takes over', () => person.book.takeOver(session)),
          7 => ('stops waiting', () => person.book.stopWaiting(session)),
          < 11 => ('gives up', () => person.book.giveUp(session)),
          _ => (
            'removes someone',
            () async {
              final other = all[chance.nextInt(3)];
              if (gone.isNotEmpty || other == person || chance.nextInt(4) > 0) return;
              await remove(other, by: person);
              gone.add(other);
            },
          ),
        };
        try {
          await action();
          done.add('${person.name} $what');
        } on FarmProblem {
          // It can't be done now.
        }
        // The phone of someone who was taken off the farm may not know it yet, but sends nothing more.
        final may = [
          for (final person in all)
            if (!gone.contains(person) && person.mayRecord(session)) person.name,
        ];
        expect(may.length, lessThan(2), reason: 'morning $morning: $may may record after $done');
        changed.addAll(may);
      }
      for (var round = 0; round < 2; round++) {
        for (final person in all) {
          await contact(person);
        }
      }
      final left = all.where((person) => !gone.contains(person));
      expect({for (final person in left) person.book.farm.session(session)!.recorder}, hasLength(1));
      if (morning < 299) {
        for (final person in all) {
          person.book.close();
        }
      }
    }
    expect(changed, {'anna', 'ben', 'cleo'}, reason: 'the session really went around');
  });

  group('Anna\'s phone', () {
    late GivesUp phone;
    setUp(() => phone = GivesUp(anna.book));

    Future<void> benAsks() async {
      await ben.book.takeOver(session);
      await contact(ben);
      await contact(anna);
    }

    test('gives it up by itself', () async {
      await benAsks();
      await pumpEventQueue();
      expect(anna.mayRecord(session), isFalse);
      expect(phone, same(GivesUp(anna.book)));
    });

    test('waits while something is half typed', () async {
      phone.busy('popup', typing: true);
      await benAsks();
      await pumpEventQueue();
      expect(anna.mayRecord(session), isTrue);
      await weigh(anna, 448);
      await pumpEventQueue();
      expect(anna.mayRecord(session), isTrue);
      phone.done('popup');
      await pumpEventQueue();
      expect(anna.mayRecord(session), isFalse);
    });

    testWidgets('waits two minutes for an animal that is only open', (tester) async {
      await begin();
      final phone = GivesUp(anna.book);
      phone.busy('popup', typing: false);
      await benAsks();
      await tester.pump();
      expect(anna.mayRecord(session), isTrue);
      await tester.pump(GivesUp.patience - const Duration(seconds: 1));
      expect(anna.mayRecord(session), isTrue);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(anna.mayRecord(session), isFalse);
    });
  });

  test('it warns about the same cattle for the same job, not about another job', () {
    final farm = ben.book.farm, animals = farm.session(session)!.animals;
    final [(found, both)] = farm.alsoBusyWith(animals.take(2), const [_weigh, Vaccinate()], me: 'ben');
    expect((found.id, both), (session, 2));
    expect(farm.alsoBusyWith(animals, const [Vaccinate()], me: 'ben'), isEmpty);
    expect(farm.alsoBusyWith(const [], const [_weigh], me: 'ben'), isEmpty);
    expect(farm.alsoBusyWith(animals, const [_weigh], me: 'anna'), isEmpty);
  });
}
