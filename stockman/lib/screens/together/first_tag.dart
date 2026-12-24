import 'package:flutter/widgets.dart';

import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../herd/animal_card.dart';
import '../herd/animal_jobs/job_buttons.dart';

/// Gives a tag to an animal that lost its own to another one, on its card.
Future<void> openFirstTag(BuildContext context, String animalId) =>
    openAnimal(context, animalId, job: AnimalJob.newTag);

/// The tag that this animal had before, so that people know which one is meant. Null when it never had one.
String? lastTag(Farm farm, String animal) => farm.oldTags(animal).firstOrNull;
