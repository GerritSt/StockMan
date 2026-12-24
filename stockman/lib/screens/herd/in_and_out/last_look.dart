import 'package:flutter/material.dart';

import '../../look/ear_tag.dart';
import '../../look/look.dart';
import '../../look/save_button.dart';

/// The last look before cattle join or leave the herd: which ones, and everything that was filled in.
///
/// It stands in a sheet. The sheet closes with true once it is saved.
class LastLook extends StatelessWidget {
  const LastLook({
    super.key,
    required this.tags,
    this.warnings = const [],
    required this.facts,
    this.note,
    required this.button,
    required this.onSave,
  });

  /// The number and colour of each tag.
  final List<(String, String)> tags;
  final List<String> warnings;

  /// What was filled in, such as Sold to and the name of the buyer.
  final List<(String, String)> facts;
  final String? note;
  final String button;
  final Future<void> Function() onSave;

  static const _atMost = 12;

  Future<void> _save(BuildContext context) async {
    await onSave();
    if (context.mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Wrap(
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final (tag, colour) in tags.take(_atMost)) EarTag(tag: tag, colour: colour, width: 50),
          if (tags.length > _atMost) Text('and ${tags.length - _atMost} more', style: Look.small),
        ],
      ),
      const SizedBox(height: 8),
      for (final warning in warnings) Text(warning, style: Look.heading.copyWith(color: Look.warning)),
      for (final (title, words) in facts) _fact(title, words),
      const SizedBox(height: 10),
      if (note case final note?) ...[Text(note, style: Look.small), const SizedBox(height: 10)],
      SaveButton(button, onSave: () => _save(context)),
      const SizedBox(height: 4),
      TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Not yet')),
    ],
  );

  Widget _fact(String title, String words) => Container(
    constraints: const BoxConstraints(minHeight: 46),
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
