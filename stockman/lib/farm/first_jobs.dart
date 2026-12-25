import 'farm.dart';
import 'farm_book.dart';
import 'groups.dart';
import 'jobs/vaccinate.dart';
import 'jobs/weigh.dart';
import 'people.dart';
import 'record.dart';
import 'sessions.dart';

/// The three small jobs for someone who tries the sample farm, and the question that comes after them.
enum FirstJob { find0017, weighAndVaccinate, correctAndFinish, tellUs }

/// Those that are still to do. Each one goes when it was done. None on a farmer's own farm.
///
/// Finding an animal is not written in the farm record. So [found] says whether it was looked at since the
/// app was opened. Whoever went on to the next job has seen enough of it.
///
/// [person] is asked what they think once, when all three are done.
List<FirstJob> firstJobs(Farm farm, {required bool found, required String person}) {
  if (!farm.isSample) return const [];
  // Every session that comes with the sample farm has one job. So one with both is the farmer's own.
  final both = [
    for (final session in farm.sessions)
      if (session.jobs.contains(const Weigh()) && session.jobs.contains(const Vaccinate())) session,
  ];
  final recorded = both.any(
    (session) =>
        session.animals.any((animal) => session.jobs.every((job) => session.result(animal, job) != null)),
  );
  final corrected = both.any(
    (session) =>
        !session.open &&
        session.animals.any((animal) => session.result(animal, const Weigh())?.earlier.isNotEmpty ?? false),
  );
  final toDo = [
    if (!found && !recorded) FirstJob.find0017,
    if (!recorded) FirstJob.weighAndVaccinate,
    if (!corrected) FirstJob.correctAndFinish,
  ];
  if (toDo.isNotEmpty) return toDo;
  final asked = farm.records.any((record) => record.kind == _asked && record.person == person);
  return [if (!asked) FirstJob.tellUs];
}

const _asked = 'feedback-asked';

extension FirstJobActions on FarmBook {
  /// This person opened the question what they think, so it does not come back. It is written down, because
  /// otherwise it would return each time the app opens.
  Future<void> askedWhatYouThink() => save(Act.recordWork, (_) => const Entry(_asked));
}

extension GroupToTry on Farm {
  /// Group 2 of the sample farm, also after someone gave it another name.
  Group? get groupToTry => groups.where((group) => changes(group.id, What.name).first.to == '2').firstOrNull;
}
