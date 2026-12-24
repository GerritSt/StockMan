import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../look/look.dart';
import '../look/popup.dart';
import '../words/problem_words.dart';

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
  bool _busy = false;
  String? _problem;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      // The same name again is not worth a line in the diary.
      if (_typed.text.trim() != widget.now) await widget.save(_typed.text);
      if (mounted) Navigator.of(context).pop();
    } catch (problem) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _problem = problemWords(problem);
      });
    }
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
        if (_problem != null) ...[
          const SizedBox(height: 10),
          Text(_problem!, style: Look.strong.copyWith(color: Look.warning)),
        ],
        const SizedBox(height: 10),
        FilledButton(
          onPressed: _busy || _typed.text.trim().isEmpty ? null : _save,
          child: const Text('Save'),
        ),
        const SizedBox(height: 4),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
      ],
    ),
  );
}
