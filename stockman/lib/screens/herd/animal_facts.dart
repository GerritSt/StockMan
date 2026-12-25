import 'package:flutter/material.dart';

import '../../farm/farm.dart';
import '../../farm/list/list_animal.dart';
import '../../farm/list/loads.dart';
import '../farm_scope.dart';
import '../look/look.dart';

/// What stood about an animal in columns of the farmer's own list. Nothing when the list said nothing.
class AnimalFacts extends StatelessWidget {
  const AnimalFacts(this.animal, {super.key});

  final String animal;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (name, value) in factsOf(FarmScope.of(context).farm, animal))
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Look.line)),
          ),
          child: Text.rich(
            TextSpan(
              text: '$name  ',
              style: Look.plain.copyWith(color: Look.quiet),
              children: [TextSpan(text: value, style: Look.strong)],
            ),
          ),
        ),
    ],
  );
}

/// Each with the name the farmer gave it. What has a line of its own on the card is left out.
List<(String, String)> factsOf(Farm farm, String animal) => [
  for (final MapEntry(key: name, :value) in farm.detailsOf(animal).entries)
    if (!const {Kept.born, Kept.mother, Kept.breed, Kept.kind, Kept.colour}.contains(name)) (name, value),
];
