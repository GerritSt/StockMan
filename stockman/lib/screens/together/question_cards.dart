import 'package:flutter/material.dart';

import '../../farm/people.dart';
import '../../farm/questions.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/word_button.dart';
import '../words/question_words.dart';
import 'question_sheet.dart';

export 'question_sheet.dart';

/// What two phones disagree on about one group, on its page. Empty for someone who may not answer.
class QuestionCards extends StatelessWidget {
  const QuestionCards({super.key, required this.about});

  final String about;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final question in questionsFor(FarmScope.of(context)))
        if (question.of.contains(about)) QuestionRow(question, button: true),
    ],
  );
}

/// Only someone who may answer a question sees that there is one.
List<Question> questionsFor(FarmScope scope) =>
    scope.can(Act.answerQuestions) ? scope.farm.questions : const [];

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
      trailing: button ? WordButton(tr('Answer'), onPressed: open) : const Icon(Icons.chevron_right),
      onTap: open,
    );
  }
}
