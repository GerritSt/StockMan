import 'package:flutter/material.dart' hide FormField;

import '../../../farm/attention.dart';
import '../../../words/words.dart';
import '../../farm_scope.dart';
import '../../look/form_rows.dart';
import 'job_form.dart';

/// Marks one animal as missing. It stays in the herd and in its group until it is found.
class MissingForm extends StatefulWidget {
  const MissingForm(this.card, {super.key});

  final OnCard card;

  @override
  State<MissingForm> createState() => _MissingFormState();
}

class _MissingFormState extends State<MissingForm> {
  final _caseNumber = TextEditingController();
  late final _today = FarmScope.of(context).book.today;
  late var _lastSeen = _today;

  @override
  void dispose() {
    _caseNumber.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final card = widget.card;
    final record = await FarmScope.of(
      context,
    ).book.markMissing([card.animal.id], since: _lastSeen, caseNumber: _caseNumber.text);
    if (mounted) card.onSaved(record, tr('{who} marked missing', {'who': card.who}));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _caseNumber,
    builder: (context, _) => JobForm(
      widget.card,
      title: tr('Missing'),
      filledIn: _caseNumber.text.trim().isNotEmpty || _lastSeen != _today,
      missing: null,
      button: tr('Mark {who} as missing', {'who': widget.card.who}),
      onSave: _save,
      children: [
        WhenLine(
          title: tr('Last seen'),
          today: _today,
          day: _lastSeen,
          onDay: (day) => setState(() => _lastSeen = day),
        ),
        FormField(tr('Police case'), _caseNumber, hint: tr('Number, if any'), most: 30),
      ],
    ),
  );
}
