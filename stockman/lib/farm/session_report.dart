import 'cattle.dart';
import 'farm.dart';
import 'groups.dart';
import 'people.dart';
import 'record.dart';
import 'sessions.dart';

/// One session summed up for paper. Excel, Word and print read only this, so they can't disagree.
class SessionReport {
  const SessionReport({
    required this.farm,
    required this.day,
    required this.groups,
    required this.people,
    required this.jobs,
    required this.rows,
    this.bottles = const [],
  });

  factory SessionReport.of(Farm farm, String sessionId) {
    final session = farm.session(sessionId)!;
    return SessionReport(
      farm: farm.all(Type.farm).map((id) => farm.now(id, What.name) as String).firstOrNull ?? '',
      day: session.day,
      groups: [for (final id in session.groups) farm.group(id)?.name ?? ''],
      people: [farm.personName(session.recorder)],
      jobs: [for (final job in session.jobs) ReportJob(job.id, unit: job.unit)],
      rows: [
        for (final id in session.animals)
          ReportRow(
            tag: farm.animal(id)?.tag ?? '',
            colour: farm.animal(id)?.colour ?? '',
            results: [
              for (final job in session.jobs)
                switch (session.result(id, job)) {
                  null => const ReportResult(Outcome.left),
                  final result => ReportResult(Outcome.done, value: job.result(result.data)),
                },
            ],
          ),
      ],
    );
  }

  final String farm;
  final Day day;
  final List<String> groups, people;
  final List<ReportJob> jobs;
  final List<ReportBottle> bottles;

  /// One for each animal, in the order of the tags.
  final List<ReportRow> rows;
}

/// One column. Its title is in `screens/words/job_words.dart`.
class ReportJob {
  const ReportJob(this.job, {this.unit});

  final String job;
  final String? unit;
}

class ReportBottle {
  const ReportBottle({required this.product, required this.batch, required this.expires});

  final String product, batch;

  /// Year and month, as on the bottle: 2027-06.
  final String expires;
}

class ReportRow {
  const ReportRow({
    required this.tag,
    required this.colour,
    required this.results,
    this.group = '',
    this.camp = '',
  });

  final String tag, colour, group, camp;

  /// One for each of [SessionReport.jobs], in the same order.
  final List<ReportResult> results;
}

class ReportResult {
  const ReportResult(this.outcome, {this.value, this.reason, this.earlier = const []});

  final Outcome outcome;

  /// A number or a text. Null when there is nothing more to say than that it was done.
  final Object? value;

  /// Why it was skipped, or why it was corrected.
  final String? reason;

  /// What stood here before a correction, the first one first.
  final List<Object?> earlier;
}

enum Outcome { done, skipped, left }
