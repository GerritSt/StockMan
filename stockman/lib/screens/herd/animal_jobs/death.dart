import 'package:flutter/material.dart' hide FormField;

import '../../../farm/cattle.dart';
import '../../../farm/in_and_out.dart';
import '../../../farm/record.dart';
import '../../../words/words.dart';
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
      title: tr('Did {who} die?', {'who': card.who}),
      builder: (_) => LastLook(
        top: AnimalInSheet(card.animal),
        facts: [
          (tr('Cause'), causeWords(cause)),
          (tr('Found'), dayWords(_found, today: _today)),
          if (note.isNotEmpty) (tr('Note'), note),
          (tr('Cattle in the herd'), tr('{cattle} to {cattle2}', {'cattle': cattle, 'cattle2': cattle - 1})),
        ],
        note: tr('Its history stays.'),
        button: tr('Yes, {who} died', {'who': card.who}),
        onSave: () => book.recordDeath(card.animal.id, cause: cause, note: note, on: _found),
      ),
    );
    if (record != null && mounted) card.onSaved(record, tr('{who} left the herd', {'who': card.who}));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _note,
    builder: (context, _) => JobForm(
      widget.card,
      title: tr('Death'),
      filledIn: _cause != null || _note.text.trim().isNotEmpty || _found != _today,
      missing: _cause == null ? tr('Choose the cause') : null,
      button: tr('Record the death of {who}', {'who': widget.card.who}),
      onSave: _lookOnce,
      children: [
        FormLine(
          tr('Cause'),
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
        WhenLine(
          title: tr('Found'),
          today: _today,
          day: _found,
          onDay: (day) => setState(() => _found = day),
        ),
        FormField(tr('Note'), _note, most: 80),
      ],
    ),
  );
}
