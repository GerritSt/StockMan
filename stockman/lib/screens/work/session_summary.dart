import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/jobs/job.dart';
import '../../farm/sessions.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/ear_tag.dart';
import '../look/look.dart';
import '../look/word_button.dart';
import '../words/animal_words.dart';
import '../words/job_words.dart';
import 'changed_results.dart';

/// What came of a session: how many for each job, which cattle were not done, and what was changed.
/// Finishing shows it before and after, so nothing is hidden.
class SessionSummary extends StatelessWidget {
  const SessionSummary(this.session, {super.key, required this.onAnimal, this.onMore});

  final Session session;

  /// Opens an animal by its ID.
  final ValueChanged<String> onAnimal;

  /// Shows all the cattle with work left. Without it every tag stands here.
  final VoidCallback? onMore;

  /// More tags than this push the button off the screen.
  static const _most = 10;

  @override
  Widget build(BuildContext context) {
    final farm = FarmScope.of(context).farm, changed = changedIn(farm, session);
    final notDone = [
      for (final animal in session.animals)
        if (session.jobsOf(animal).any((job) => session.result(animal, job) == null)) animal,
    ];
    final shown = onMore == null ? notDone : notDone.take(_most).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final job in session.jobs)
          _Line(
            jobTitle(job.id),
            Text.rich(
              TextSpan(
                children: [
                  for (final (index, (count, words)) in _counts(job).indexed) ...[
                    if (index > 0) const TextSpan(text: ', '),
                    TextSpan(
                      text: '$count $words',
                      style: index == 0 ? null : const TextStyle(color: Look.warning),
                    ),
                  ],
                ],
              ),
              textAlign: TextAlign.end,
              style: Look.strong,
            ),
          ),
        if (notDone.isNotEmpty) ...[
          _heading(session.open ? tr('Skipped or not done') : tr('Skipped')),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final id in shown)
                if (farm.animal(id) case final animal?)
                  Semantics(
                    button: true,
                    label: tagWords(animal),
                    excludeSemantics: true,
                    child: InkWell(
                      onTap: () => onAnimal(id),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 50),
                        alignment: Alignment.center,
                        width: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3).scale(54),
                        child: EarTag(tag: animal.tag, colour: animal.colour),
                      ),
                    ),
                  ),
              if (notDone.length > shown.length)
                WordButton(tr('{n} more', {'n': notDone.length - shown.length}), onPressed: onMore),
            ],
          ),
        ],
        if (changed.isNotEmpty) ...[
          _heading(tr('Changed')),
          for (final change in changed)
            if (farm.animal(change.animal) case final animal?)
              _Line(
                tagWords(animal),
                Text('${change.words}\n${said(change.reason)}', textAlign: TextAlign.end),
              ),
        ],
      ],
    );
  }

  List<(int, String)> _counts(Job job) {
    final left = session.left(job);
    final cattle = session.animals.where((animal) => session.isFor(animal, job));
    final done = cattle.where((animal) => session.result(animal, job) != null).length;
    final skipped = cattle.length - done - left;
    return [
      (done, tr('done')),
      if (left > 0) (left, tr('not done')),
      if (skipped > 0) (skipped, tr('skipped')),
    ];
  }

  Widget _heading(String words) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 6),
    child: Text(words, style: Look.small),
  );
}

/// Something on the left, and what came of it on the right.
class _Line extends StatelessWidget {
  const _Line(this.name, this.outcome);

  final String name;
  final Widget outcome;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 42),
    padding: const EdgeInsets.symmetric(vertical: 6),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Look.line)),
    ),
    child: Row(
      children: [
        Text(name, style: Look.plain),
        const SizedBox(width: 12),
        Expanded(child: outcome),
      ],
    ),
  );
}
