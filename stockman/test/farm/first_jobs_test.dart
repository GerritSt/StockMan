import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/first_jobs.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/dose.dart';
import 'package:stockman/farm/jobs/vaccinate.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/sample_farm.dart';
import 'package:stockman/farm/sessions.dart';

import '../stand_ins.dart';

void main() {
  const weigh = Weigh(), vaccinate = Vaccinate();
  const all = [FirstJob.find0017, FirstJob.weighAndVaccinate, FirstJob.correctAndFinish];

  Future<FarmBook> sampleFarm() async {
    final book = await openBook(MemoryStore());
    await book.startFarm(name: 'Sample Farm', personName: 'Anna', sample: true);
    await book.addSampleHerd();
    return book;
  }

  /// A session of Group 2 with both jobs.
  Future<String> startBoth(FarmBook book) {
    final product = book.farm.productsFor(vaccinate).first;
    return book.startSession(
      groups: [book.farm.groups[1].id],
      jobs: const [weigh, vaccinate],
      bottles: {
        vaccinate.id: Bottle(
          product: product.id,
          name: product.name,
          batch: '007',
          expires: '2027-06',
          label: product.label,
        ),
      },
    );
  }

  test('all three wait on a new sample farm, and none on a farm of your own', () async {
    final book = await sampleFarm();
    expect(firstJobs(book.farm, found: false, person: 'anna'), all);
    expect(firstJobs(book.farm, found: true, person: 'anna'), all.skip(1));

    final own = await openBook(MemoryStore());
    await own.startFarm(name: 'Sand River', personName: 'Anna');
    expect(firstJobs(own.farm, found: false, person: 'anna'), isEmpty);
  });

  test('each one goes when it was done, also after closing the app', () async {
    final book = await sampleFarm();
    final id = await startBoth(book), animal = book.farm.session(id)!.animals.first;

    await book.record(id, animal, weigh, {Weigh.grams: 448000});
    expect(firstJobs(book.farm, found: false, person: 'anna'), all, reason: 'the dose is still to do');
    await book.record(id, animal, vaccinate, Dose.dataOf(book.farm.session(id)!.bottle(vaccinate)!));
    expect(firstJobs(book.farm, found: false, person: 'anna'), [FirstJob.correctAndFinish]);

    await book.correct(id, animal, weigh, {Weigh.grams: 438000}, reason: 'Entered wrong');
    expect(firstJobs(book.farm, found: false, person: 'anna'), [
      FirstJob.correctAndFinish,
    ], reason: 'not finished yet');
    await book.finishSession(id, reason: 'Only trying it out');
    expect(firstJobs(book.farm, found: false, person: 'anna'), [FirstJob.tellUs]);

    await book.askedWhatYouThink();
    expect(firstJobs(book.farm, found: false, person: 'anna'), isEmpty);
    expect(firstJobs(book.farm, found: false, person: 'ben'), [
      FirstJob.tellUs,
    ], reason: 'everyone on a shared sample farm is asked');
  });

  test('a session that was discarded does not count', () async {
    final book = await sampleFarm();
    final id = await startBoth(book), animal = book.farm.session(id)!.animals.first;
    await book.record(id, animal, weigh, {Weigh.grams: 448000});
    await book.record(id, animal, vaccinate, Dose.dataOf(book.farm.session(id)!.bottle(vaccinate)!));
    await book.discardSession(id, reason: 'Started by mistake');
    expect(firstJobs(book.farm, found: false, person: 'anna'), all);
  });
}
