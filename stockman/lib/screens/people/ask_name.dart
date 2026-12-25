import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../words/words.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';

/// Asks for another name in a sheet from below, and saves it.
Future<void> askName(
  BuildContext context, {
  required String title,
  required String now,
  required Future<void> Function(String name) save,
}) => showSheet(
  context,
  title: title,
  builder: (_) => _NameSheet(label: title, now: now, save: save),
);

class _NameSheet extends StatefulWidget {
  const _NameSheet({required this.label, required this.now, required this.save});

  final String label, now;
  final Future<void> Function(String name) save;

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  late final _typed = TextEditingController(text: widget.now);

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // The same name again is not worth a line in the diary.
    if (_typed.text.trim() != widget.now) await widget.save(_typed.text);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _typed,
    builder: (context, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: widget.label,
          child: TextField(
            controller: _typed,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            inputFormatters: [LengthLimitingTextInputFormatter(30)],
            style: Look.plain.copyWith(fontSize: 18),
          ),
        ),
        const SizedBox(height: 10),
        SaveButton(tr('Save'), onSave: _typed.text.trim().isEmpty ? null : _save),
        const SizedBox(height: 4),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Cancel'))),
      ],
    ),
  );
}
