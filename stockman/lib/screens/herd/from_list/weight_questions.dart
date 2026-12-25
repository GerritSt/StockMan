import 'dart:math';

import 'package:flutter/material.dart';

import '../../../farm/list/farmer_words.dart';
import '../../../farm/list/list_check.dart';
import '../../../farm/list/weight_check.dart';
import '../../../farm/record.dart';
import '../../../words/words.dart';
import '../../farm_scope.dart';
import '../../look/choices.dart';
import '../../look/look.dart';
import '../../look/word_button.dart';
import '../../words/list_words.dart';
import 'list_draft.dart';

/// One question about the old weights, above the sheet on which they are lit up.
class WeightQuestion extends StatelessWidget {
  const WeightQuestion(this.draft, this.question, {super.key, required this.place});

  final ListDraft draft;
  final ListQuestion question;

  /// Such as Question 2 of 6.
  final String place;

  @override
  Widget build(BuildContext context) {
    final today = FarmScope.of(context).book.today, given = draft.answers[question.key];
    final monthFirst = draft.monthFirst;
    final answers = answersTo(question, today: today, monthFirst: monthFirst);
    final isPicked = answers.any((one) => one.says == given);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                given == null ? place : '$place, ${answerGiven(question, given).toLowerCase()}',
                style: Look.small,
              ),
            ),
            if (given != null) WordButton(tr('Go on'), onPressed: () => draft.askAgain(null)),
          ],
        ),
        Text(questionTitle(question), style: Look.sheetTitle.copyWith(fontSize: 21)),
        const SizedBox(height: 2),
        Text(
          questionLine(question, today: today, monthFirst: monthFirst),
          style: Look.plain.copyWith(color: Look.quiet),
        ),
        if (question.around.length > 1) WeightsAround(question.around),
        const SizedBox(height: 10),
        BoxGrid(
          // Three beside each other leave more of the sheet in view, when there is room for their words.
          inRow: answers.length == 3 && _hasRoom(context) ? 3 : 2,
          gap: 5,
          children: [
            for (final (:says, :title, line: _) in answers)
              AnswerButton(
                says == null && given != null && !isPicked ? answerGiven(question, given) : title,
                picked: given != null && (says == given || says == null && !isPicked),
                onTap: () async {
                  final answer =
                      says ??
                      (await pickWeighDay(
                        context,
                        question.weights.first.heading,
                        monthFirst: monthFirst,
                      ))?.text;
                  if (answer != null) draft.answer(question.key, answer);
                },
              ),
          ],
        ),
      ],
    );
  }
}

/// Whether the phone is wide enough for its letters.
bool _hasRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(310) <= MediaQuery.sizeOf(context).width;

/// The weights of one animal by day, with the one that is asked about lit up. Of many, those of the days around
/// it.
class WeightsAround extends StatelessWidget {
  const WeightsAround(this.weights, {super.key});

  final List<WeightAround> weights;

  /// Five fit above the sheet, or two on a small phone with large letters: the one before it and itself.
  Iterable<WeightAround> _nearest(BuildContext context) {
    final (before, all) = _hasRoom(context) ? (3, 5) : (1, 2);
    return weights.skip(max(0, weights.indexWhere((one) => one.asked) - before)).take(all);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final (:on, :grams, :asked) in _nearest(context))
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: Look.background,
              border: Border.all(color: asked ? Look.warning : Look.line, width: asked ? 2 : 1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(bornWords(on), style: Look.small.copyWith(fontSize: 13)),
                Text(
                  gramsWords(grams),
                  style: Look.strong.copyWith(
                    color: asked ? Look.warning : null,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class AnswerButton extends StatelessWidget {
  const AnswerButton(this.words, {super.key, this.picked = false, required this.onTap});

  final String words;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: picked,
    child: OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: picked ? Look.main : Look.background,
        foregroundColor: picked ? Colors.white : null,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      ),
      child: Text(words),
    ),
  );
}

/// Lets the farmer pick the day on which a column was weighed. The calendar opens where the heading points to,
/// with no day picked, because the app doesn't know it. When there is a day [now], it opens on that one.
Future<Day?> pickWeighDay(BuildContext context, String heading, {bool monthFirst = false, Day? now}) async {
  final today = FarmScope.of(context).book.today;
  DateTime date(Day day) => DateTime.parse(day.text);
  final said = dayInHeading(heading, today: today, monthFirst: monthFirst);
  final picked = await showDatePicker(
    context: context,
    helpText: heading,
    initialDate: now == null ? null : date(now),
    currentDate: date(said.near ?? today),
    firstDate: date(today.plus(-30 * 365)),
    lastDate: date(today),
  );
  return picked == null ? null : Day.of(picked);
}
