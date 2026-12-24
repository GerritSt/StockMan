import 'package:flutter/material.dart';

import '../../farm/breed.dart';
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
import '../together/camp_of.dart';
import '../together/question_cards.dart';
import '../words/animal_words.dart';
import '../words/day_words.dart';
import '../words/group_words.dart';
import '../words/problem_words.dart';
import 'animal_facts.dart';
import '../work/vet/visit_sheet.dart';
import 'animal_history.dart';
import 'change_group.dart';
import 'pick_breed.dart';

/// One animal with its history, as a popup over the page.
Future<void> openAnimal(BuildContext context, String animalId) {
  final seen = FarmScope.of(context).seen;
  seen.value = {...seen.value, animalId};
  return showPopupWithPad(context, builder: (_) => _AnimalCard(animalId));
}

class _AnimalCard extends StatefulWidget {
  const _AnimalCard(this.animalId);

  final String animalId;

  @override
  State<_AnimalCard> createState() => _AnimalCardState();
}

class _AnimalCardState extends State<_AnimalCard> {
  bool _changingGroup = false;
  String? _problem;

  Future<void> _addBreed(Animal animal) async {
    final book = FarmScope.of(context).book;
    final breed = await pickBreed(
      context,
      now: animal.breed,
      title: animal.tag.isEmpty ? 'Breed' : 'Breed of ${animal.tag}',
    );
    if (breed == null) return;
    String? problem;
    try {
      await book.addBreed(animal.id, breed);
    } catch (error) {
      problem = problemWords(error);
    }
    if (mounted) setState(() => _problem = problem);
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm, today = scope.book.today;
    final animal = farm.animal(widget.animalId);
    // Another phone may have taken back that it was added, while this card is open.
    if (animal == null) return const SizedBox.shrink();
    final group = animal.group == null ? null : farm.group(animal.group!);
    final top = AnimalTop(
      tag: animal.tag,
      colour: animal.colour,
      title: animalWords(animal.kind, animal.breed?.name ?? ''),
      lines: [
        Wrap(
          spacing: 8,
          children: [
            Text(group == null ? 'No group yet' : groupTitle(group.name), style: Look.small),
            if (group != null) CampOf(group),
          ],
        ),
        for (final check in checkTag(farm, animal.tag))
          Text(
            '${animal.tag}, not ${(check.facts['tags'] as List).join(' or ')}',
            style: Look.small.copyWith(color: Look.warning, fontWeight: FontWeight.w700),
          ),
      ],
    );
    if (_changingGroup) {
      return ChangeGroup(animal, top: top, onDone: () => setState(() => _changingGroup = false));
    }
    final mayChange = scope.can(Act.changeHerd);
    return Popup(
      top: top,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_problem != null) _NoticeLine(_problem!),
          for (final notice in animalNotices(farm, animal, today))
            _NoticeLine(
              notice,
              button: switch (notice) {
                noTagYet when mayChange => OutlinedButton(
                  onPressed: () => openFirstTag(context, animal.id),
                  child: const Text('First tag'),
                ),
                _toCheck when scope.can(Act.answerQuestions) => OutlinedButton(
                  onPressed: () =>
                      openQuestion(context, farm.questions.firstWhere((one) => one.of.contains(animal.id))),
                  child: const Text('Answer'),
                ),
                _ => null,
              },
            ),
          if (mayChange)
            _GroupButton(groupButton(animal), onTap: () => setState(() => _changingGroup = true)),
          _BreedLine(
            animal.breed,
            // Once it is known it stays.
            onAdd: mayChange && (animal.breed?.isNotSure ?? true) ? () => _addBreed(animal) : null,
          ),
          AnimalFacts(animal.id),
          for (final event in historyOf(farm, animal.id, today).reversed) _EventLine(event),
        ],
      ),
    );
  }
}

const noTagYet = 'No tag yet', _toCheck = 'To check, two phones disagree';

/// What to look at before anything is done with this animal. The herd list shows the same.
List<String> animalNotices(Farm farm, Animal animal, Day today) => [
  if (animal.tag.isEmpty) noTagYet,
  if (farm.isInQuestion(animal.id)) _toCheck,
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

class _GroupButton extends StatelessWidget {
  const _GroupButton(this.words, {required this.onTap});

  final String words;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _Line(
    child: SizedBox(
      width: 104,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8)),
        child: Column(
          children: [
            const Icon(Icons.swap_horiz, size: 24),
            Text(words, textAlign: TextAlign.center, style: Look.strong.copyWith(fontSize: 15, height: 1.2)),
          ],
        ),
      ),
    ),
  );
}

class _BreedLine extends StatelessWidget {
  const _BreedLine(this.breed, {this.onAdd});

  final Breed? breed;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) => _Line(
    child: Row(
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              text: 'Breed  ',
              style: Look.plain.copyWith(color: Look.quiet),
              children: [
                TextSpan(text: breed == null ? 'Not known' : breedWords(breed!), style: Look.strong),
              ],
            ),
          ),
        ),
        if (onAdd != null) OutlinedButton(onPressed: onAdd, child: const Text('Add')),
      ],
    ),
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
                if (event.visit case final visit?) VisitButton(visit),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
