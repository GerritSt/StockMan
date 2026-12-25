import 'package:flutter/material.dart';

import '../../farm/record.dart';
import '../../words/words.dart';
import 'look.dart';
import 'save_button.dart';

/// Nothing can be tapped for this long after a save, and right after a last look opens. So a second quick
/// tap never lands on another button.
const quickTapRest = Duration(milliseconds: 400);

/// Shows once more everything that was filled in, before a medicine, a death, a sale or a purchase. Only
/// [button] saves it.
///
/// It stands in a sheet. The sheet closes with the record once it is saved.
class LastLook extends StatefulWidget {
  const LastLook({
    super.key,
    required this.top,
    required this.facts,
    this.warnings = const [],
    this.note,
    required this.button,
    required this.onSave,
  });

  /// The animal or the cattle it is about, with their tags.
  final Widget top;

  /// What was filled in, such as Sold to and the name of the buyer.
  final List<(String, String)> facts;
  final List<String> warnings;
  final String? note;
  final String button;
  final Future<Record> Function() onSave;

  @override
  State<LastLook> createState() => _LastLookState();
}

class _LastLookState extends State<LastLook> {
  bool _resting = true;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(quickTapRest, () {
      if (mounted) setState(() => _resting = false);
    });
  }

  Future<void> _save() async {
    final record = await widget.onSave();
    if (mounted) Navigator.of(context).pop(record);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      widget.top,
      const SizedBox(height: 8),
      for (final warning in widget.warnings) Text(warning, style: Look.heading.copyWith(color: Look.warning)),
      for (final (title, words) in widget.facts) _fact(title, words),
      const SizedBox(height: 10),
      if (widget.note case final note?) ...[Text(note, style: Look.small), const SizedBox(height: 10)],
      SaveButton(widget.button, onSave: _resting ? null : _save),
      const SizedBox(height: 4),
      TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Not yet'))),
    ],
  );

  Widget _fact(String title, String words) => Container(
    constraints: const BoxConstraints(minHeight: 40),
    padding: const EdgeInsets.symmetric(vertical: 6),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Look.line)),
    ),
    child: Row(
      spacing: 12,
      children: [
        Text(title, style: Look.plain),
        Expanded(
          child: Text(words, textAlign: TextAlign.end, style: Look.strong),
        ),
      ],
    ),
  );
}
