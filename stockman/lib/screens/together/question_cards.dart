import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/people.dart';
import '../../farm/questions.dart';
import '../farm_scope.dart';
import '../look/ear_tag.dart';
import '../words/animal_words.dart';
import '../words/question_words.dart';
import 'first_tag.dart';
import 'question_sheet.dart';

export 'first_tag.dart';
export 'question_sheet.dart';

/// What two phones disagree on, one row for each question. Empty for someone who may not answer.
///
/// On the Work page this is everything, also cattle that lost their tag to another animal. A group page
/// gives its group as [about].
class QuestionCards extends StatelessWidget {
  const QuestionCards({super.key, this.about});

  final String? about;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm;
    return Column(
      children: [
        for (final question in _questions(scope))
          if (about == null || question.of.contains(about)) QuestionRow(question, button: about != null),
        if (about == null)
          for (final animal in _withoutTag(scope))
            ListTile(
              leading: EarTag(tag: '', colour: animal.colour),
              title: const Text('No tag yet'),
              subtitle: Text(
                [
                  animalWords(animal.kind, animal.breed?.name ?? ''),
                  if (lastTag(farm, animal.id) case final tag?) 'was $tag',
                ].join(', '),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openFirstTag(context, animal.id),
            ),
      ],
    );
  }
}

/// How many rows there are for this person. The badge on Work says the same.
int attentionCount(FarmScope scope) => _questions(scope).length + _withoutTag(scope).length;

List<Question> _questions(FarmScope scope) =>
    scope.can(Act.answerQuestions) ? scope.farm.questions : const [];

List<Animal> _withoutTag(FarmScope scope) => [if (scope.can(Act.changeHerd)) ...scope.farm.withoutTag];

/// One question, with who said something else.
class QuestionRow extends StatelessWidget {
  const QuestionRow(this.question, {super.key, this.button = false, this.inSheet = false});

  final Question question;

  /// With a button that says Answer, where the row stands alone. Else an arrow.
  final bool button;

  /// A sheet has space at its sides already.
  final bool inSheet;

  @override
  Widget build(BuildContext context) {
    final farm = FarmScope.of(context).farm;
    void open() => openQuestion(context, question);
    return ListTile(
      contentPadding: inSheet ? EdgeInsets.zero : null,
      horizontalTitleGap: inSheet ? 12 : null,
      leading: SizedBox(width: inSheet ? 30 : 50, child: const Icon(Icons.sync_alt)),
      title: Text(questionWords(farm, question)),
      subtitle: Text(whoAsks(farm, question)),
      trailing: button
          ? OutlinedButton(onPressed: open, child: const Text('Answer'))
          : const Icon(Icons.chevron_right),
      onTap: open,
    );
  }
}
