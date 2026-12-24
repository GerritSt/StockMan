import '../../farm/jobs/job.dart';
import '../../farm/record.dart';

/// The name of a job on the screen and in files. A job from a newer app keeps its own name.
String jobTitle(String job) => switch (job) {
  'weigh' => 'Weigh',
  'vaccinate' => 'Vaccinate',
  _ => job,
};

/// Above the results of a job in Word and print.
String jobColumn(String job) => switch (job) {
  'weigh' => 'Weight',
  'vaccinate' => 'Vaccine',
  _ => jobTitle(job),
};

/// What stands in a file when a job was done and there is no number or text to show.
String jobDone(String job) => job == 'vaccinate' ? 'Given' : 'Done';

/// The weight and unit of a job, without a zero behind the point: 348.5 kg or 334 kg.
String? resultWords(Job job, Data data) {
  final result = job.result(data);
  if (result == null) return null;
  return [
    result is double && result == result.roundToDouble() ? result.toInt() : result,
    ?job.unit,
  ].join(' ');
}
