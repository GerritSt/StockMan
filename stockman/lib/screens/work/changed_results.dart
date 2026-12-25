import '../../farm/farm.dart';
import '../../farm/jobs/all_jobs.dart';
import '../../farm/jobs/job.dart';
import '../../farm/jobs/once.dart';
import '../../farm/record.dart';
import '../../farm/sessions.dart';
import '../../words/words.dart';
import '../words/job_words.dart';

/// Something in a session that was corrected or taken back, with the reason.
class ChangedResult {
  const ChangedResult._(this.animal, this.job, this.from, this.to, this.reason);

  /// The ID of the animal.
  final String animal;
  final Job job;

  /// What it was. Null when there is no more to say than that it was done, such as a dose.
  final String? from;

  /// What it became. Null when it was taken back.
  final String? to;
  final String reason;

  /// For the line of the animal itself: Was 448 kg, or Tick removed.
  String get was => switch (from) {
    _ when job is OnceJob && to == null => tr('Not {job}', {'job': onceWords(job, null)}),
    null => tr('Tick removed'),
    final from when to == null => tr('{from} removed', {'from': from}),
    final from => tr('Was {from}', {'from': from}),
  };

  /// For a list: 448 kg to 438 kg, Condition: 4 to 3, or Vaccine not given.
  String get words {
    final name = job.unit == null ? '${jobResult(job.id)}: ' : '';
    return switch (from) {
      _ when job is OnceJob && to == null => tr('Not {job}', {'job': onceWords(job, null)}),
      null => tr('{job} not given', {'job': jobResult(job.id)}),
      final from when to == null => tr('{name}{from} removed', {'name': name, 'from': from}),
      final from => tr('{name}{from} to {to}', {'name': name, 'from': from, 'to': to}),
    };
  }
}

/// Everything that was changed in a session, the first change first. A result can be changed more than
/// once, and then each change is here.
List<ChangedResult> changedIn(Farm farm, Session session) {
  final records = {for (final record in farm.history(session.id)) record.id: record};
  String? words(Job job, Record record) =>
      record.data.isEmpty ? null : resultWords(job, job.read(record.v, record.data));
  return [
    for (final record in records.values)
      if ((jobOf(record.kind), records[record.corrects]) case (final job?, final before?))
        // A value that comes back after it was taken back has nothing to compare with.
        if (before.data.isNotEmpty)
          ChangedResult._(
            record.about.single,
            job,
            words(job, before),
            words(job, record),
            record.reason ?? '',
          ),
  ];
}
