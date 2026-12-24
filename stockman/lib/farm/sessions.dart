import 'cattle.dart';
import 'farm.dart';
import 'farm_book.dart';
import 'jobs/all_jobs.dart';
import 'jobs/job.dart';
import 'people.dart';
import 'problems.dart';
import 'record.dart';

/// Work on some groups on one day: which animals, which jobs, and what was done so far.
class Session {
  Session(Farm farm, this.id)
    : started = farm.changes(id, What.type).first.record,
      open = farm.now(id, What.open) == true,
      recorder = farm.now(id, What.recorder) as String? ?? '',
      groups = _list(farm, id, What.groups),
      animals = _list(farm, id, What.animals),
      jobs = [for (final job in _list(farm, id, What.jobs)) ?jobOf(job)] {
    for (final record in farm.history(id)) {
      if (jobOf(record.kind) == null || record.corrects != null) continue;
      _results[(record.about.single, record.kind)] = Result(farm, record);
    }
  }

  final String id;
  final Record started;
  final bool open;

  /// The only person who records in this session now.
  final String recorder;
  final List<String> groups, animals;
  final List<Job> jobs;
  final _results = <(String animal, String job), Result>{};

  Day get day => started.on;

  /// Null while this job is still to do for this animal.
  Result? result(String animal, Job job) => switch (_results[(animal, job.id)]) {
    final result? when !result.takenBack => result,
    _ => null,
  };

  /// How many animals still have this job to do.
  int left(Job job) => animals.where((animal) => result(animal, job) == null).length;

  /// Lists only grow: an animal can be added to an open session, never dropped.
  static List<String> _list(Farm farm, String id, String what) => [
    ...{for (final standing in farm.changes(id, what)) ...(standing.to as List).cast<String>()},
  ];
}

/// What was recorded for one animal and one job, with its corrections.
class Result {
  Result(Farm farm, Record record)
    : latest = farm.latest(record),
      earlier = [record, ...farm.corrections(record)]..removeLast();

  /// The record that counts now.
  final Record latest;

  /// What it said before, the first one first.
  final List<Record> earlier;

  bool get takenBack => latest.corrects != null && latest.data.isEmpty;

  Job get job => jobOf(latest.kind)!;
  Data get data => job.read(latest.v, latest.data);
}

extension Sessions on Farm {
  /// The newest session first.
  List<Session> get sessions =>
      worked('sessions', () => [for (final id in all(Type.session)) Session(this, id)].reversed.toList());

  Session? session(String id) => sessions.where((session) => session.id == id).firstOrNull;
}

extension SessionActions on FarmBook {
  /// Gives the ID of the new session. Its cattle are those in the groups at this moment.
  Future<String> startSession({required List<String> groups, required List<Job> jobs}) async {
    final record = await save(Act.recordWork, (farm) {
      final id = newId();
      final animals = [
        for (final animal in farm.cattle)
          if (groups.contains(animal.group)) animal.id,
      ];
      if (animals.isEmpty || jobs.isEmpty) throw FarmProblem.empty;
      return Entry(
        'session-started',
        session: id,
        changes: [
          Change(id, What.type, Type.session),
          Change(id, What.groups, groups),
          Change(id, What.animals, animals),
          Change(id, What.jobs, [for (final job in jobs) job.id]),
          Change(id, What.open, true),
          Change(id, What.recorder, me.person),
        ],
      );
    });
    return record.session!;
  }

  /// Records one job for one animal. A second time for the same animal needs a correction instead.
  Future<void> record(String session, String animal, Job job, Data data) => save(Act.recordWork, (farm) {
    final now = farm.session(session);
    if (now == null || !now.animals.contains(animal)) throw FarmProblem.gone;
    if (!now.open || now.recorder != me.person) throw FarmProblem.notYours;
    if (now.result(animal, job) != null) throw FarmProblem.alreadyDone;
    return Entry(
      job.id,
      v: job.v,
      about: [animal],
      session: session,
      data: data,
      changes: job.changes(animal, data),
    );
  });
}
