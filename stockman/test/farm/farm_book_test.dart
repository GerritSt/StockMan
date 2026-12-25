import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/attention.dart';
import 'package:stockman/farm/breed.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/details.dart';
import 'package:stockman/farm/farm.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/farm/jobs/brand.dart';
import 'package:stockman/farm/jobs/condition.dart';
import 'package:stockman/farm/jobs/dose.dart';
import 'package:stockman/farm/jobs/vaccinate.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/photos.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/farm/treatment.dart';
import 'package:stockman/farm/undo.dart';
import 'package:stockman/farm/whole_group.dart';

import '../stand_ins.dart';

const weigh = Weigh();
const label = Label(job: 'vaccinate', dose: 2000, noSlaughter: 21);

/// A small farm where every action has something to work on.
class Prepared {
  late final String one, two, empty, river, hill, session, product, ben, unsorted, sold;
  late final Record counted, treated;
  late final Bottle bottle;

  Future<MemoryStore> make({Profile profile = Profile.farmer}) async {
    final store = MemoryStore(), book = await smallFarm(store);
    one = book.farm.groups.first.id;
    two = book.farm.groups.last.id;
    hill = book.farm.camps.first;
    river = await book.addCamp('River');
    empty = await book.addGroup('3');
    product = await book.saveProduct(name: 'Sample', label: label);
    bottle = Bottle(product: product, name: 'Sample', batch: '007', expires: '2027-06', label: label);
    unsorted = (await book.addCattle([const NewAnimal(tag: '99', colour: 'blue', kind: 'cow')])).single;
    session = await book.startSession(
      groups: [one],
      jobs: const [weigh, Vaccinate()],
      bottles: {'vaccinate': bottle},
    );
    await book.record(session, tagged(book, '18'), weigh, {Weigh.grams: 400000});
    // The bull in the other group has one of everything that waits.
    final bull = tagged(book, '204');
    treated = await book.treat(bull, problem: 'Eye', checkAfter: 1);
    await book.markMissing([bull]);
    await book.remind(bull, 'Phone the vet', on: book.today);
    sold = (await book.addCattle([const NewAnimal(tag: '98A', colour: 'blue', kind: 'cow')])).single;
    await book.sellCattle([sold], to: 'auction', buyer: 'An auction');
    counted = await book.countGroup(two, 3);
    ben = 'ben';
    // Another phone writes these. They are here so that each profile can be tried on the same farm.
    await book.save(
      Act.changePeople,
      (farm) => Entry(
        'test',
        changes: [
          Change(ben, What.type, Type.person),
          Change(ben, What.name, 'Ben'),
          Change(ben, What.profile, Profile.farmer.name),
          Change('anna', What.profile, profile.name),
          const Change('cara', What.type, Type.person),
          Change('cara', What.profile, Profile.farmer.name),
        ],
      ),
    );
    return store;
  }
}

String tagged(FarmBook book, String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;

final _photo = File('test/farm/photos/herd-with-place.jpg').readAsBytesSync();

/// Everything a person can do on a farm, and what it asks of their profile. A new action belongs here too.
final everyAction = <String, (Act, Future<void> Function(FarmBook book, Prepared on))>{
  'add a camp': (Act.changeHerd, (book, on) => book.addCamp('Dam')),
  'add a group': (Act.changeHerd, (book, on) => book.addGroup('4', camp: on.hill)),
  'rename a camp': (Act.changeHerd, (book, on) => book.renameCamp(on.hill, 'High Hill')),
  'rename a group': (Act.changeHerd, (book, on) => book.renameGroup(on.one, 'Heifers')),
  'move a group': (Act.changeHerd, (book, on) => book.moveGroup(on.one, camp: on.river)),
  'remove a camp': (Act.changeHerd, (book, on) => book.removeCamp(on.river)),
  'remove a group': (Act.changeHerd, (book, on) => book.removeGroup(on.empty)),
  'add cattle': (
    Act.changeHerd,
    (book, on) => book.addCattle([const NewAnimal(tag: '0451', colour: 'blue', kind: 'cow')]),
  ),
  'undo adding': (Act.changeHerd, (book, on) => book.undoAdding(on.unsorted)),
  'sort cattle': (Act.changeHerd, (book, on) => book.sortInto(on.one, [on.unsorted])),
  'add a breed': (Act.changeHerd, (book, on) => book.addBreed(on.unsorted, Breed.pure('Nguni'))),
  'change a tag': (
    Act.recordWork,
    (book, on) => book.changeTag(on.unsorted, tag: '98', colour: 'blue', reason: 'Lost'),
  ),
  'put a detail right': (Act.changeHerd, (book, on) => book.fixDetail(on.unsorted, Detail.kind, 'heifer')),
  'take back later': (Act.recordWork, (book, on) => book.takeBackLater(on.treated, reason: 'Did not happen')),
  'rename the farm': (Act.changeHerd, (book, on) => book.renameFarm('Play farm')),
  'remove a product': (Act.changeHerd, (book, on) => book.removeProduct(on.product)),
  'change a profile': (Act.changePeople, (book, on) => book.changeProfile(on.ben, Profile.worker)),
  'remove a person': (Act.changePeople, (book, on) => book.removePerson(on.ben)),
  'change my name': (Act.own, (book, on) => book.renameMe('Anne')),
  'change my photo': (Act.own, (book, on) => book.changeMyPhoto('me.jpg')),
  'add my photo': (Act.own, (book, on) => book.addPhoto('anna', _photo)),
  'add a photo of the farm': (Act.changeHerd, (book, on) => book.addPhoto('farm', _photo)),
  'add a photo of an animal': (Act.recordWork, (book, on) => book.addPhoto(on.unsorted, _photo)),
  'join the farm': (Act.own, (book, on) => book.joinFarm(personName: 'Anna', profile: Profile.farmer)),
  'add a tag colour': (Act.addTagInSession, (book, on) => book.addTagColour('orange')),
  'add an unknown tag': (
    Act.addTagInSession,
    (book, on) =>
        book.addCattleInSession(on.session, const NewAnimal(tag: '0451', colour: 'blue', kind: 'cow')),
  ),
  'save a product': (
    Act.recordWork,
    (book, on) => book.saveProduct(id: on.product, name: 'Sample 2', label: label),
  ),
  'start a session': (Act.recordWork, (book, on) => book.startSession(groups: [on.one], jobs: [weigh])),
  'change the bottle': (
    Act.recordWork,
    (book, on) => book.changeBottle(on.session, const Vaccinate(), on.bottle),
  ),
  'change the mark': (
    Act.recordWork,
    (book, on) => book.changeMark(on.session, Mark.typed('KB3', tattoo: false)!),
  ),
  'add to a session': (Act.recordWork, (book, on) => book.addToSession(on.session, on.unsorted)),
  'record a weight': (
    Act.recordWork,
    (book, on) => book.record(on.session, tagged(book, '0017'), weigh, {Weigh.grams: 348500}),
  ),
  'record a dose': (
    Act.recordWork,
    (book, on) => book.record(on.session, tagged(book, '17'), const Vaccinate(), Dose.dataOf(on.bottle)),
  ),
  'skip a job': (
    Act.recordWork,
    (book, on) => book.skip(on.session, tagged(book, '17'), [weigh], reason: 'Animal absent'),
  ),
  'correct a weight': (
    Act.recordWork,
    (book, on) =>
        book.correct(on.session, tagged(book, '18'), weigh, {Weigh.grams: 401000}, reason: 'Misread'),
  ),
  'take a weight back': (
    Act.recordWork,
    (book, on) => book.takeBack(on.session, tagged(book, '18'), weigh, reason: 'Wrong animal'),
  ),
  'add a job to a session': (Act.recordWork, (book, on) => book.addJobs(on.session, const [Condition()])),
  'treat an animal': (
    Act.recordWork,
    (book, on) => book.treat(on.unsorted, problem: 'Lame', medicine: 'New', given: 5000, checkAfter: 3),
  ),
  'answer a check': (Act.recordWork, (book, on) => book.answerCheck(tagged(book, '204'), now: 'better')),
  'mark as missing': (Act.recordWork, (book, on) => book.markMissing([tagged(book, '17')])),
  'mark as found': (Act.recordWork, (book, on) => book.markFound(tagged(book, '204'))),
  'set a reminder': (
    Act.recordWork,
    (book, on) => book.remind(on.unsorted, 'Look at the hoof', on: book.today),
  ),
  'put a reminder away': (
    Act.recordWork,
    (book, on) => book.attentionDone(tagged(book, '204'), Waits.reminder),
  ),
  'record a birth': (
    Act.recordWork,
    (book, on) => book.recordBirth(tagged(book, '0017'), const [NewCalf(sex: NewCalf.female)]),
  ),
  'dip a group': (Act.recordWork, (book, on) => book.dip([on.one], medicine: 'New dip', noSlaughter: 7)),
  'count a group': (Act.recordWork, (book, on) => book.countGroup(on.two, 2)),
  'say that all are there': (Act.recordWork, (book, on) => book.allAreThere(on.two)),
  'undo a count': (Act.recordWork, (book, on) => book.undo(on.counted)),
  'keep cattle where they were counted': (
    Act.changeHerd,
    (book, on) => book.keepWhereCounted(on.two, [on.unsorted]),
  ),
  'buy cattle': (
    Act.changeHerd,
    (book, on) =>
        book.buyCattle(const [NewAnimal(tag: '0451', colour: 'blue', kind: 'cow')], from: 'A neighbour'),
  ),
  'sell cattle': (
    Act.changeHerd,
    (book, on) => book.sellCattle([on.unsorted, tagged(book, '18')], to: 'farmer', buyer: 'A neighbour'),
  ),
  'record a death': (Act.changeHerd, (book, on) => book.recordDeath(tagged(book, '0017'), cause: 'unknown')),
  'put back in the herd': (Act.changeHerd, (book, on) => book.returnToHerd(on.sold)),
  'finish a session': (Act.recordWork, (book, on) => book.finishSession(on.session, reason: 'Animal absent')),
  'discard a session': (Act.recordWork, (book, on) => book.discardSession(on.session, reason: 'Mistake')),
};

void main() {
  late MemoryStore store;
  late FarmBook book;

  setUp(() async {
    store = MemoryStore();
    book = await smallFarm(store);
  });

  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
  Future<String> session() => book.startSession(groups: [book.farm.groups.first.id], jobs: [weigh]);

  test('a weight stays with its own animal and is there after reopening', () async {
    final id = await session();
    await book.record(id, idOf('0017'), weigh, {Weigh.grams: 348500});

    final again = await openBook(store);
    for (final farm in [book.farm, again.farm]) {
      expect(farm.session(id)!.result(idOf('0017'), weigh)!.data, {Weigh.grams: 348500});
      expect(farm.session(id)!.result(idOf('17'), weigh), isNull);
      expect(farm.session(id)!.left(weigh), 2);
    }
    final record = store.own.last;
    expect((record.person, record.device, record.n, record.on.text), ('anna', 'phone-a', 8, '2027-01-04'));
  });

  test('a record is the same after a trip through the file', () {
    for (final record in store.own) {
      expect(Record.fromLine(record.toLine()).toLine(), record.toLine());
    }
  });

  test('a failed save changes nothing and can be tried again', () async {
    final id = await session();
    final before = store.own.length;
    store.fails = true;
    await expectLater(
      book.record(id, idOf('0017'), weigh, {Weigh.grams: 348500}),
      throwsA(FarmProblem.notSaved),
    );
    expect(book.farm.session(id)!.result(idOf('0017'), weigh), isNull);
    store.fails = false;
    await book.record(id, idOf('0017'), weigh, {Weigh.grams: 348500});
    expect(store.own, hasLength(before + 1));
    expect(store.own.last.n, before + 1, reason: 'no number is skipped');
  });

  test('two taps at once give one weight', () async {
    final id = await session();
    final taps = [
      for (var i = 0; i < 2; i++)
        book
            .record(id, idOf('0017'), weigh, {Weigh.grams: 348500})
            .then<Object?>((_) => null, onError: (Object e) => e),
    ];
    expect(await Future.wait(taps), [null, FarmProblem.alreadyDone]);
  });

  test('a tag in the herd is refused, also when two are added at once', () async {
    const cow = NewAnimal(tag: '0451', colour: 'yellow', kind: 'cow');
    final adds = [
      for (var i = 0; i < 2; i++) book.addCattle([cow]).then<Object?>((_) => null, onError: (Object e) => e),
    ];
    expect(await Future.wait(adds), [null, FarmProblem.tagInUse]);
    expect(book.farm.find('17').map((animal) => animal.tag), ['17', '0017']);
  });

  test('a worker works in sessions and leaves the herd alone', () async {
    await book.save(
      Act.changePeople,
      (farm) => Entry(
        'person-joined',
        changes: [
          const Change('ben', What.type, Type.person),
          Change('ben', What.profile, Profile.worker.name),
        ],
      ),
    );
    final ben = await openBook(store, device: 'phone-b', person: 'ben');
    await expectLater(ben.addGroup('3'), throwsA(FarmProblem.notAllowed));
    expect(await ben.startSession(groups: [ben.farm.groups.first.id], jobs: [weigh]), isNotEmpty);
  });

  group('every action', () {
    for (final MapEntry(key: name, value: (act, run)) in everyAction.entries) {
      test('$name is one record, survives reopening, and leaves nothing behind when it fails', () async {
        final on = Prepared(), store = await on.make(), before = store.own.length;
        final book = await openBook(store);
        store.fails = true;
        await expectLater(run(book, on), throwsA(FarmProblem.notSaved));
        expect(store.own, hasLength(before));
        expect(book.farm.records, hasLength(before));

        store.fails = false;
        await run(book, on);
        expect(store.own, hasLength(before + 1));
        expect((store.own.last.farm, store.own.last.person), ('farm', 'anna'));
        final again = await openBook(store);
        expect(
          [for (final record in again.farm.records) record.toLine()],
          [for (final record in book.farm.records) record.toLine()],
        );
      });

      test('$name follows the profile', () async {
        for (final profile in Profile.values) {
          final on = Prepared(), store = await on.make(profile: profile);
          final done = run(await openBook(store), on);
          await expectLater(done, may(profile, act) ? completes : throwsA(FarmProblem.notAllowed));
        }
      });
    }
  });

  test('many things saved together are saved all or not at all', () async {
    final before = store.own.length;
    Future<void> two(FarmBook draft) async {
      final camp = await draft.addCamp('River');
      await draft.addGroup('3', camp: camp);
    }

    store.fails = true;
    await expectLater(book.saveTogether(two), throwsA(FarmProblem.notSaved));
    expect(book.farm.camps, hasLength(2));
    store.fails = false;
    await book.saveTogether(two);
    expect(store.own.skip(before).map((record) => record.n), [before + 1, before + 2]);
    expect(book.farm.groups.last.camp, book.farm.camps[1]);
  });

  test('what the service numbered comes first, then what still waits', () async {
    final first = store.own.first;
    final other = Record(
      id: 'b-1',
      farm: 'farm',
      person: 'ben',
      device: 'phone-b',
      n: 1,
      seen: {'phone-a': first.n},
      on: const Day('2027-01-04'),
      at: DateTime.utc(2027, 1, 4),
      kind: 'camp-added',
      v: 1,
      changes: const [Change('c', What.type, Type.camp), Change('c', What.name, 'River')],
    );
    await book.receive([Received(1, first), Received(2, other)]);
    await book.receive([Received(2, other)]);
    expect(book.farm.records.take(3).map((record) => record.id), [first.id, 'b-1', store.own[1].id]);
    expect(book.unsent, hasLength(store.own.length - 1));

    await book.addGroup('3');
    expect(store.own.last.seen, {'phone-b': 1}, reason: 'it now knows of the other phone');
    expect((await openBook(store)).farm.records.map((r) => r.id), book.farm.records.map((r) => r.id));
  });

  test('two phones end the same after 100 random stories without signal', () async {
    for (var story = 0; story < 100; story++) {
      final chance = Random(story), service = <Received>[];
      final on = Prepared(), shared = await on.make();
      service.addAll([for (final (n, record) in shared.own.indexed) Received(n + 1, record)]);
      final phones = [
        for (final person in ['anna', 'ben'])
          await openBook(MemoryStore(), device: 'phone-$person', person: person),
      ];
      // Some of the replies get lost. Then the phone sends the same records again.
      Future<void> connect(FarmBook book) async {
        final there = {for (final one in service) one.record.id};
        for (final record in book.unsent) {
          if (there.add(record.id)) service.add(Received(service.length + 1, record));
        }
        if (chance.nextInt(4) > 0) await book.receive(service.sublist(book.receivedUpTo));
      }

      var saved = service.length;
      for (final book in phones) {
        await book.receive([...service]);
      }
      for (var step = 0; step < 30; step++) {
        final book = phones[chance.nextInt(2)];
        if (chance.nextInt(5) == 0) {
          await connect(book);
          continue;
        }
        final (_, run) = everyAction.values.elementAt(chance.nextInt(everyAction.length));
        final before = book.farm.records.length;
        try {
          await run(book, on);
        } on FarmProblem {
          // Not every action fits at every moment. A refused one saves nothing.
        } on StateError {
          // The animal of this action has another tag by now, or left.
        }
        saved += book.farm.records.length - before;
      }
      for (final book in [...phones, ...phones]) {
        while (book.unsent.isNotEmpty || book.receivedUpTo < service.length) {
          await connect(book);
        }
      }

      final [anna, ben] = [for (final book in phones) book.farm];
      expect(service, hasLength(saved), reason: 'nothing lost or doubled in story $story');
      expect(anna.records.map((record) => record.id), service.map((one) => one.record.id));
      expect(ben.records.map((record) => record.id), service.map((one) => one.record.id));
      expect(_shown(anna), _shown(ben));
    }
  });

  test('1,000 records open within a second', () async {
    final id = await session();
    for (var i = 0; i < 1000; i++) {
      await book.save(Act.recordWork, (farm) => Entry('note', about: [idOf('17')], session: id));
    }
    final watch = Stopwatch()..start();
    final again = await openBook(store);
    expect(again.farm.cattle, hasLength(4));
    expect(watch.elapsedMilliseconds, lessThan(1000));
  });
}

/// What a farmer sees of a farm, as text.
String _shown(Farm farm) => [
  for (final animal in farm.cattle)
    '${animal.tag} ${animal.colour} ${animal.group} ${animal.breed?.name} ${animal.noSlaughterUntil}',
  for (final animal in farm.gone) '${animal.tag} left',
  for (final animal in farm.cattle)
    for (final one in farm.attentionOf(animal.id))
      '${one.waits} ${one.of} ${one.words} ${one.on} ${one.quiet}',
  for (final group in farm.groups)
    '${group.name} ${group.camp} ${group.cattle.length} ${farm.countOf(group.id)?.counted}',
  for (final camp in farm.camps) farm.campName(camp),
  for (final session in farm.sessions)
    '${session.open} ${[for (final job in session.jobs) session.left(job)]} ${session.animals}',
].join('\n');
