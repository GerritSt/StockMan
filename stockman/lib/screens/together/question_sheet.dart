import 'package:flutter/material.dart';

import '../../farm/answers.dart';
import '../../farm/farm.dart';
import '../../farm/people.dart';
import '../../farm/problems.dart';
import '../../farm/questions.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../words/day_words.dart';
import '../words/question_words.dart';
import 'signal_sign.dart';

/// Asks what is right, when two phones said something else.
Future<void> openQuestion(BuildContext context, Question question) async {
  final messenger = ScaffoldMessenger.maybeOf(context), scope = FarmScope.of(context);
  final saved = await showSheet<bool>(
    context,
    title: questionWords(scope.farm, question),
    builder: (_) => _Answers(question),
  );
  final answer = scope.book.farm.answer(question.id);
  if (saved != true || answer == null) return;
  messenger?.showSnackBar(SnackBar(content: Text(answerWords(scope.book.farm, answer))));
}

class _Answers extends StatefulWidget {
  const _Answers(this.question);

  final Question question;

  @override
  State<_Answers> createState() => _AnswersState();
}

class _AnswersState extends State<_Answers> {
  String? _picked;
  bool _saving = false;

  String get _id => widget.question.id;

  /// The first answer counts, so this one first looks whether someone else gave one, and is sent at once.
  Future<void> _save(String choice) async {
    final scope = FarmScope.of(context), page = Navigator.of(context);
    setState(() => _saving = true);
    try {
      await scope.sharing.contact();
      await scope.book.answerQuestion(_id, choice);
      await _send(scope);
      // Someone else can still have been first. Then the sheet stays open and shows that answer.
      final counts = scope.book.farm.answer(_id)?.person == scope.book.me.person;
      if (counts && page.mounted) page.pop(true);
    } on FarmProblem catch (problem) {
      // The same: the sheet shows what the other person said.
      if (problem != FarmProblem.alreadyDone) rethrow;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// The answer is saved on this phone already. When this fails it goes out by itself later.
  Future<void> _send(FarmScope scope) async {
    try {
      await scope.sharing.contact();
    } catch (_) {
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm;
    final open = farm.questions.where((one) => one.id == _id).firstOrNull;
    // While this phone sends its own answer, the question is closed already.
    if (open == null && !_saving) return _Closed(farm, _id);
    final question = open ?? widget.question;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (:choice, :title, :line) in answersTo(farm, question, today: scope.book.today))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: PickBox(
              title,
              line: line,
              picked: choice == _picked,
              onTap: () => setState(() => _picked = choice),
            ),
          ),
        const SizedBox(height: 4),
        SharingNow(
          (_, state) => isCutOff(state)
              ? SaveButton(tr('Answer when there is signal'), onSave: null)
              : SaveButton(
                  _picked == null ? tr('Choose what is right') : tr('Save the answer'),
                  onSave: _picked == null ? null : () => _save(_picked!),
                ),
        ),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Ask me later'))),
        Text(tr('Both records stay in the history.'), style: Look.small),
      ],
    );
  }
}

/// Someone else was first, or moved the group again after seeing both.
class _Closed extends StatelessWidget {
  const _Closed(this.farm, this.id);

  final Farm farm;
  final String id;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), answer = farm.answer(id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          answer == null
              ? tr('This is not a question any more. Someone recorded something newer.')
              : tr('{person} already answered', {'person': farm.personName(answer.person)}),
          style: Look.heading,
        ),
        if (answer != null)
          Text('${answerWords(farm, answer)}, ${momentWords(answer.at, today: scope.book.today)}'),
        const SizedBox(height: 8),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Close'))),
      ],
    );
  }
}
