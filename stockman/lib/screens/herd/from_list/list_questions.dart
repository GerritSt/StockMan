import 'package:flutter/material.dart';

import '../../../farm/list/list_check.dart';
import '../../../farm/list/load_list.dart';
import '../../../farm/list/loads.dart';
import '../../../farm/people.dart';
import '../../../words/words.dart';
import '../../farm_scope.dart';
import '../../look/choices.dart';
import '../../look/ear_tag.dart';
import '../../look/header.dart';
import '../../look/look.dart';
import '../../look/popup.dart';
import '../../words/count_words.dart';
import '../../words/list_words.dart';
import '../../words/problem_words.dart';
import 'weight_questions.dart';

/// One question about some rows of a list, with the answer when there is one.
class QuestionAboutRows extends StatelessWidget {
  const QuestionAboutRows(
    this.question, {
    super.key,
    this.answer,
    this.monthFirst = false,
    required this.onAnswer,
  });

  final ListQuestion question;
  final String? answer;

  /// How the dates of this list are read.
  final bool monthFirst;

  /// Keeps the answer. When that fails, the sheet stays open and says why.
  final Future<void> Function(String answer) onAnswer;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.fromLTRB(Look.side, 4, 8, 4),
    title: Text(questionTitle(question)),
    subtitle: Text(
      questionLine(question, today: FarmScope.of(context).book.today, monthFirst: monthFirst),
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    ),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          answer == null ? tr('Answer') : answerGiven(question, answer!),
          style: answer == null ? Look.strong.copyWith(color: Look.warning) : Look.small,
        ),
        const Icon(Icons.chevron_right),
      ],
    ),
    onTap: () => showSheet<void>(
      context,
      title: questionTitle(question),
      builder: (_) => _Answers(question, given: answer, monthFirst: monthFirst, onAnswer: onAnswer),
    ),
  );
}

class _Answers extends StatefulWidget {
  const _Answers(this.question, {this.given, required this.monthFirst, required this.onAnswer});

  final ListQuestion question;
  final String? given;
  final bool monthFirst;
  final Future<void> Function(String answer) onAnswer;

  @override
  State<_Answers> createState() => _AnswersState();
}

class _AnswersState extends State<_Answers> {
  bool _busy = false;
  String? _problem;

  /// Without an [answer] the farmer first picks a day.
  Future<void> _pick(String? answer) async {
    // Two quick taps answer once.
    if (_busy) return;
    _busy = true;
    try {
      final says =
          answer ??
          (await pickWeighDay(
            context,
            widget.question.weights.first.heading,
            monthFirst: widget.monthFirst,
          ))?.text;
      if (says != null) await widget.onAnswer(says);
      if (mounted && says != null) Navigator.of(context).pop();
    } catch (problem) {
      if (mounted) setState(() => _problem = problemWords(problem));
    }
    _busy = false;
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.question, today = FarmScope.of(context).book.today;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (_problem case final problem?) Text(problem, style: Look.strong.copyWith(color: Look.warning)),
        if (question.about == Asks.struck)
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [
              for (final row in question.rows.take(24)) EarTag(tag: row.tag, colour: row.colour),
              if (question.rows.length > 24) Text(tr('and {n} more', {'n': question.rows.length - 24})),
            ],
          ),
        if (question.isAboutWeights)
          Text(
            questionLine(question, today: today, monthFirst: widget.monthFirst),
            style: Look.small,
          ),
        if (question.around.length > 1) WeightsAround(question.around),
        for (final (:says, :title, :line) in answersTo(question, today: today, monthFirst: widget.monthFirst))
          PickBox(
            title,
            line: line,
            picked: widget.given != null && says == widget.given,
            onTap: () => _pick(says),
          ),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Close'))),
      ],
    );
  }
}

/// The lists that still have questions, for Needs attention on the Work page.
List<ListLoad> openListsFor(FarmScope scope) => scope.can(Act.changeHerd)
    ? [
        for (final load in scope.farm.loads)
          if (load.check.unanswered.isNotEmpty) load,
      ]
    : const [];

/// One list with its open questions. A tap opens them.
class ListQuestionRow extends StatelessWidget {
  const ListQuestionRow(this.load, {super.key});

  final ListLoad load;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const SizedBox(width: 50, child: Icon(Icons.assignment_outlined, color: Look.main)),
    title: Text(switch (load.check.unanswered.length) {
      1 => tr('1 question about your file'),
      final n => tr('{n} questions about your file', {'n': n}),
    }),
    subtitle: Text(load.file),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => openListQuestions(context, load.id),
  );
}

/// The questions that were left open when a list was loaded.
Future<void> openListQuestions(BuildContext context, String load) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ListQuestionsPage(load)));

class ListQuestionsPage extends StatelessWidget {
  const ListQuestionsPage(this.load, {super.key});

  final String load;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context);
    final load = scope.farm.loads.where((one) => one.id == this.load).firstOrNull;
    final open = load?.check.unanswered.toList() ?? const <ListQuestion>[];
    return Scaffold(
      appBar: FarmHeader(tr('Questions')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Look.side, 14, Look.side, 8),
            child: Text(
              open.isEmpty ? tr('Every question is answered') : tr('These wait until you answer'),
              style: Look.small,
            ),
          ),
          for (final question in open)
            QuestionAboutRows(
              question,
              monthFirst: load!.plan.monthFirst,
              onAnswer: (answer) => _answer(context, load, question, answer, last: open.length == 1),
            ),
        ],
      ),
    );
  }

  Future<void> _answer(
    BuildContext context,
    ListLoad load,
    ListQuestion question,
    String answer, {
    required bool last,
  }) async {
    final say = ScaffoldMessenger.of(context), pages = Navigator.of(context), page = ModalRoute.of(context);
    final added = await FarmScope.of(context).book.answerList(load.id, question, answer);
    say.showSnackBar(
      SnackBar(
        content: Text(
          added.cattle + added.weights > 0
              ? tr('{brought} added', {'brought': broughtWords(added.cattle, added.weights)})
              : answer == Says.note
              ? tr('Kept as a note')
              : question.isAboutWeights
              ? tr('Left out')
              : tr('Left out of the herd'),
        ),
      ),
    );
    // With nothing left to answer the page has nothing to show. The sheet above it closes by itself.
    if (last && page != null && page.isActive) pages.removeRoute(page);
  }
}
