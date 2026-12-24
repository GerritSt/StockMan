import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/questions.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/farm/sessions.dart';

import '../stand_ins.dart';

/// The cases of design-lab/farm-record/model.mjs, now with the app itself.
void main() {
  late List<Received> service;
  late FarmBook anna, ben;
  late String one, two, hill, valley, river;

  Future<void> connect(FarmBook book) async {
    for (final record in book.unsent) {
      service.add(Received(service.length + 1, record));
    }
    await book.receive([...service]);
  }

  /// Both phones have the small farm, and know of each other's work so far.
  setUp(() async {
    service = [];
    anna = await smallFarm(MemoryStore());
    river = await anna.addCamp('River');
    [one, two] = [for (final group in anna.farm.groups) group.id];
    [hill, valley] = [for (final group in anna.farm.groups) group.camp!];
    await connect(anna);
    ben = await openBook(MemoryStore(), device: 'phone-b', person: 'ben');
    await connect(ben);
    await ben.joinFarm(personName: 'Ben', profile: Profile.foreman);
    await connect(ben);
    await connect(anna);
  });

  String idOf(String tag) => anna.farm.cattle.firstWhere((animal) => animal.tag == tag).id;

  /// Both reconnect, the given one first. Then both know everything.
  Future<void> reconnect(FarmBook first) async {
    final second = first == anna ? ben : anna;
    await connect(first);
    await connect(second);
    await connect(first);
    expect(
      [for (final record in anna.farm.records) record.id],
      [for (final record in ben.farm.records) record.id],
    );
    expect([for (final one in anna.farm.questions) one.id], [for (final one in ben.farm.questions) one.id]);
  }

  Future<void> answer(FarmBook book, Question question, List<Change> changes) => book.save(
    Act.answerQuestions,
    (farm) => Entry('question-answered', about: question.of, changes: changes, answers: question.id),
  );

  /// Runs a story twice, because either phone can be the first to find signal.
  void inBothOrders(String name, Future<void> Function(FarmBook first) story) {
    test('$name, Anna first', () => story(anna));
    test('$name, Ben first', () => story(ben));
  }

  inBothOrders('one group in two camps is asked once, and the first answer counts', (first) async {
    await anna.moveGroup(one, camp: river);
    await ben.moveGroup(one, camp: valley);
    expect([anna.farm.questions, ben.farm.questions], everyElement(isEmpty));
    await reconnect(first);

    final question = anna.farm.questions.single;
    expect((question.what, question.of.single), (What.camp, one));
    expect(
      {for (final (i, camp) in question.choices.indexed) camp: question.records[i].person},
      {river: 'anna', valley: 'ben'},
    );
    expect(anna.farm.campsInQuestion(one), unorderedEquals([river, valley]));
    expect(anna.farm.campsInQuestion(two), isEmpty);

    // Both answer at the same moment, and differently.
    await answer(anna, question, question.answer(river));
    await answer(ben, question, question.answer(valley));
    await reconnect(first);
    for (final farm in [anna.farm, ben.farm]) {
      expect(farm.questions, isEmpty);
      expect(farm.group(one)!.camp, first == anna ? river : valley);
      expect(farm.answer(question.id)!.person, first == anna ? 'anna' : 'ben');
      expect(farm.history(one).where((record) => record.answers != null), hasLength(2));
    }
  });

  inBothOrders('cattle sorted into two groups are one question together', (first) async {
    final three = await anna.addGroup('3');
    await reconnect(anna);
    await anna.sortInto(two, [idOf('17'), idOf('0017')]);
    await ben.sortInto(three, [idOf('17'), idOf('0017')]);
    await reconnect(first);

    final question = ben.farm.questions.single;
    expect(question.what, What.group);
    expect(question.of, unorderedEquals([idOf('17'), idOf('0017')]));
    expect((ben.farm.isInQuestion(idOf('17')), ben.farm.isInQuestion(idOf('18'))), (true, false));
    await answer(ben, question, question.answer(two));
    await reconnect(first);
    expect(anna.farm.questions, isEmpty);
    expect(anna.farm.group(two)!.cattle.map((animal) => animal.tag), ['17', '0017', '204']);
  });

  group('the same tag for two new animals', () {
    const found = NewAnimal(tag: '0451', colour: 'blue', kind: 'cow');

    Future<Question> bothAdd(FarmBook first) async {
      await anna.addCattle([found]);
      await ben.addCattle([found]);
      await reconnect(first);
      return anna.farm.questions.single;
    }

    inBothOrders('are two animals, and one keeps the tag', (first) async {
      final question = await bothAdd(first);
      expect((question.what, question.of.length, question.choices), (What.tag, 2, question.of));
      final [keeps, waits] = question.of;
      await answer(ben, question, question.answer(keeps));
      await reconnect(first);
      expect((anna.farm.animal(keeps)!.tag, anna.farm.animal(waits)!.tag), ('0451', ''));
      expect(anna.farm.questions, isEmpty);
      expect(anna.farm.cattle, hasLength(6));
      await anna.changeTag(waits, tag: '0452', colour: 'blue');
      expect(anna.farm.animal(waits)!.tag, '0452');
    });

    inBothOrders('are one animal, with one history', (first) async {
      Future<void> weighs(FarmBook book, int grams) async {
        final id = await book.addCattle([found]);
        final session = await book.startSession(groups: [one], jobs: const [Weigh()]);
        await book.addToSession(session, id.single);
        await book.record(session, id.single, const Weigh(), {Weigh.grams: grams});
      }

      await weighs(anna, 300000);
      await weighs(ben, 301000);
      await reconnect(first);
      final question = anna.farm.questions.single;
      await answer(anna, question, question.answerOneAnimal);
      await reconnect(first);
      final farm = ben.farm, animal = farm.cattle.singleWhere((animal) => animal.tag == '0451');
      expect(farm.questions, isEmpty);
      expect(farm.cattle, hasLength(5));
      expect(
        farm.results(animal.id, const Weigh()).map((result) => result.data[Weigh.grams]),
        unorderedEquals([300000, 301000]),
      );
    });
  });

  group('nobody is asked', () {
    void nothingToAsk(Farm farm) => expect(farm.questions, isEmpty);

    test('when one phone knew of the other', () async {
      await anna.moveGroup(one, camp: river);
      await reconnect(anna);
      await ben.moveGroup(one, camp: valley);
      await reconnect(ben);
      nothingToAsk(anna.farm);
      expect(anna.farm.group(one)!.camp, valley);
    });

    inBothOrders('when both say the same', (first) async {
      await anna.moveGroup(one, camp: river);
      await ben.moveGroup(one, camp: river);
      await reconnect(first);
      nothingToAsk(anna.farm);
    });

    inBothOrders('when both changed something else', (first) async {
      await anna.moveGroup(one, camp: river);
      await ben.moveGroup(two, camp: river);
      await ben.renameGroup(one, 'Heifers');
      await anna.renameGroup(one, 'Weaners');
      await reconnect(first);
      nothingToAsk(anna.farm);
      expect(anna.farm.group(one)!.name, first == anna ? 'Heifers' : 'Weaners');
    });

    inBothOrders('any more after someone who saw both moved the group again', (first) async {
      await anna.moveGroup(one, camp: river);
      await ben.moveGroup(one, camp: valley);
      await reconnect(first);
      await ben.moveGroup(one, camp: hill);
      await reconnect(ben);
      nothingToAsk(anna.farm);
      expect(anna.farm.group(one)!.camp, hill);
    });
  });

  inBothOrders('several moves without signal end in one question about the last ones', (first) async {
    await anna.moveGroup(one, camp: valley);
    await anna.moveGroup(one, camp: river);
    await ben.moveGroup(one, camp: valley);
    await reconnect(first);
    expect(anna.farm.questions.single.choices, unorderedEquals([river, valley]));
  });
}
