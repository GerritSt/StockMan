import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/checks.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/people.dart';
import '../../farm/questions.dart';
import '../../farm/record.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../together/question_cards.dart';
import '../words/animal_words.dart';
import '../words/day_words.dart';
import '../words/group_words.dart';
import 'animal_history.dart';

/// One animal with its history, as a popup over the page.
Future<void> openAnimal(BuildContext context, String animalId) {
  final seen = FarmScope.of(context).seen;
  seen.value = {...seen.value, animalId};
  return showPopupWithPad(context, builder: (_) => _AnimalCard(animalId));
}

class _AnimalCard extends StatelessWidget {
  const _AnimalCard(this.animalId);

  final String animalId;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm, today = scope.book.today;
    final animal = farm.animal(animalId);
    // Another phone may have taken back that it was added, while this card is open.
    if (animal == null) return const SizedBox.shrink();
    final group = animal.group == null ? null : farm.group(animal.group!);
    return Popup(
      top: AnimalTop(
        tag: animal.tag,
        colour: animal.colour,
        title: animalWords(animal.kind, animal.breed?.name ?? ''),
        lines: [
          Wrap(
            spacing: 8,
            children: [
              Text(group == null ? 'No group yet' : groupTitle(group.name), style: Look.small),
              if (group != null) CampName(farm.campName(group.camp)),
            ],
          ),
          for (final check in checkTag(farm, animal.tag))
            Text(
              '${animal.tag}, not ${(check.facts['tags'] as List).join(' or ')}',
              style: Look.small.copyWith(color: Look.warning, fontWeight: FontWeight.w700),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final notice in animalNotices(farm, animal, today))
            _NoticeLine(
              notice,
              button: animal.tag.isEmpty && notice == noTagYet && scope.can(Act.changeHerd)
                  ? OutlinedButton(
                      onPressed: () => openFirstTag(context, animal.id),
                      child: const Text('First tag'),
                    )
                  : null,
            ),
          _Line(
            child: Text.rich(
              TextSpan(
                text: 'Breed  ',
                style: Look.plain.copyWith(color: Look.quiet),
                children: [
                  TextSpan(
                    text: animal.breed == null ? 'Not known' : breedWords(animal.breed!),
                    style: Look.strong,
                  ),
                ],
              ),
            ),
          ),
          for (final event in historyOf(farm, animal.id, today).reversed) _EventLine(event),
        ],
      ),
    );
  }
}

const noTagYet = 'No tag yet';

/// What to look at before anything is done with this animal. The herd list shows the same.
List<String> animalNotices(Farm farm, Animal animal, Day today) => [
  if (animal.tag.isEmpty) noTagYet,
  if (farm.isInQuestion(animal.id)) 'To check, two phones disagree',
  if (animal.mayNotBeSlaughtered(today))
    animal.noSlaughterUntil == today
        ? 'No slaughter today'
        : 'No slaughter until ${dayWords(animal.noSlaughterUntil!, today: today)}',
];

/// One row of the card, with a line above it.
class _Line extends StatelessWidget {
  const _Line({required this.child, this.colour});

  final Widget child;
  final Color? colour;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 48),
    alignment: Alignment.centerLeft,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: colour,
      border: const Border(top: BorderSide(color: Look.line)),
    ),
    child: child,
  );
}

class _NoticeLine extends StatelessWidget {
  const _NoticeLine(this.words, {this.button});

  final String words;
  final Widget? button;

  @override
  Widget build(BuildContext context) => _Line(
    colour: Look.warningTint,
    child: Row(
      children: [
        Expanded(
          child: Text(words, style: Look.strong.copyWith(color: Look.warning)),
        ),
        ?button,
      ],
    ),
  );
}

class _EventLine extends StatelessWidget {
  const _EventLine(this.event);

  final AnimalEvent event;

  @override
  Widget build(BuildContext context) => _Line(
    child: MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 98,
            child: Text(
              dayWords(event.on, today: FarmScope.of(context).book.today),
              style: Look.plain.copyWith(color: Look.quiet),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title, style: Look.strong),
                for (final line in event.lines) Text(line, style: Look.small),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
