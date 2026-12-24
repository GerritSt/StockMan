import 'package:flutter/material.dart';

import '../../farm/farm.dart';
import '../../farm/list/list_animal.dart';
import '../../farm/list/loads.dart';
import '../../farm/record.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../words/list_words.dart';

/// What the farmer's own list said about an animal: when it was born, its mother, and what stood in columns
/// of the farmer's own. Nothing when the list said nothing.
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

/// Each with its name, such as Mother and 0042.
List<(String, String)> factsOf(Farm farm, String animal) {
  final born = farm.now(animal, What.born) as String?, details = {...farm.detailsOf(animal)};
  final year = details.remove(Kept.born), unknown = details.remove(Kept.mother);
  return [
    if (born != null) ('Born', bornWords(Day(born))) else if (year != null) ('Born', year),
    if (motherWords(farm, animal) ?? unknown case final mother?) ('Mother', mother),
    for (final MapEntry(key: name, :value) in details.entries) (name, value),
  ];
}
