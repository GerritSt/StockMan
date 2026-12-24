import 'cattle.dart';
import 'farm_book.dart';
import 'groups.dart';

extension SampleFarm on FarmBook {
  /// Fills a new farm with invented cattle to play with.
  Future<void> addSampleHerd() async {
    final hill = await addCamp('Hill'), valley = await addCamp('Valley');
    final one = await addGroup('1', camp: hill), two = await addGroup('2', camp: valley);
    await addCattle([
      NewAnimal(tag: '0017', colour: 'yellow', kind: 'cow', group: one),
      NewAnimal(tag: '17', colour: 'yellow', kind: 'heifer', group: one),
      NewAnimal(tag: '18', colour: 'blue', kind: 'cow', group: one),
      NewAnimal(tag: '204', colour: 'green', kind: 'bull', group: two),
    ]);
  }
}
