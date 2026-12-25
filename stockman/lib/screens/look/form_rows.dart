import 'package:flutter/material.dart';

import '../../farm/record.dart';
import '../../words/words.dart';
import '../words/day_words.dart';
import 'choices.dart';
import 'look.dart';
import 'word_button.dart';

/// One line of a form: what is asked on the left, and what the farmer fills in on the right.
class FormLine extends StatelessWidget {
  const FormLine(this.title, {super.key, this.note, this.warning, required this.child});

  final String title;

  /// A small line below, and one that asks to look again.
  final String? note, warning;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Large letters get a line of their own, so a long word is not cut in two.
    final name = Text(title, style: Look.heading.copyWith(fontSize: 15.5, height: 1.2));
    final answer = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        child,
        if (note case final note?) Text(note, style: Look.small),
        if (warning case final warning?)
          Text(
            warning,
            style: Look.small.copyWith(color: Look.warning, fontWeight: FontWeight.w600),
          ),
      ],
    );
    final large = MediaQuery.textScalerOf(context).scale(10) > 11;
    return Container(
      constraints: const BoxConstraints(minHeight: 60),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Look.line)),
      ),
      padding: const EdgeInsets.fromLTRB(Look.boxSide, 7, Look.boxSide, 7),
      child: large
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 6, children: [name, answer])
          : Row(
              children: [
                SizedBox(width: 82, child: name),
                Expanded(child: answer),
              ],
            ),
    );
  }
}

/// What was picked, with Choose or Change beside it as an underlined word. [picked] is null while nothing is, and
/// then [none] stands there.
class PickLine extends StatelessWidget {
  PickLine(String? picked, {super.key, this.small, this.none, required this.what, this.onPick})
    : isPicked = picked != null,
      child = picked == null ? null : Text(picked, style: Look.heading);

  /// With something else than words, such as the tags of cattle. It is null while nothing is picked.
  const PickLine.of(this.child, {super.key, this.small, this.none, required this.what, this.onPick})
    : isPicked = child != null;

  final bool isPicked;
  final Widget? child;

  /// A small line below, such as the month that a bottle expires.
  final Widget? small;
  final String? none;

  /// Says to a screen reader what is chosen, such as "the bottle".
  final String what;

  /// Null when there is nothing else to choose.
  final VoidCallback? onPick;

  @override
  Widget build(BuildContext context) {
    final word = isPicked ? tr('Change') : tr('Choose');
    // A screen reader reads the answer apart from what stands around it, and then the button.
    return Semantics(
      container: true,
      child: Row(
        children: [
          // A long question, such as Not dipped, almost reaches the answer.
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                child ?? Text(none ?? tr('Not chosen'), style: Look.plain.copyWith(color: Look.quiet)),
                if (small case final small? when isPicked) small,
              ],
            ),
          ),
          if (onPick case final onPick?) WordButton(word, label: '$word $what', onPressed: onPick),
        ],
      ),
    );
  }
}

/// A line to type in. [before] stands in front, such as R, and [unit] behind it, such as kg or ml.
class FormField extends StatelessWidget {
  const FormField(
    this.title,
    this.text, {
    super.key,
    this.hint,
    this.before,
    this.unit,
    this.most = 40,
    this.number = false,
    this.capitals = false,
    this.names = false,
    this.note,
    this.warning,
  });

  final String title;
  final TextEditingController text;
  final String? hint, before, unit, note, warning;
  final int most;
  final bool number;

  /// For an ear tag, which is written in capitals.
  final bool capitals;

  /// For the name of someone, such as Dr Sample.
  final bool names;

  @override
  Widget build(BuildContext context) => FormLine(
    title,
    note: note,
    warning: warning,
    child: Row(
      spacing: 8,
      children: [
        if (before case final before?) Text(before, style: Look.plain.copyWith(color: Look.quiet)),
        Expanded(
          child: Semantics(
            label: title,
            child: TextField(
              controller: text,
              maxLength: most,
              autocorrect: false,
              textCapitalization: switch (null) {
                _ when capitals => TextCapitalization.characters,
                _ when names => TextCapitalization.words,
                _ => TextCapitalization.sentences,
              },
              keyboardType: number ? const TextInputType.numberWithOptions(decimal: true) : null,
              decoration: InputDecoration(isDense: true, counterText: '', hintText: hint),
            ),
          ),
        ),
        if (unit case final unit?) Text(unit, style: Look.plain.copyWith(color: Look.quiet)),
      ],
    ),
  );
}

/// The line that asks on which day something happened. Most work is written down on the day itself.
class WhenLine extends StatelessWidget {
  const WhenLine({super.key, this.title, required this.today, required this.day, required this.onDay});

  /// When, unless it says something else.
  final String? title;
  final Day today, day;
  final ValueChanged<Day> onDay;

  Future<void> _earlier(BuildContext context) async {
    DateTime date(Day day) => DateTime.parse(day.text);
    final picked = await showDatePicker(
      context: context,
      initialDate: date(day),
      firstDate: date(today.plus(-5 * 365)),
      lastDate: date(today),
    );
    if (picked != null) onDay(Day.of(picked));
  }

  @override
  Widget build(BuildContext context) {
    final ago = day.daysUntil(today);
    return FormLine(
      title ?? tr('When'),
      child: Choices<int>(
        {0: tr('Today'), 1: tr('Yesterday'), 2: ago > 1 ? dayWords(day, today: today) : tr('Earlier')},
        picked: ago > 1 ? 2 : ago,
        onPicked: (days) => days == 2 ? _earlier(context) : onDay(today.plus(-days)),
      ),
    );
  }
}
