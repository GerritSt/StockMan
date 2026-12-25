import 'package:flutter/material.dart';

import '../../../farm/attention.dart';
import '../../../farm/treatment.dart';
import '../../../words/words.dart';
import '../../farm_scope.dart';
import '../../look/choices.dart';
import '../../look/form_rows.dart';
import '../../words/event_words.dart';
import 'job_form.dart';

/// Says how an animal is now that was lame or had a wound some days ago.
class CheckForm extends StatefulWidget {
  const CheckForm(this.card, {super.key});

  final OnCard card;

  @override
  State<CheckForm> createState() => _CheckFormState();
}

class _CheckFormState extends State<CheckForm> {
  String? _now;
  int? _again;

  /// Only something that is not over is looked at again.
  bool get _goesOn => _now == 'same' || _now == 'worse';

  Future<void> _save() async {
    final card = widget.card, now = _now!;
    final record = await FarmScope.of(
      context,
    ).book.answerCheck(card.animal.id, now: now, checkAfter: _goesOn && _again != 0 ? _again : null);
    if (!mounted) return;
    final words = checkAnswerWords(now).toLowerCase();
    card.onSaved(
      record,
      now == 'none'
          ? tr('{words} for {who}', {'words': words, 'who': card.who})
          : tr('{who} is {words}', {'who': card.who, 'words': words}),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Null when somebody else answered it in the meantime. Saving then says so.
    final check = FarmScope.of(context).farm.waiting(widget.card.animal.id, Waits.check);
    return JobForm(
      widget.card,
      title: check == null ? tr('Check') : tr('{words}, how is it now?', {'words': said(check.words)}),
      filledIn: _now != null,
      missing: _now == null
          ? tr('Choose how it is now')
          : _goesOn && _again == null
          ? tr('Choose when to check again')
          : null,
      button: _now == null
          ? ''
          : tr('Save, {checkAnswer}', {'checkAnswer': checkAnswerWords(_now!).toLowerCase()}),
      onSave: _save,
      children: [
        FormLine(
          tr('Now'),
          child: Choices<String>(
            {
              for (final now in const ['better', 'same', 'worse', 'none']) now: checkAnswerWords(now),
            },
            inRow: 2,
            picked: _now,
            onPicked: (now) => setState(() => _now = now),
          ),
        ),
        if (_goesOn) CheckAgainLine(_again, onPicked: (days) => setState(() => _again = days)),
      ],
    );
  }
}

/// Asks after how many days to look again. 0 is not at all.
class CheckAgainLine extends StatelessWidget {
  const CheckAgainLine(this.picked, {super.key, required this.onPicked});

  final int? picked;
  final ValueChanged<int> onPicked;

  @override
  Widget build(BuildContext context) => FormLine(
    tr('Check again'),
    child: Choices<int>(
      {1: tr('1 day'), 3: tr('3 days'), 7: tr('7 days'), 0: tr('No')},
      // Large letters need more room.
      inRow: MediaQuery.textScalerOf(context).scale(10) >= 12.5 ? 2 : 4,
      picked: picked,
      onPicked: onPicked,
    ),
  );
}
