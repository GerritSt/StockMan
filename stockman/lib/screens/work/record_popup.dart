import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/jobs/weigh.dart';
import '../../farm/problems.dart';
import '../../farm/sessions.dart';
import '../farm_scope.dart';
import '../look/ear_tag.dart';
import '../look/popup.dart';
import '../words/problem_words.dart';

/// Records the jobs of a session for one animal, over the table.
Future<void> openRecord(BuildContext context, {required String sessionId, required String animalId}) =>
    showPopup(context, builder: (_) => _RecordPopup(sessionId, animalId));

class _RecordPopup extends StatefulWidget {
  const _RecordPopup(this.sessionId, this.animalId);

  final String sessionId, animalId;

  @override
  State<_RecordPopup> createState() => _RecordPopupState();
}

class _RecordPopupState extends State<_RecordPopup> {
  final _typed = TextEditingController();
  String? _problem;
  bool _busy = false;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Future<void> _save(int grams) async {
    if (_busy) return; // A second quick tap saves nothing.
    setState(() => _busy = true);
    try {
      await FarmScope.of(
        context,
      ).book.record(widget.sessionId, widget.animalId, const Weigh(), {Weigh.grams: grams});
      if (mounted) Navigator.of(context).pop();
    } on FarmProblem catch (problem) {
      // What was typed stays, so nothing has to be weighed twice.
      if (!mounted) return;
      setState(() {
        _busy = false;
        _problem = problemWords(problem);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final animal = FarmScope.of(context).farm.animal(widget.animalId)!;
    final grams = Weigh.gramsFrom(_typed.text);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EarTag(tag: animal.tag, colour: animal.colour),
        TextField(
          controller: _typed,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: 'Weight', suffixText: 'kg', errorText: _problem),
          onChanged: (_) => setState(() => _problem = null),
        ),
        FilledButton(
          onPressed: grams == null || _busy ? null : () => _save(grams),
          child: Text(
            grams == null
                ? 'Save'
                : 'Save ${const Weigh().result({Weigh.grams: grams})} kg for ${animal.tag}',
          ),
        ),
      ],
    );
  }
}
