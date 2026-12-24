import '../../farm/jobs/job.dart';
import '../../farm/medicine.dart';
import '../../farm/record.dart';

/// The name of a job on the screen and in files. A job from a newer app keeps its own name.
String jobTitle(String job) => switch (job) {
  'weigh' => 'Weigh',
  'vaccinate' => 'Vaccinate',
  _ => job,
};

/// What a job gives: the name of its column in the table and of its line in the popup.
String jobResult(String job) => switch (job) {
  'weigh' => 'Weight',
  'vaccinate' => 'Vaccine',
  _ => job,
};

/// What stands in a file when a job was done and there is no number or text to show.
String jobDone(String job) => job == 'vaccinate' ? 'Given' : 'Done';

/// What was recorded, such as 348.5 kg. Null when there is no more to say than that it was done.
String? resultWords(Job job, Data data) => switch (resultShort(job, data)) {
  null => null,
  final words => [words, ?job.unit].join(' '),
};

/// The same without its unit, for a column.
String? resultShort(Job job, Data data) => switch (job.result(data)) {
  final num number => numberWords(number),
  final value => value?.toString(),
};

/// 285 for a whole number and 348.5 for one with a part.
String numberWords(num number) => number == number.round() ? '${number.round()}' : '$number';

/// A dose is saved in thousandths of a ml, so 2500 is 2.5 ml.
String mlWords(int thousandths) => '${numberWords(thousandths / 1000)} ml';

/// The dose as it stands on the label. Empty when nobody copied it.
String doseWords(Label label) => switch ((label.dose, label.perKg)) {
  (null, _) => '',
  (final dose?, null) => '${mlWords(dose)} each',
  (final dose?, final kg?) => '${mlWords(dose)} for every $kg kg',
};

String monthsWords(int months) => months == 1 ? '1 month' : '$months months';

String slaughterWords(int days) => '${days == 1 ? '1 day' : '$days days'} no slaughter';

/// What the label says in one line: 2 ml each, from 3 months, 21 days no slaughter.
String labelWords(Label label) => [
  if (label.dose != null) doseWords(label),
  if (label.youngest != null) 'from ${monthsWords(label.youngest!)}',
  if (label.noSlaughter > 0) slaughterWords(label.noSlaughter),
].join(', ');
