import '../../farm/farm.dart';
import '../../farm/jobs/all_jobs.dart';
import '../../farm/jobs/job.dart';
import '../../farm/record.dart';
import '../../farm/sessions.dart';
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
    null => 'Tick removed',
    final from when to == null => '$from removed',
    final from => 'Was $from',
  };

  /// For a list: 448 kg to 438 kg, or Vaccine not given.
  String get words => switch (from) {
    null => '${jobResult(job.id)} not given',
    final from when to == null => '$from removed',
    final from => '$from to $to',
  };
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
