import 'package:flutter/material.dart';

import '../../words/words.dart';
import '../look/look.dart';
import '../look/popup.dart';

/// Asks what to do with a value that was typed for [tag] and not saved. Gives true to save it, false to
/// drop it, and null to go on typing.
Future<bool?> askUnsaved(
  BuildContext context, {
  required String tag,
  required String typed,
  required bool canSave,
}) => showSheet(
  context,
  title: tr('Not saved for {tag}', {'tag': tag}),
  builder: (sheet) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      Text(typed, style: Look.plain),
      const SizedBox(height: 4),
      FilledButton(
        onPressed: canSave ? () => Navigator.of(sheet).pop(true) : null,
        child: Text(tr('Save for {tag}', {'tag': tag})),
      ),
      TextButton(onPressed: () => Navigator.of(sheet).pop(), child: Text(tr('Keep recording'))),
      TextButton(
        onPressed: () => Navigator.of(sheet).pop(false),
        style: TextButton.styleFrom(foregroundColor: Look.warning),
        child: Text(tr('Close without saving')),
      ),
    ],
  ),
);
