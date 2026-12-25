import 'package:flutter/material.dart';

import '../../../farm/attention.dart';
import '../../../farm/farm_book.dart';
import '../../../farm/record.dart';
import '../../../words/words.dart';
import '../../farm_scope.dart';
import '../../look/look.dart';
import '../../look/popup.dart';
import '../../look/save_button.dart';
import '../../words/event_words.dart';
import 'job_form.dart';
import 'remind.dart';

/// Asks what became of something that waits: a missing animal, a reminder, or an animal without a tag.
///
/// After saving it closes the card as well. It calls [onTypeTag] when the farmer wants to type the tag now.
Future<void> openWaiting(
  BuildContext context,
  OnCard card,
  Attention waiting, {
  required VoidCallback onTypeTag,
}) async {
  final today = FarmScope.of(context).book.today;
  final answer = await showSheet<_Answer>(
    context,
    title: switch (waiting.waits) {
      Waits.missing => '${card.who}, ${small(attentionWords(waiting, today: today))}',
      Waits.reminder => waiting.words,
      _ => tr('No tag yet'),
    },
    builder: (_) => switch (waiting.waits) {
      Waits.missing => _Missing(card, canStop: !waiting.quiet),
      Waits.reminder => _Reminder(card, waiting.words),
      _ => _NoTag(card),
    },
  );
  if (answer == null || !context.mounted) return;
  switch (answer) {
    case _Saved(:final record, :final said):
      card.onSaved(record, said);
    case _TypeTag():
      onTypeTag();
  }
}

/// What the sheet gives back.
sealed class _Answer {}

class _Saved extends _Answer {
  _Saved(this.record, this.said);

  final Record record;
  final String said;
}

class _TypeTag extends _Answer {}

/// A button that saves an answer and closes the sheet with it.
class _AnswerButton extends StatelessWidget {
  const _AnswerButton(this.words, {this.second = false, required this.said, required this.save});

  final String words;

  /// Not the main one.
  final bool second;

  /// What stands at the bottom of the page afterwards.
  final String said;
  final Future<Record> Function(FarmBook book) save;

  @override
  Widget build(BuildContext context) => SaveButton(
    words,
    outlined: second,
    onSave: () async {
      final sheet = Navigator.of(context);
      final record = await save(FarmScope.of(context).book);
      if (context.mounted) sheet.pop(_Saved(record, said));
    },
  );
}

class _Missing extends StatelessWidget {
  const _Missing(this.card, {required this.canStop});

  final OnCard card;

  /// Whether the Work page still shows it.
  final bool canStop;

  @override
  Widget build(BuildContext context) => _Buttons([
    _AnswerButton(
      tr('Found'),
      said: tr('{who} found', {'who': card.who}),
      save: (book) => book.markFound(card.animal.id),
    ),
    if (canStop)
      _AnswerButton(
        tr('Still missing, stop reminding me'),
        second: true,
        said: tr('{who} stays missing, no more reminders', {'who': card.who}),
        save: (book) => book.attentionDone(card.animal.id, Waits.missing),
      ),
  ]);
}

class _NoTag extends StatelessWidget {
  const _NoTag(this.card);

  final OnCard card;

  @override
  Widget build(BuildContext context) => _Buttons([
    FilledButton(
      onPressed: () => Navigator.of(context).pop(_TypeTag()),
      child: Text(tr('Type the tag number')),
    ),
    _AnswerButton(
      tr('It stays without a tag'),
      second: true,
      said: tr('{who} stays without a tag', {'who': card.who}),
      save: (book) => book.attentionDone(card.animal.id, Waits.noTag),
    ),
  ]);
}

class _Reminder extends StatefulWidget {
  const _Reminder(this.card, this.words);

  final OnCard card;
  final String words;

  @override
  State<_Reminder> createState() => _ReminderState();
}

class _ReminderState extends State<_Reminder> {
  Moment? _again;

  @override
  Widget build(BuildContext context) {
    final card = widget.card, again = _again, today = FarmScope.of(context).book.today;
    final when = again == null ? null : fromWords(again, today: today);
    return _Buttons([
      _AnswerButton(
        tr('Done'),
        said: tr('Done for {who}', {'who': card.who}),
        save: (book) => book.attentionDone(card.animal.id, Waits.reminder),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(tr('Or remind me again in'), style: Look.heading),
      ),
      PickMoment(today: today, onPicked: (moment) => setState(() => _again = moment)),
      if (again != null)
        _AnswerButton(
          tr('Remind me {when}', {'when': when}),
          second: true,
          said: tr('Reminder for {who} {when}', {'who': card.who, 'when': when}),
          save: (book) => book.remind(card.animal.id, widget.words, on: again.on, time: again.time),
        ),
    ]);
  }
}

/// The answers below each other, and Close.
class _Buttons extends StatelessWidget {
  const _Buttons(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      ...children,
      TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Close'))),
    ],
  );
}
