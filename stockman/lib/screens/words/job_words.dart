import '../../farm/jobs/brand.dart';
import '../../farm/jobs/ear_tag.dart';
import '../../farm/jobs/inspect.dart';
import '../../farm/jobs/job.dart';
import '../../farm/jobs/once.dart';
import '../../farm/jobs/pregnancy.dart';
import '../../farm/medicine.dart';
import '../../farm/record.dart';
import '../../words/words.dart';
import 'day_words.dart';

/// The name of a job on the screen and in files. A job from a newer app keeps its own name.
String jobTitle(String job) => switch (job) {
  'weigh' => tr('Weigh'),
  'ear-tag' => tr('Ear tags'),
  'condition' => tr('Condition'),
  'pregnancy' => tr('Pregnancy'),
  'inspect' => tr('Inspect'),
  'brand' => tr('Brand'),
  'castrate' => tr('Castrate'),
  'dehorn' => tr('Dehorn'),
  'deworm' => tr('Deworm'),
  'vaccinate' => tr('Vaccinate'),
  Use.treat => tr('Treat'),
  Use.dip => tr('Dip'),
  _ => job,
};

/// What a job gives: the name of its column in the table and of its line in the popup.
String jobResult(String job) => switch (job) {
  'weigh' => tr('Weight'),
  'ear-tag' => tr('Ear tag'),
  'condition' => tr('Condition'),
  'pregnancy' => tr('Pregnancy'),
  'inspect' => tr('Inspection'),
  'deworm' => tr('Dewormer'),
  'vaccinate' => tr('Vaccine'),
  'brand' || 'castrate' || 'dehorn' => jobTitle(job),
  _ => job,
};

/// The shortest name, for a column in the table of a session.
String jobColumn(String job) => switch (job) {
  'pregnancy' => tr('Pregnant'),
  'inspect' => tr('Inspect'),
  'deworm' => tr('Deworm'),
  _ => jobResult(job),
};

/// What stands in a file when a job was done and there is no number or text to show.
String jobDone(String job) => switch (job) {
  'vaccinate' || 'deworm' => tr('Given'),
  'castrate' => tr('Castrated'),
  'dehorn' => tr('Dehorned'),
  _ => tr('Done'),
};

/// What a [OnceJob] did, inside a sentence: 0017 is branded KB3.
String onceWords(Job job, Mark? mark) => switch (job) {
  Brand() when mark != null =>
    mark.tattoo ? tr('tattooed {text}', {'text': mark.text}) : tr('branded {text}', {'text': mark.text}),
  Brand() => tr('branded'),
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
  Brand() => tr('Has {mark}', {'mark': Mark.fromData(data!).text}),
  OnceJob() => tr('{done} already', {'done': jobDone(job.id)}),
  _ => null,
};

/// Everything that was picked for a job, such as "Pregnant, due Jun 2027" or "Check again, hoof, limps".
String pickedWords(String job, Data picked) => [
  ?picked[Brand.mark] as String?,
  if (picked[Brand.tattoo] == true) tr('tattoo'),
  if (picked['state'] case final state?) choiceWords(job, state),
  if (picked[Pregnancy.due] case final String month) tr('due {month}', {'month': monthWords(month)}),
  if (picked[Inspect.part] case final String part) choiceWords(job, part).toLowerCase(),
  ?picked[Inspect.note],
].join(', ');

/// One thing to pick, as it stands on its button.
String choiceWords(String job, Object choice) => switch (choice) {
  CheckEarTag.readable => tr('Readable'),
  CheckEarTag.damaged => tr('Damaged'),
  CheckEarTag.missing => tr('Missing'),
  Pregnancy.pregnant => tr('Pregnant'),
  Pregnancy.notPregnant => tr('Not pregnant'),
  Pregnancy.unsure => tr('Unsure'),
  Inspect.ok => tr('OK'),
  Inspect.checkAgain => tr('Check again'),
  'hoof' => tr('Hoof'),
  'eye' => tr('Eye'),
  'udder' => tr('Udder'),
  'other' => tr('Other'),
  _ => '$choice',
};

/// What was recorded, inside a sentence that doesn't name the job, such as "312 kg", "condition 2" or
/// "pregnant, due Jun 2027".
String resultInside(Job job, Data data) => switch ((job.id, resultWords(job, data))) {
  ('castrate' || 'dehorn', _) => jobDone(job.id).toLowerCase(),
  ('brand', _) => onceWords(job, Mark.fromData(data)),
  (_, null) => tr('{job} given', {'job': jobInside(job.id)}),
  ('ear-tag' || 'condition' || 'inspect', final words?) => '${jobInside(job.id)} ${_small(words)}',
  ('pregnancy', final words?) => data['state'] == Pregnancy.unsure ? tr('pregnancy unsure') : _small(words),
  (_, final words?) => words,
};

/// OK stays OK.
String _small(String words) => words.startsWith(tr('OK')) ? words : small(words);

/// The shortest words for the table of a session, and whether they ask to look again.
(String, bool)? cellWords(Job job, Data data) => switch (data['state'] ?? data[Brand.mark]) {
  final String mark when job is Brand => (mark, false),
  CheckEarTag.damaged || CheckEarTag.missing => (choiceWords(job.id, data['state']!), true),
  Pregnancy.pregnant => (tr('Yes'), false),
  Pregnancy.notPregnant => (tr('No'), false),
  Pregnancy.unsure => (tr('Unsure'), true),
  Inspect.checkAgain => (tr('Check'), true),
  _ => switch (resultShort(job, data)) {
    null => null,
    final words => (words, false),
  },
};

/// What a job is called inside a sentence, such as "Skip pregnancy check for 0017".
String jobInside(String job) => switch (job) {
  'pregnancy' => tr('pregnancy check'),
  'brand' => tr('branding'),
  'castrate' => tr('castrating'),
  'dehorn' => tr('dehorning'),
  _ => jobResult(job).toLowerCase(),
};

/// 285 for a whole number and 348.5 for one with a part.
String numberWords(num number) => number == number.round() ? '${number.round()}' : '$number';

/// A dose is saved in thousandths of a ml, so 2500 is 2.5 ml.
String mlWords(int thousandths) => '${numberWords(thousandths / 1000)} ml';

/// The dose as it stands on the label. Empty when nobody copied it.
String doseWords(Label label) => switch ((label.dose, label.perKg)) {
  (null, _) => '',
  (final dose?, null) => tr('{ml} each', {'ml': mlWords(dose)}),
  (final dose?, final kg?) => tr('{ml} for every {kg} kg', {'ml': mlWords(dose), 'kg': kg}),
};

String monthsWords(int months) => months == 1 ? tr('1 month') : tr('{months} months', {'months': months});

String slaughterWords(int days) =>
    days == 1 ? tr('1 day no slaughter') : tr('{days} days no slaughter', {'days': days});

/// What the label says in one line: 2 ml each, from 3 months, 21 days no slaughter.
String labelWords(Label label) => [
  if (label.dose != null) doseWords(label),
  if (label.youngest != null) tr('from {months}', {'months': monthsWords(label.youngest!)}),
  if (label.noSlaughter > 0) slaughterWords(label.noSlaughter),
].join(', ');
