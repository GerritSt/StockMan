import 'farm.dart';
import 'jobs/vaccinate.dart';
import 'jobs/weigh.dart';
import 'people.dart';
import 'sessions.dart';

/// The three small jobs for someone who tries the sample farm.
enum FirstJob { find0017, weighAndVaccinate, correctAndFinish }

/// Those that are still to do. Each one goes when it was done. None on a farmer's own farm.
///
/// Finding an animal is not written in the farm record. So [found] says whether it was looked at since the
/// app was opened. Whoever went on to the next job has seen enough of it.
List<FirstJob> firstJobs(Farm farm, {required bool found}) {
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
  return [
    if (!found && !recorded) FirstJob.find0017,
    if (!recorded) FirstJob.weighAndVaccinate,
    if (!corrected) FirstJob.correctAndFinish,
  ];
}
