import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/attention.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/undo.dart';
import 'package:stockman/farm/whole_group.dart';

import '../stand_ins.dart';

/// Dipping and counting. 0017, 17 and 18 are in Group 1, and 204 is in Group 2.
void main() {
  late FarmBook book;
  late String one, two;

  setUp(() async {
    book = await smallFarm(MemoryStore());
    [one, two] = [for (final group in book.farm.groups) group.id];
  });

  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
  Day? date(String tag) => book.farm.animal(idOf(tag))!.noSlaughterUntil;

  test('a dip gives everyone in the group the same slaughter date, except who was not dipped', () async {
    await book.markMissing([idOf('18')]);
    final dip = await book.dip([one, two], medicine: 'New dip', noSlaughter: 7, notDipped: [idOf('17')]);
    expect(
      (date('0017'), date('17'), date('18'), date('204')),
      (const Day('2027-01-11'), null, null, const Day('2027-01-11')),
    );
    expect((dip.data['cattle'], book.farm.productsTo(Use.dip).single.name), (2, 'New dip'));
    await book.undo(dip);
    expect(date('0017'), isNull);
    expect(book.farm.productsTo(Use.dip), isEmpty);
  });

  test('a dip of nobody is refused', () async {
    await expectLater(
      book.dip([two], medicine: 'New dip', noSlaughter: 0, notDipped: [idOf('204')]),
      throwsA(FarmProblem.empty),
    );
  });

  test('a count never changes the herd, and a wrong one waits until it is solved', () async {
    final before = book.farm.cattle.length;
    await book.countGroup(one, 3);
    expect(book.farm.countOf(one), isNull, reason: 'it was right');

    await book.countGroup(one, 2);
    expect(book.farm.countOf(one), (counted: 2, expected: 3, on: book.today));
    expect(book.farm.attention(book.today).single.waits, Waits.wrongCount);
    expect(book.farm.cattle, hasLength(before));

    await book.markMissing([idOf('17')], group: one);
    expect(book.farm.countOf(one), isNull);
    expect(book.farm.attention(book.today).single.waits, Waits.missing);
    await book.countGroup(one, 2);
    expect(book.farm.countOf(one), isNull, reason: 'a missing animal is not expected');
  });

  test('ticking everyone solves a wrong count, and so does the next right one', () async {
    await book.countGroup(one, 2);
    await book.allAreThere(one);
    expect(book.farm.countOf(one), isNull);
    await book.countGroup(one, 4);
    await book.countGroup(one, 3);
    expect(book.farm.countOf(one), isNull);
  });

  test('one too many can stay where it was counted', () async {
    await book.countGroup(two, 2);
    await book.keepWhereCounted(two, [idOf('17')]);
    expect(book.farm.animal(idOf('17'))!.group, two);
    expect(book.farm.countOf(two), isNull);
  });

  test('one that was missing is found by a count that is too many', () async {
    final lost = idOf('17'), home = book.farm.animal(lost)!.group;
    await book.markMissing([lost]);
    await book.countGroup(home!, 4);
    final kept = await book.keepWhereCounted(home, [lost]);
    expect(book.farm.animal(lost)!.isMissing, isFalse);
    expect(book.farm.animal(lost)!.group, home);
    expect(kept.kind, 'found', reason: 'it did not move');

    await book.undo(kept);
    expect(book.farm.animal(lost)!.isMissing, isTrue);
    expect(book.farm.countOf(home), isNotNull);
  });
}
