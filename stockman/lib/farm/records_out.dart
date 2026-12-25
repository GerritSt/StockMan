import 'cattle.dart';
import 'farm.dart';
import 'jobs/all_jobs.dart';
import 'jobs/dose.dart';
import 'jobs/weigh.dart';
import 'medicine.dart';
import 'record.dart';
import 'sessions.dart';

/// One weight that counts, with how much came on since the one before it. Both are whole grams.
class WeightOut {
  const WeightOut(this.record, {required this.grams, required this.gained});

  final Record record;
  final int grams;

  /// Null for the first weight of an animal.
  final int? gained;
}

/// One dose, treatment or dip that counts, for one animal.
class DoseOut {
  const DoseOut(this.record, {required this.use, required this.name, this.bottle, this.given, this.until});

  final Record record;

  /// The ID of a job, or one of [Use].
  final String use;
  final String name;

  /// Only a dose at the crush has a bottle.
  final Bottle? bottle;

  /// In thousandths of a ml, when it was filled in.
  final int? given;

  /// The last day without slaughter. Null when there is none.
  final Day? until;
}

/// Everything on the farm, for a file that the farmer takes along. What counts here is what the pages show.
extension RecordsOut on Farm {
  /// The herd and everything that was sold or died, in the order of the tags.
  List<Animal> get everyAnimal => [...cattle, ...gone]..sort((a, b) => compareTags(a.tag, b.tag));

  /// The weights of one animal, the last day first.
  List<WeightOut> weightsOut(String animal) {
    final all = _byDay(results(animal, const Weigh()), (one) => one.latest.on);
    final weights = <WeightOut>[];
    int? before;
    for (final result in all) {
      final grams = result.data[Weigh.grams]! as int;
      weights.add(WeightOut(result.latest, grams: grams, gained: before == null ? null : grams - before));
      before = grams;
    }
    return weights.reversed.toList();
  }

  /// The medicine that one animal had, the last day first.
  List<DoseOut> dosesOut(String animal) {
    final own = {animal, ...twins(animal)}, doses = <DoseOut>[];
    for (final job in allJobs.whereType<Dose>()) {
      for (final result in results(animal, job)) {
        final bottle = Dose.bottleOf(result.data), days = bottle.label.noSlaughter;
        doses.add(
          DoseOut(
            result.latest,
            use: job.id,
            name: bottle.name,
            bottle: bottle,
            given: result.data[Dose.given] as int?,
            until: days == 0 ? null : result.latest.on.plus(days),
          ),
        );
      }
    }
    for (final first in history(animal)) {
      if (!isMedicine(first) || first.corrects != null || wasTakenBack(first)) continue;
      final record = latest(first);
      if (!record.about.any(own.contains)) continue;
      final days = record.data['noSlaughter'] as int? ?? 0;
      doses.add(
        DoseOut(
          record,
          use: record.kind == 'dipped' ? Use.dip : Use.treat,
          name: record.data['name']! as String,
          given: record.data['given'] as int?,
          until: days == 0 ? null : record.on.plus(days),
        ),
      );
    }
    return _byDay(doses, (one) => one.record.on).reversed.toList();
  }

  /// Whether medicine was given outside a session: a treatment, a dip or a visit of the vet.
  bool isMedicine(Record record) =>
      const {'treated', 'dipped', 'vet-visited'}.contains(record.kind) && record.data['name'] != null;

  /// Of the same day, the one that was saved first stays first.
  static List<T> _byDay<T>(List<T> all, Day Function(T one) on) {
    final order = all.indexed.toList()
      ..sort((a, b) {
        final byDay = on(a.$2).text.compareTo(on(b.$2).text);
        return byDay != 0 ? byDay : a.$1.compareTo(b.$1);
      });
    return [for (final (_, one) in order) one];
  }
}
