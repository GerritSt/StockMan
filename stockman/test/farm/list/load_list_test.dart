import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/list/list_animal.dart';
import 'package:stockman/farm/list/list_check.dart';
import 'package:stockman/farm/list/load_list.dart';
import 'package:stockman/farm/list/loads.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/questions.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/farm/work_done.dart';

import '../../stand_ins.dart';
import 'lists.dart';

const _list = '''
  Oormerk | Kleur | Ras | Geslag | Gebore | Moer | Groep | Merk
  50 | Blou | Angus | Koei | 5/3/2020 | | Groep 1 | D
  51 | Blou | Angus | Koei | 2016 | 50 | Speen | D
  52 | Rooi | Nguni | Vers | einde winter | 999 | Speen |
  C-1 | Blou | Angus | Koei | | | |
  C-1 | Blou | Nguni | Vers | | | |
   | Blou | Angus | Koei | | | |''';

void main() {
  late MemoryStore store;
  late FarmBook book;
  setUp(() async => book = await smallFarm(store = MemoryStore()));

  Animal animal(FarmBook book, String tag) => book.farm.cattle.singleWhere((one) => one.tag == tag);
  String? groupOf(FarmBook book, String tag) => switch (animal(book, tag).group) {
    final group? => book.farm.group(group)!.name,
    _ => null,
  };

  Future<String> load(
    FarmBook book,
    List<ListAnimal> rows, {
    String file = 'beeste.xlsx',
    Map<String, String> answers = const {},
  }) => book.loadList(rows, file: file, plan: planOf(tableOf(_list)), answers: answers);

  /// Everything that can be seen of the herd, to compare two phones or two moments.
  List<Object?> herd(FarmBook book) => [
    for (final one in [...book.farm.cattle]..sort((a, b) => a.id.compareTo(b.id)))
      '${one.id} ${one.tag} ${one.colour} ${one.kind} ${one.breed?.name} ${one.born?.text} ${one.group} '
          '${book.farm.now(one.id, What.mother)} ${book.farm.detailsOf(one.id)}',
  ];

  test('the rows that are ready come in with everything that the list says', () async {
    await load(book, rowsOf(_list));
    final cow = animal(book, '50');
    expect((cow.colour, cow.kind, cow.breed!.name, cow.born!.text), ('blue', 'cow', 'Angus', '2020-03-05'));
    // Groep 1 is the group that was there. Speen is new and is made once.
    expect((groupOf(book, '50'), groupOf(book, '51'), groupOf(book, '52')), ('1', 'Speen', 'Speen'));
    expect(book.farm.groups.where((group) => group.name == 'Speen'), hasLength(1));
    expect(book.farm.now(animal(book, '51').id, What.mother), cow.id);
    expect(book.farm.detailsOf(animal(book, '51').id)[Kept.born], '2016');
    // Her mother is not in the herd, so her number stays the farmer's own word.
    expect(book.farm.detailsOf(animal(book, '52').id), {Kept.born: 'einde winter', Kept.mother: '999'});
    expect(book.farm.cattle, hasLength(4 + 3));
    expect(book.farm.loads.single.check.unanswered, hasLength(2));
  });

  test('loading is one piece of work with the name of the file', () async {
    await book.addCattle([const NewAnimal(tag: '900', colour: 'blue', kind: 'cow')]);
    await load(book, rowsOf(_list));
    final work = book.farm.workDone.first;
    expect((work.cattle, book.farm.fileOf(work.record)), (3, 'beeste.xlsx'));
    expect(work.load, isNotNull);
  });

  test('loading the same list again adds nothing, also not the cattle without a tag', () async {
    final rows = rowsOf(_list);
    final answers = {'twice:C-1': Says.bothAreRight, 'no-tag:Koeie:7': Says.load};
    await load(book, rows, answers: answers);
    expect(book.farm.cattle, hasLength(4 + 6));
    final again = ListCheck(book.farm, rows);
    expect((again.ready.length, again.waiting.length, again.inHerd.length), (0, 0, 6));
    await expectLater(load(book, rows), throwsA(FarmProblem.empty));
    expect(book.farm.cattle, hasLength(4 + 6));

    // A longer list with a row above the others only brings the new one.
    final longer = rowsOf(_list.replaceFirst('  50 |', '  49 | Blou | Angus | Koei | | | |\n  50 |'));
    final more = ListCheck(book.farm, longer);
    expect([for (final row in more.ready) row.tag], ['49']);
    expect(more.waiting, isEmpty);
  });

  test('what the farmer left out is not asked again', () async {
    final rows = rowsOf(_list);
    await load(book, rows, answers: {'no-tag:Koeie:7': Says.leaveOut, 'twice:C-1': rows[3].id});
    final again = ListCheck(book.farm, rows);
    expect(again.questions, isEmpty);
    expect([for (final row in again.leftOutBefore) row.row], [7]);
    expect(book.farm.loads.single.check.unanswered, isEmpty);
  });

  test('questions can wait, and are answered after the app was closed', () async {
    final id = await load(book, rowsOf(_list));
    book = await openBook(store);
    final before = book.farm.cattle.length;
    ListLoad now() => book.farm.loads.single;
    expect((now().id, now().file), (id, 'beeste.xlsx'));

    final [twice, noTag] = now().check.unanswered.toList();
    expect(await book.answerList(id, twice, Says.bothAreRight), (cattle: 2, weights: 0));
    // A tag belongs to one animal. The second one waits for a tag of its own.
    final without = book.farm.cattle.singleWhere((one) => one.tag.isEmpty);
    expect(book.farm.detailsOf(without.id), {Kept.tag: 'C-1'});
    expect(await book.answerList(id, noTag, Says.leaveOut), (cattle: 0, weights: 0));
    expect(now().check.unanswered, isEmpty);
    expect(book.farm.cattle, hasLength(before + 2));

    // A second answer from another phone, or a second quick tap, does nothing.
    await expectLater(book.answerList(id, noTag, Says.load), throwsA(FarmProblem.alreadyDone));
    expect(book.farm.cattle, hasLength(before + 2));
    final herdNow = herd(book);
    expect(herd(book = await openBook(store)), herdNow);
  });

  test('a load can be taken back with its answers, and then loaded again', () async {
    final before = herd(book), rows = rowsOf(_list);
    final id = await load(book, rows, answers: {'twice:C-1': Says.bothAreRight});
    await book.answerList(id, book.farm.loads.single.check.unanswered.single, Says.load);
    expect(book.farm.cattle, hasLength(4 + 6));
    await book.takeBackLoad(id);
    expect(herd(book), before);
    expect(book.farm.loads, isEmpty);
    expect(book.farm.groups.where((group) => group.name == 'Speen'), isEmpty);
    expect(book.farm.workDone.where((work) => work.load != null), isEmpty);
    book = await openBook(store);
    expect(herd(book), before);
    await expectLater(book.takeBackLoad(id), throwsA(FarmProblem.gone));
    expect(ListCheck(book.farm, rows).ready, hasLength(3));
    await load(book, rows);
    expect(book.farm.cattle, hasLength(4 + 3));
  });

  test('after something was recorded for one of its cattle a load stays', () async {
    final id = await load(book, rowsOf(_list));
    await book.sortInto(null, [animal(book, '51').id]);
    expect(book.farm.loads.single.canTakeBack, isTrue, reason: 'a group is no work');
    await book.startSession(groups: [animal(book, '50').group!], jobs: const [Weigh()]);
    expect(book.farm.loads.single.canTakeBack, isFalse);
    await expectLater(book.takeBackLoad(id), throwsA(FarmProblem.inUse));
    expect(book.farm.cattle, hasLength(4 + 3));
  });

  test('a new group that other cattle came into stays when the load goes', () async {
    final id = await load(book, rowsOf(_list));
    final group = book.farm.groups.singleWhere((one) => one.name == 'Speen').id;
    await book.sortInto(group, [animal(book, '204').id]);
    await book.takeBackLoad(id);
    expect(groupOf(book, '204'), 'Speen');
    expect(book.farm.cattle, hasLength(4));
  });

  test('when the phone can\'t save, nothing of the list is there', () async {
    final before = herd(book);
    store.fails = true;
    await expectLater(load(book, rowsOf(_list)), throwsA(anything));
    expect(herd(book), before);
    expect(book.farm.loads, isEmpty);
    store.fails = false;
    expect(herd(await openBook(store)), before);
  });

  test('a worker can\'t load a list', () async {
    final worker = await openBook(MemoryStore(), device: 'phone-ben', person: 'ben');
    await worker.receive([for (final (at, one) in store.own.indexed) Received(at + 1, one)]);
    await worker.joinFarm(personName: 'Ben', profile: Profile.worker);
    await expectLater(load(worker, rowsOf(_list)), throwsA(FarmProblem.notAllowed));
  });

  test('two phones that load the same list end with one herd, and say so', () async {
    final service = <Received>[], rows = rowsOf(_list);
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
    await load(book, rows);
    await load(other, rows);
    for (final one in [book, other, book]) {
      await connect(one);
    }
    expect(herd(book), herd(other));
    // The app asks about every tag that two phones added, as it does for typed tags.
    expect(book.farm.questions, hasLength(3));
    // Taking one of the two back ends all those questions at once.
    expect(book.farm.loads, hasLength(2));
    await book.takeBackLoad(book.farm.loads.first.id);
    for (final one in [book, other, book]) {
      await connect(one);
    }
    expect(herd(book), herd(other));
    expect(other.farm.questions, isEmpty);
    expect(other.farm.cattle, hasLength(4 + 3));
  });

  test('a list of 5000 cattle loads within a few seconds, in parts that can be sent', () async {
    final rows = rowsOf(
      'Oormerk | Ras | Gebore | Moer\n'
      '${[for (var i = 0; i < 5000; i++) 'K-$i | Bonsmara | 5/3/2020 | K-${i ~/ 2}'].join('\n')}',
    );
    final watch = Stopwatch()..start();
    await load(book, rows);
    final again = ListCheck(book.farm, rows);
    watch.stop();
    stdout.writeln('5000 cattle: ${watch.elapsedMilliseconds} ms');
    expect((book.farm.cattle.length, again.inHerd.length), (5004, 5000));
    expect(watch.elapsed, lessThan(const Duration(seconds: 10)));
    expect(store.own.where((one) => loadOf(one) != null).every((one) => one.about.length <= 250), isTrue);
    await book.takeBackLoad(book.farm.loads.single.id);
    expect(book.farm.cattle, hasLength(4));
  });
}
