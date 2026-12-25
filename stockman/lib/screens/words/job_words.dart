import '../../farm/jobs/brand.dart';
import '../../farm/jobs/ear_tag.dart';
import '../../farm/jobs/inspect.dart';
import '../../farm/jobs/job.dart';
import '../../farm/jobs/once.dart';
import '../../farm/jobs/pregnancy.dart';
import '../../farm/medicine.dart';
import '../../farm/record.dart';
import 'day_words.dart';

/// The name of a job on the screen and in files. A job from a newer app keeps its own name.
String jobTitle(String job) => switch (job) {
  'weigh' => 'Weigh',
  'ear-tag' => 'Ear tags',
  'condition' => 'Condition',
  'pregnancy' => 'Pregnancy',
  'inspect' => 'Inspect',
  'brand' => 'Brand',
  'castrate' => 'Castrate',
  'dehorn' => 'Dehorn',
  'deworm' => 'Deworm',
  'vaccinate' => 'Vaccinate',
  Use.treat => 'Treat',
  Use.dip => 'Dip',
  _ => job,
};

/// What a job gives: the name of its column in the table and of its line in the popup.
String jobResult(String job) => switch (job) {
  'weigh' => 'Weight',
  'ear-tag' => 'Ear tag',
  'condition' => 'Condition',
  'pregnancy' => 'Pregnancy',
  'inspect' => 'Inspection',
  'deworm' => 'Dewormer',
  'vaccinate' => 'Vaccine',
  'brand' || 'castrate' || 'dehorn' => jobTitle(job),
  _ => job,
};

/// The shortest name, for a column in the table of a session.
String jobColumn(String job) => switch (job) {
  'pregnancy' => 'Pregnant',
  'inspect' => 'Inspect',
  'deworm' => 'Deworm',
  _ => jobResult(job),
};

/// What stands in a file when a job was done and there is no number or text to show.
String jobDone(String job) => switch (job) {
  'vaccinate' || 'deworm' => 'Given',
  'castrate' => 'Castrated',
  'dehorn' => 'Dehorned',
  _ => 'Done',
};

/// What a [OnceJob] did, inside a sentence: 0017 is branded KB3.
String onceWords(Job job, Mark? mark) => switch (job) {
  Brand() when mark != null => mark.tattoo ? 'tattooed ${mark.text}' : 'branded ${mark.text}',
  Brand() => 'branded',
  _ => jobDone(job.id).toLowerCase(),
};

/// What was recorded, such as 348.5 kg. Null when there is no more to say than that it was done.
String? resultWords(Job job, Data data) => switch (resultShort(job, data)) {
  null => null,
  final words => [words, ?job.unit].join(' '),
};

/// The same without its unit, for a column.
String? resultShort(Job job, Data data) => switch (job.result(data)) {
  final num number => numberWords(number),
  final Data picked => pickedWords(job.id, picked),
  _ => null,
};

/// What an animal had done to it before this session: Has KB3, or Dehorned already. Null when it had not, or
/// when it can be done again.
String? doneBefore(Job job, Data? data) => switch (job) {
  OnceJob() when data == null => null,
  Brand() => 'Has ${Mark.fromData(data!).text}',
  OnceJob() => '${jobDone(job.id)} already',
  _ => null,
};

/// Everything that was picked for a job, such as "Pregnant, due Jun 2027" or "Check again, hoof, limps".
String pickedWords(String job, Data picked) => [
  ?picked[Brand.mark] as String?,
  if (picked[Brand.tattoo] == true) 'tattoo',
  if (picked['state'] case final state?) choiceWords(job, state),
  if (picked[Pregnancy.due] case final String month) 'due ${monthWords(month)}',
  if (picked[Inspect.part] case final String part) choiceWords(job, part).toLowerCase(),
  ?picked[Inspect.note],
].join(', ');

/// One thing to pick, as it stands on its button.
String choiceWords(String job, Object choice) => switch (choice) {
  CheckEarTag.readable => 'Readable',
  CheckEarTag.damaged => 'Damaged',
  CheckEarTag.missing => 'Missing',
  Pregnancy.pregnant => 'Pregnant',
  Pregnancy.notPregnant => 'Not pregnant',
  Pregnancy.unsure => 'Unsure',
  Inspect.ok => 'OK',
  Inspect.checkAgain => 'Check again',
  'hoof' => 'Hoof',
  'eye' => 'Eye',
  'udder' => 'Udder',
  'other' => 'Other',
  _ => '$choice',
};

/// What was recorded, inside a sentence that doesn't name the job, such as "312 kg", "condition 2" or
/// "pregnant, due Jun 2027".
String resultInside(Job job, Data data) => switch ((job.id, resultWords(job, data))) {
  ('castrate' || 'dehorn', _) => jobDone(job.id).toLowerCase(),
  ('brand', _) => onceWords(job, Mark.fromData(data)),
  (_, null) => '${jobInside(job.id)} given',
  ('ear-tag' || 'condition' || 'inspect', final words?) => '${jobInside(job.id)} ${_small(words)}',
  ('pregnancy', final words?) => data['state'] == Pregnancy.unsure ? 'pregnancy unsure' : _small(words),
  (_, final words?) => words,
};

/// OK stays OK.
String _small(String words) => words.startsWith('OK') ? words : words[0].toLowerCase() + words.substring(1);

/// The shortest words for the table of a session, and whether they ask to look again.
(String, bool)? cellWords(Job job, Data data) => switch (data['state'] ?? data[Brand.mark]) {
  final String mark when job is Brand => (mark, false),
  CheckEarTag.damaged || CheckEarTag.missing => (choiceWords(job.id, data['state']!), true),
  Pregnancy.pregnant => ('Yes', false),
  Pregnancy.notPregnant => ('No', false),
  Pregnancy.unsure => ('Unsure', true),
  Inspect.checkAgain => ('Check', true),
  _ => switch (resultShort(job, data)) {
    null => null,
    final words => (words, false),
  },
};

/// What a job is called inside a sentence, such as "Skip pregnancy check for 0017".
String jobInside(String job) => switch (job) {
  'pregnancy' => 'pregnancy check',
  'brand' => 'branding',
  'castrate' => 'castrating',
  'dehorn' => 'dehorning',
  _ => jobResult(job).toLowerCase(),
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
