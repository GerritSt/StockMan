import 'package:flutter/material.dart';

import '../../../farm/cattle.dart';
import '../../../farm/people.dart';
import '../../../words/words.dart';
import '../../farm_scope.dart';
import '../../look/choices.dart';
import '../../look/ear_tag.dart';
import '../../look/look.dart';

/// What can be recorded for one animal from its card. [check] has its button at the notice it answers.
enum AnimalJob { treat, newTag, changeGroup, remind, birth, sell, missing, death, check }

/// The jobs that have a button for this animal and this person, in their order on the card.
///
/// Birth and Sell have a page of their own, so they are left out [inSession], where the popup of the session
/// stands below the card.
List<AnimalJob> jobsFor(FarmScope scope, Animal animal, {required bool inSession}) => [
  for (final job in AnimalJob.values)
    if (switch (job) {
      AnimalJob.treat || AnimalJob.newTag || AnimalJob.remind => scope.can(Act.recordWork),
      AnimalJob.missing => scope.can(Act.recordWork) && !animal.isMissing,
      AnimalJob.birth => !inSession && scope.can(Act.recordWork) && animal.canCalve && !animal.isMissing,
      AnimalJob.sell => !inSession && scope.can(Act.changeHerd) && !animal.isMissing,
      AnimalJob.changeGroup || AnimalJob.death => scope.can(Act.changeHerd),
      AnimalJob.check => false,
    })
      job,
];

/// The buttons of the card, three beside each other.
class JobButtons extends StatelessWidget {
  const JobButtons(this.animal, {super.key, required this.inSession, required this.onPicked});

  final Animal animal;
  final bool inSession;
  final ValueChanged<AnimalJob> onPicked;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: Look.line)),
    ),
    child: BoxGrid(
      inRow: 3,
      children: [
        for (final job in jobsFor(FarmScope.of(context), animal, inSession: inSession))
          OutlinedButton(
            onPressed: () => onPicked(job),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              iconSize: 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 3,
              children: [
                SizedBox(height: 24, child: Center(child: _sign(job))),
                Text(
                  jobButtonWords(job, animal),
                  textAlign: TextAlign.center,
                  style: Look.strong.copyWith(fontSize: 15, height: 1.2),
                ),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _sign(AnimalJob job) => switch (job) {
    AnimalJob.newTag => const TagOutline(colour: Look.main, width: 23),
    AnimalJob.treat => const Icon(Icons.medical_services_outlined),
    AnimalJob.changeGroup => const Icon(Icons.swap_horiz),
    AnimalJob.remind => const Icon(Icons.flag_outlined),
    AnimalJob.birth => const Icon(Icons.add_circle_outline),
    AnimalJob.sell => const Icon(Icons.sell_outlined),
    AnimalJob.missing => const Icon(Icons.help_outline),
    AnimalJob.death => const Icon(Icons.remove_circle_outline),
    AnimalJob.check => const Icon(Icons.check),
  };
}

/// The words on the button of a job.
String jobButtonWords(AnimalJob job, Animal animal) => switch (job) {
  AnimalJob.treat => tr('Treat'),
  AnimalJob.newTag => animal.tag.isEmpty ? tr('First tag') : tr('New tag'),
  AnimalJob.changeGroup => animal.group == null ? tr('Put in a group') : tr('Change group'),
  AnimalJob.remind => tr('Remind me'),
  AnimalJob.birth => tr('Birth'),
  AnimalJob.sell => tr('Sell'),
  AnimalJob.missing => tr('Missing'),
  AnimalJob.death => tr('Death'),
  AnimalJob.check => tr('Check'),
};
