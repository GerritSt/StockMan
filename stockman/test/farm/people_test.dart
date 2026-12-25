import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/problems.dart';

import '../stand_ins.dart';

void main() {
  late MemoryStore store;
  late FarmBook book;
  setUp(() async => book = await smallFarm(store = MemoryStore()));

  /// Ben comes in on another phone. Both phones write in one store here, because sharing has its own test.
  Future<FarmBook> joined(Profile profile) async {
    final ben = await openBook(store, device: 'phone-b', person: 'ben');
    await ben.joinFarm(personName: 'Ben', profile: profile);
    return ben;
  }

  test('the table of profiles', () {
    expect(
      {for (final act in Act.values) act: may(Profile.worker, act)},
      {
        Act.recordWork: true,
        Act.addTagInSession: true,
        Act.changeHerd: false,
        Act.changePeople: false,
        Act.answerQuestions: false,
        Act.takeRecordsOut: false,
        Act.own: true,
      },
    );
    for (final act in Act.values) {
      expect((may(Profile.farmer, act), may(Profile.foreman, act)), (true, act != Act.takeRecordsOut));
    }
  });

  test('whoever starts the farm is its farmer', () async {
    expect((book.profile, book.farm.personName('anna')), (Profile.farmer, 'Anna'));
    expect((book.farm.farmName, book.farm.isSample), ('Sample farm', true));
    final own = await openBook(MemoryStore());
    await expectLater(own.startFarm(name: ' ', personName: 'Anna'), throwsA(FarmProblem.empty));
    await own.startFarm(name: 'My farm', personName: 'Anna');
    expect(own.farm.isSample, isFalse);
  });

  test('someone joins with a profile, gets another one, and leaves with their name on their work', () async {
    final ben = await joined(Profile.worker);
    expect(ben.profile, Profile.worker);
    book = await openBook(store);
    await book.changeProfile('ben', Profile.foreman);
    expect(book.farm.profileOf('ben'), Profile.foreman);
    await book.removePerson('ben');
    expect(book.farm.people, ['anna']);
    expect(book.farm.personName('ben'), 'Ben');
    await expectLater(book.changeProfile('ben', Profile.farmer), throwsA(FarmProblem.gone));
  });

  test('someone who was removed can join again as the same person', () async {
    await joined(Profile.worker);
    book = await openBook(store);
    await book.removePerson('ben');
    final again = await joined(Profile.foreman);
    expect(again.farm.people, ['anna', 'ben']);
    expect(again.profile, Profile.foreman);
  });

  test('a farm keeps one farmer', () async {
    await joined(Profile.foreman);
    book = await openBook(store);
    await expectLater(book.changeProfile('anna', Profile.worker), throwsA(FarmProblem.lastFarmer));
    await expectLater(book.removePerson('anna'), throwsA(FarmProblem.lastFarmer));
    await book.changeProfile('ben', Profile.farmer);
    await book.changeProfile('anna', Profile.worker);
    expect(book.profile, Profile.worker);
  });

  test('everyone changes only their own name and photo', () async {
    final ben = await joined(Profile.worker);
    await ben.renameMe(' Benjamin ');
    await ben.changeMyPhoto('ben.jpg');
    expect((ben.farm.personName('ben'), ben.farm.photoOf('ben')), ('Benjamin', 'ben.jpg'));
    expect((ben.farm.personName('anna'), ben.farm.photoOf('anna')), ('Anna', null));
  });
}
