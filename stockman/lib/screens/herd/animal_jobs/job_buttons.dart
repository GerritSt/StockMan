import 'package:flutter/material.dart';

import '../../../farm/cattle.dart';
import '../../../farm/people.dart';
import '../../farm_scope.dart';
import '../../look/choices.dart';
import '../../look/ear_tag.dart';
import '../../look/look.dart';

/// What can be recorded for one animal from its card. [check] has its button at the notice it answers.
enum AnimalJob { treat, newTag, changeGroup, remind, missing, death, check }

/// The jobs that have a button for this animal and this person, in their order on the card.
List<AnimalJob> jobsFor(FarmScope scope, Animal animal) => [
  for (final job in AnimalJob.values)
    if (switch (job) {
      AnimalJob.treat || AnimalJob.newTag || AnimalJob.remind => scope.can(Act.recordWork),
      AnimalJob.missing => scope.can(Act.recordWork) && !animal.isMissing,
      AnimalJob.changeGroup || AnimalJob.death => scope.can(Act.changeHerd),
      AnimalJob.check => false,
    })
      job,
];

/// The buttons of the card, three beside each other.
class JobButtons extends StatelessWidget {
  const JobButtons(this.animal, {super.key, required this.onPicked});

  final Animal animal;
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
        for (final job in jobsFor(FarmScope.of(context), animal))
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
    AnimalJob.missing => const Icon(Icons.help_outline),
    AnimalJob.death => const Icon(Icons.remove_circle_outline),
    AnimalJob.check => const Icon(Icons.check),
  };
}

/// The words on the button of a job.
String jobButtonWords(AnimalJob job, Animal animal) => switch (job) {
  AnimalJob.treat => 'Treat',
  AnimalJob.newTag => animal.tag.isEmpty ? 'First tag' : 'New tag',
  AnimalJob.changeGroup => animal.group == null ? 'Put in a group' : 'Change group',
  AnimalJob.remind => 'Remind me',
  AnimalJob.missing => 'Missing',
  AnimalJob.death => 'Death',
  AnimalJob.check => 'Check',
};
