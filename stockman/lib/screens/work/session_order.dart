import '../../farm/jobs/job.dart';
import '../../farm/record.dart';
import '../../farm/sessions.dart';
import 'job_choices.dart';

/// How the table of a session is sorted: by tag, or by what was recorded for one job.
class SessionOrder {
  const SessionOrder({this.job, this.down = false});

  /// Null for the order of the tags.
  final Job? job;
  final bool down;

  /// A tap on a heading sorts by it, a second tap turns that around, and a third lets go. Doses have no
  /// order among each other, so there the second tap lets go.
  SessionOrder tapped(Job? on) {
    if (on != job) return SessionOrder(job: on);
    if (on == null) return SessionOrder(down: !down);
    return down || on.confirmed ? const SessionOrder() : SessionOrder(job: on, down: true);
  }

  /// The IDs of the cattle in this order. With [onlyToDo] those with work left: for the chosen job, or for
  /// any.
  List<String> of(Session session, {bool onlyToDo = false}) {
    final animals = [
      for (final animal in session.animals)
        if (!onlyToDo || isToDo(session, animal)) animal,
    ];
    final job = this.job;
    if (job == null) return down ? animals.reversed.toList() : animals;
    // The place keeps animals with the same result in the order of their tags.
    final sorted =
        [for (final (place, animal) in animals.indexed) (_value(session, animal, job), place, animal)]
          ..sort((a, b) {
            if (a.$1 != b.$1) {
              if (a.$1 == null) return 1;
              if (b.$1 == null) return -1;
              // What is not done or was skipped stays at the top, whichever way the results go.
              final turned = down && a.$1! >= 0 && b.$1! >= 0;
              return turned ? b.$1!.compareTo(a.$1!) : a.$1!.compareTo(b.$1!);
            }
            return a.$2.compareTo(b.$2);
          });
    return [for (final (_, _, animal) in sorted) animal];
  }

  bool isToDo(Session session, String animal) =>
      job == null ? session.jobs.any((job) => session.toDo(animal, job)) : session.toDo(animal, job!);

  /// Not done comes first, then skipped, then the results. What needs a look, such as a missing ear tag,
  /// comes before what is fine. Null when the job is not for this animal.
  static num? _value(Session session, String animal, Job job) {
    if (!session.isFor(animal, job)) return null;
    final result = session.result(animal, job);
    if (result == null) return session.skip(animal, job) == null ? -2 : -1;
    final Data data = result.data;
    if (job.result(data) case final num number) return number;
    if (!job.isPicked) return 0;
    final choices = job.parts.first.choices;
    return choices.length - choices.indexOf(data[job.parts.first.name]!);
  }
}
