import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/checks.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/ear_tag.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../together/camp_of.dart';
import '../words/animal_words.dart';
import '../words/group_words.dart';

/// The top of the card of an animal: its tag, what it is, where it is, and a tag that looks like it.
class CardTop extends StatelessWidget {
  const CardTop(this.animal, {super.key});

  final Animal animal;

  @override
  Widget build(BuildContext context) {
    final farm = FarmScope.of(context).farm, before = farm.oldTags(animal.id);
    final parents = [
      if (_tagOf(farm, animal.mother) case final mother?) tr('Mother {mother}', {'mother': mother}),
      if (_tagOf(farm, animal.father) case final father?) tr('father {father}', {'father': father}),
    ].join(', ');
    return AnimalTop(
      tag: animal.tag,
      colour: animal.colour,
      title: animalWords(animal.kind, animal.breed?.name ?? ''),
      lines: [
        ..._placeAndLookAlike(farm, animal),
        if (before.isNotEmpty) Text(tr('Was {before}', {'before': before.join(', ')}), style: Look.small),
        if (parents.isNotEmpty) Text(parents, style: Look.small),
      ],
    );
  }

  static String? _tagOf(Farm farm, String? parent) =>
      switch (parent == null ? null : farm.animal(parent)?.tag) {
        null || '' => null,
        final tag => tag,
      };
}

/// The same animal in a sheet, for a last look before something is saved.
class AnimalInSheet extends StatelessWidget {
  const AnimalInSheet(this.animal, {super.key});

  final Animal animal;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      EarTag(tag: animal.tag, colour: animal.colour, width: 72),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              animalWords(animal.kind, animal.breed?.name ?? ''),
              style: Look.heading.copyWith(fontSize: 18),
            ),
            ..._placeAndLookAlike(FarmScope.of(context).farm, animal),
          ],
        ),
      ),
    ],
  );
}

List<Widget> _placeAndLookAlike(Farm farm, Animal animal) {
  final group = animal.group == null ? null : farm.group(animal.group!);
  return [
    Wrap(
      spacing: 8,
      children: [
        Text(group == null ? tr('No group yet') : groupTitle(group.name), style: Look.small),
        if (group != null) CampOf(group),
      ],
    ),
    if (animal.left == null)
      for (final check in checkTag(farm, animal.tag))
        Text(
          tr('{tag}, not {others}', {
            'tag': animal.tag,
            'others': listWords((check.facts['tags'] as List).cast<String>(), last: 'or'),
          }),
          style: Look.small.copyWith(color: Look.warning, fontWeight: FontWeight.w700),
        ),
  ];
}
