import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/attention.dart';
import 'package:stockman/farm/breed.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/treatment.dart';
import 'package:stockman/farm/undo.dart';

import '../stand_ins.dart';

/// Births, buying, selling and deaths.
void main() {
  late MemoryStore store;
  late FarmBook book;

  setUp(() async {
    store = MemoryStore();
    book = await smallFarm(store);
  });

  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
  List<String> tags() => [for (final animal in book.farm.cattle) animal.tag];

  group('a birth', () {
    test('gives the calf its parents, breed, group and birth date', () async {
      await book.addBreed(idOf('0017'), Breed.pure('Nguni'));
      await book.addBreed(idOf('204'), Breed.pure('Angus'));
      await book.recordBirth(
        idOf('0017'),
        const [NewCalf(sex: NewCalf.male, tag: 'C-1', colour: 'green', grams: 34000)],
        father: idOf('204'),
        on: const Day('2027-01-03'),
      );
      book = await openBook(store);
      final calf = book.farm.animal(idOf('C-1'))!, mother = book.farm.animal(idOf('0017'))!;
      expect(
        (calf.kind, calf.sex, calf.colour, calf.born),
        ('calf', 'male', 'green', const Day('2027-01-03')),
      );
      expect((calf.mother, calf.father, calf.group), (mother.id, idOf('204'), mother.group));
      expect(calf.breed!.toData(), Breed.eighths({'Nguni': 4, 'Angus': 4}).toData());
    });

    test('of twins with one born dead adds one calf, which can wait for its tag', () async {
      final before = book.farm.cattle.length;
      final born = await book.recordBirth(idOf('0017'), const [
        NewCalf(sex: NewCalf.female),
        NewCalf(sex: NewCalf.male, bornDead: true, tag: 'never', grams: 20000),
      ]);
      expect(book.farm.cattle, hasLength(before + 1));
      expect((born.data['calves']! as List).last, {'sex': 'male', 'dead': true});
      expect(book.farm.attention(book.today).single.waits, Waits.noTag);

      await book.undo(born);
      expect(book.farm.cattle, hasLength(before));
      expect(book.farm.attention(book.today), isEmpty);
    });

    test('can not be undone once something was recorded for the calf', () async {
      final born = await book.recordBirth(idOf('0017'), const [NewCalf(sex: NewCalf.female, tag: 'C-1')]);
      await book.treat(idOf('C-1'), problem: 'Eye');
      await expectLater(book.undo(born), throwsA(FarmProblem.inUse));
    });

    test('refuses a tag that is in the herd or given twice', () async {
      for (final calves in const [
        [NewCalf(sex: NewCalf.female, tag: '17')],
        [NewCalf(sex: NewCalf.female, tag: 'C-1'), NewCalf(sex: NewCalf.male, tag: 'C-1')],
      ]) {
        await expectLater(book.recordBirth(idOf('0017'), calves), throwsA(FarmProblem.tagInUse));
      }
    });
  });

  test('bought cattle join the herd in one go, and leave it again with one undo', () async {
    final bought = await book.buyCattle(
      const [
        NewAnimal(tag: '901', colour: 'blue', kind: 'heifer'),
        NewAnimal(tag: '902', colour: 'blue', kind: 'heifer'),
      ],
      from: ' A neighbour ',
      cents: 2500050,
    );
    expect(tags(), containsAll(['901', '902']));
    expect((bought.data['from'], bought.data['cents']), ('A neighbour', 2500050));
    await book.undo(bought);
    expect(tags(), isNot(contains('901')));
  });

  group('what left the herd', () {
    test('keeps its history, and its tag is not given to another animal', () async {
      final sold = idOf('17');
      await book.sellCattle([sold], to: 'auction', buyer: 'An auction', cents: 1450000);
      expect(tags(), isNot(contains('17')));
      expect(book.farm.gone.single.id, sold);
      expect(book.farm.history(sold), hasLength(2));

      const again = NewAnimal(tag: '17', colour: 'blue', kind: 'cow');
      await expectLater(book.addCattle([again]), throwsA(FarmProblem.tagHasLeft));
      await expectLater(book.buyCattle([again], from: 'A neighbour'), throwsA(FarmProblem.tagHasLeft));
      await expectLater(
        book.changeTag(idOf('18'), tag: '17', colour: 'blue'),
        throwsA(FarmProblem.tagHasLeft),
      );
    });

    test('comes back with undo, or later from its card', () async {
      final group = book.farm.animal(idOf('17'))!.group, one = idOf('17'), other = idOf('18');
      final sale = await book.sellCattle([one, other], to: 'farmer', buyer: 'A neighbour');
      await book.undo(sale);
      expect(tags(), containsAll(['17', '18']));

      await book.recordDeath(one, cause: 'unknown', note: 'Found in the camp');
      await book.addCamp('Something later');
      await book.returnToHerd(one);
      expect(book.farm.animal(idOf('17'))!.group, group);
      expect(book.farm.gone, isEmpty);
      await expectLater(book.returnToHerd(one), throwsA(FarmProblem.alreadyDone));
    });

    test('asks nothing any more', () async {
      await book.treat(idOf('17'), problem: 'Lame', checkAfter: 0);
      expect(book.farm.attention(book.today), hasLength(1));
      await book.recordDeath(idOf('17'), cause: 'illness');
      expect(book.farm.attention(book.today), isEmpty);
    });
  });

  test('selling names who may not be slaughtered yet', () async {
    await book.treat(idOf('17'), problem: 'Lame', medicine: 'New LA', given: 5000, noSlaughter: 14);
    final both = [idOf('17'), idOf('18')];
    expect(book.farm.notForSlaughter(both, book.today), [both.first]);
    expect(book.farm.notForSlaughter(both, const Day('2027-01-19')), isEmpty, reason: 'the day after');
    final sale = await book.sellCattle(both, to: 'abattoir', buyer: 'An abattoir');
    expect(sale.data['early'], [both.first]);
  });
}
