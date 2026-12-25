import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/farm_book.dart';
import '../../farm/jobs/job.dart';
import '../../farm/jobs/once.dart';
import '../../farm/sessions.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/look.dart';
import '../words/animal_words.dart';
import '../words/day_words.dart';
import '../words/job_words.dart';
import 'changed_results.dart';
import 'job_choices.dart';
import 'job_line.dart';
import 'signs.dart';

/// Where one job of an animal stands: done, skipped or still to do. What it said before stays below it.
class JobState extends StatelessWidget {
  const JobState(
    this.session,
    this.animal,
    this.job, {
    super.key,
    this.typed = '',
    this.again = false,
    required this.onDo,
    required this.onSkip,
    required this.onChange,
  });

  final Session session;
  final Animal animal;
  final Job job;

  /// A weight that is typed and not saved yet, while the number pad is away.
  final String typed;

  /// Whether it was skipped, and can be done after all.
  final bool again;

  /// Null for someone who only looks, who then can't skip or change either.
  final VoidCallback? onDo;
  final VoidCallback onSkip, onChange;

  @override
  Widget build(BuildContext context) {
    final book = FarmScope.of(context).book, name = jobResult(job.id), weight = job.partFor(Asks.weight);
    final result = session.result(animal.id, job), skip = session.skip(animal.id, job);
    final changes = [
      for (final change in changedIn(book.farm, session))
        if (change.animal == animal.id && change.job == job) '${change.was}: ${said(change.reason)}',
    ];
    if (result != null) {
      return JobLine(
        name,
        child: Outcome(
          sign: const DoneSign(),
          title: resultWords(job, result.data) ?? jobDone(job.id),
          lines: [
            if (weight != null && changes.isEmpty)
              sinceLast(book, session, animal.id, job, result.data[weight] as int),
            ...changes,
          ],
          onChange: onDo == null ? null : onChange,
        ),
      );
    }
    if (skip != null && !again) {
      return JobLine(
        name,
        child: Outcome(
          sign: const SkippedSign(),
          title: tr('Skipped'),
          warns: true,
          lines: [...changes, if (skip.reason case final reason?) said(reason)],
          onChange: onDo,
        ),
      );
    }
    return JobLine(
      name,
      action: onDo == null ? null : (again ? tr('Keep') : tr('Skip')),
      onAction: onSkip,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (onDo == null)
            Text(tr('Not done'), style: Look.plain.copyWith(color: Look.quiet))
          else if (job is OnceJob)
            FilledButton(
              onPressed: onDo,
              child: Text(
                tr('{tag} is {job}', {'tag': tagWords(animal), 'job': onceWords(job, session.mark)}),
                textAlign: TextAlign.center,
              ),
            )
          else if (job.confirmed)
            _button(const TickBox(false), tr('Give to {tag}', {'tag': tagWords(animal)}))
          else
            _button(
              const Icon(Icons.add, color: Look.main),
              typed.isEmpty
                  ? tr('Add {job}', {'job': jobInside(job.id)})
                  : tr('{typed} {unit}, not saved', {'typed': typed, 'unit': job.unit}),
            ),
          for (final change in changes) Text(change, style: Look.small.copyWith(fontSize: 14)),
        ],
      ),
    );
  }

  Widget _button(Widget sign, String words) => OutlinedButton(
    onPressed: onDo,
    style: OutlinedButton.styleFrom(
      foregroundColor: Look.text,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 12),
    ),
    child: Row(
      children: [
        sign,
        const SizedBox(width: 10),
        Expanded(child: Text(words)),
      ],
    ),
  );
}

/// The last weight from before this session, or what was gained since when there are [grams] now.
String sinceLast(FarmBook book, Session session, String animal, Job job, int? grams) {
  final last = book.farm
      .results(animal, job)
      .where((one) => one.latest.session != session.id && !one.latest.on.isAfter(session.day))
      .lastOrNull;
  if (last == null) return tr('First {job}', {'job': jobInside(job.id)});
  final today = book.today, on = last.latest.on, words = dayWords(on, today: today);
  final near = on.daysUntil(today) < 2, day = near ? words.toLowerCase() : words;
  if (grams == null) return '${resultWords(job, last.data)} ${near ? day : tr('on {day}', {'day': day})}';
  final gain = grams - (last.data[job.partFor(Asks.weight)] as int);
  return tr('{sign}{number} {unit} since {day}', {
    'sign': gain < 0 ? '−' : '+',
    'number': numberWords(gain.abs() / 1000),
    'unit': job.unit,
    'day': day,
  });
}
