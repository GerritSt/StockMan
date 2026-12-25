import 'package:flutter/material.dart';

import '../../farm/attention.dart';
import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/in_and_out.dart';
import '../../farm/people.dart';
import '../../farm/questions.dart';
import '../../farm/record.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/word_button.dart';
import '../together/question_cards.dart';
import '../words/day_words.dart';
import '../words/event_words.dart';

String get _toCheck => tr('To check, two phones disagree');

/// What to look at before anything is done with this animal, as lines in the herd list. The card shows the
/// same, with a button to answer it.
List<String> animalNotices(Farm farm, Animal animal, Day today) => [
  if (_hasLeft(animal))
    leftWords(farm, animal, today: today)
  else ...[
    for (final one in farm.attentionOf(animal.id)) attentionWords(one, today: today),
    if (farm.isInQuestion(animal.id)) _toCheck,
    ?_noSlaughter(animal, today),
  ],
];

/// An animal that was added twice and is one now has no card of its own to put back.
bool _hasLeft(Animal animal) => animal.left == 'sold' || animal.left == 'died';

String? _noSlaughter(Animal animal, Day today) => !animal.mayNotBeSlaughtered(today)
    ? null
    : animal.noSlaughterUntil == today
    ? tr('No slaughter today')
    : tr('No slaughter {day}', {'day': lastDayWords(animal.noSlaughterUntil!, today: today)});

/// The same on the card, each with the button that answers it.
class CardNotices extends StatelessWidget {
  const CardNotices(this.animal, {super.key, required this.onAnswer});

  final Animal animal;

  /// Opens what belongs to something that waits.
  final ValueChanged<Attention> onAnswer;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm, today = scope.book.today;
    if (_hasLeft(animal)) {
      return Column(
        children: [
          NoticeLine(leftWords(farm, animal, today: today)),
          for (final one in farm.soldTooEarly.where((one) => one.animal == animal.id))
            NoticeLine(soldTooEarlyWords(farm, [one], today: today)),
        ],
      );
    }
    return Column(
      children: [
        for (final one in farm.attentionOf(animal.id))
          NoticeLine(
            attentionWords(one, today: today),
            button: !scope.can(Act.recordWork) || one.waits == Waits.noTag && one.quiet
                ? null
                : WordButton(
                    one.waits == Waits.check ? tr('Check') : tr('Update'),
                    onPressed: () => onAnswer(one),
                  ),
          ),
        if (farm.isInQuestion(animal.id))
          NoticeLine(
            _toCheck,
            button: scope.can(Act.answerQuestions)
                ? WordButton(
                    tr('Answer'),
                    onPressed: () =>
                        openQuestion(context, farm.questions.firstWhere((one) => one.of.contains(animal.id))),
                  )
                : null,
          ),
        if (_noSlaughter(animal, today) case final words?) NoticeLine(words),
      ],
    );
  }
}

/// One line of the card that asks to look, with a button beside it.
class NoticeLine extends StatelessWidget {
  const NoticeLine(this.words, {super.key, this.button, this.good = false});

  final String words;
  final Widget? button;

  /// Good news, such as what was just saved.
  final bool good;

  @override
  Widget build(BuildContext context) => CardLine(
    colour: good ? Look.tint : Look.warningTint,
    child: Row(
      children: [
        Expanded(
          child: Text(words, style: Look.strong.copyWith(color: good ? Look.main : Look.warning)),
        ),
        ?button,
      ],
    ),
  );
}

/// One row of the card, with a line above it.
class CardLine extends StatelessWidget {
  const CardLine({super.key, required this.child, this.colour});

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
