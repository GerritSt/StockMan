import 'package:flutter/material.dart' hide FormField;

import '../../../farm/cattle.dart';
import '../../../farm/in_and_out.dart';
import '../../../farm/record.dart';
import '../../farm_scope.dart';
import '../../look/choices.dart';
import '../../look/form_rows.dart';
import '../../look/last_look.dart';
import '../../look/popup.dart';
import '../../words/day_words.dart';
import '../../words/event_words.dart';
import '../animal_top.dart';
import 'job_form.dart';

/// Records that an animal died. It leaves the herd, and its history stays.
class DeathForm extends StatefulWidget {
  const DeathForm(this.card, {super.key});

  final OnCard card;

  @override
  State<DeathForm> createState() => _DeathFormState();
}

class _DeathFormState extends State<DeathForm> {
  final _note = TextEditingController();
  late final _today = FarmScope.of(context).book.today;
  late var _found = _today;
  String? _cause;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _lookOnce() async {
    final book = FarmScope.of(context).book, card = widget.card;
    final cause = _cause!, note = _note.text.trim(), cattle = book.farm.cattle.length;
    final record = await showSheet<Record>(
      context,
      title: 'Did ${card.who} die?',
      builder: (_) => LastLook(
        top: AnimalInSheet(card.animal),
        facts: [
          ('Cause', causeWords(cause)),
          ('Found', dayWords(_found, today: _today)),
          if (note.isNotEmpty) ('Note', note),
          ('Cattle in the herd', '$cattle to ${cattle - 1}'),
        ],
        note: 'Its history stays.',
        button: 'Yes, ${card.who} died',
        onSave: () => book.recordDeath(card.animal.id, cause: cause, note: note, on: _found),
      ),
    );
    if (record != null && mounted) card.onSaved(record, '${card.who} left the herd');
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _note,
    builder: (context, _) => JobForm(
      widget.card,
      title: 'Death',
      filledIn: _cause != null || _note.text.trim().isNotEmpty || _found != _today,
      missing: _cause == null ? 'Choose the cause' : null,
      button: 'Record the death of ${widget.card.who}',
      onSave: _lookOnce,
      children: [
        FormLine(
          'Cause',
          child: Choices<String>(
            {
              for (final cause in [
                'unknown',
                'illness',
                'injury',
                if (widget.card.animal.canCalve) 'calving',
                'predator',
              ])
                cause: causeWords(cause),
            },
            inRow: 3,
            picked: _cause,
            onPicked: (cause) => setState(() => _cause = cause),
          ),
        ),
        WhenLine(title: 'Found', today: _today, day: _found, onDay: (day) => setState(() => _found = day)),
        FormField('Note', _note, most: 80),
      ],
    ),
  );
}
