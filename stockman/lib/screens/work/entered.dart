import 'package:flutter/foundation.dart';

import '../../farm/jobs/job.dart';
import '../../farm/jobs/weigh.dart';
import '../../farm/record.dart';
import '../../farm/sessions.dart';
import '../../words/words.dart';
import '../words/job_words.dart';
import 'job_choices.dart';

/// What the farmer typed and picked for one animal, and did not save yet.
class Entered {
  Entered(this._session, this.animal);

  /// The session as it is now. It changes with every save.
  final Session Function() _session;
  final String animal;

  /// The weight on the number pad.
  final typed = ValueNotifier('');
  final _picked = <Job, Data>{};

  Data picked(Job job) => _picked[job] ?? const {};
  void pick(Job job, Data data) => _picked[job] = data;

  /// Lets go of what was entered for this job.
  void forget(Job job) {
    _picked.remove(job);
    if (job == weightJob) typed.value = '';
  }

  /// The job that the number pad types for. Null when this session has none.
  Job? get weightJob => _session().jobs.where((job) => job.partFor(Asks.weight) != null).firstOrNull;

  int? get grams => Weigh.gramsFrom(typed.value);
  int? get savedGrams => _saved(weightJob)?[weightJob!.partFor(Asks.weight)] as int?;

  bool wasSaved(Job job) => _saved(job) != null;
  Data? _saved(Job? job) => job == null ? null : _session().result(animal, job)?.data;

  /// Everything that is different from what was saved, in the order of the jobs.
  Map<Job, Data> get unsaved => {
    for (final job in _session().jobs)
      if (job == weightJob)
        if (grams case final grams? when grams != savedGrams)
          job: {job.partFor(Asks.weight)!: grams}
        else
          ...const {}
      else if (_picked[job] case final data? when data.isNotEmpty && !mapEquals(data, _saved(job)))
        job: data,
  };

  /// Also when a weight is only half typed.
  bool get isEmpty => unsaved.isEmpty && (typed.value.isEmpty || grams != null);

  /// Something was picked that asks for more, such as where to check again.
  bool get misses => unsaved.entries.any((one) => !one.key.isComplete(one.value));

  /// All of it in one line, such as "312 kg, condition 2".
  String get words => wordsOf(unsaved);

  static String wordsOf(Map<Job, Data> entered) =>
      [for (final MapEntry(key: job, value: data) in entered.entries) resultInside(job, data)].join(', ');

  /// The weight alone, because it is what is read from the scale. Otherwise the one check, or how many.
  String sum(Map<Job, Data> all) => switch (all[weightJob]) {
    final weight? => resultInside(weightJob!, weight),
    _ when all.length > 1 => tr('{n} checks', {'n': all.length}),
    _ => wordsOf(all),
  };
}
