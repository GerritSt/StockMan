import 'package:flutter/material.dart';

import '../../../farm/record.dart';
import '../../look/look.dart';
import '../../look/popup.dart';
import '../../look/save_button.dart';
import '../../work/dose_sheet.dart' show quickTapRest;

/// Shows once more what will be saved, before a medicine or a death. Only [yes] saves it. Gives the record,
/// or null when the farmer goes back.
Future<Record?> lastLook(
  BuildContext context, {
  required String title,
  required Widget animal,
  required Map<String, String> rows,
  List<String> warnings = const [],
  String? note,
  required String yes,
  required Future<Record> Function() save,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showSheet<Record>(
    context,
    title: title,
    builder: (sheet) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        animal,
        const SizedBox(height: 6),
        for (final MapEntry(key: name, value: words) in rows.entries) _Row(name, words),
        const SizedBox(height: 10),
        for (final warning in warnings)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(warning, style: Look.strong.copyWith(color: Look.warning)),
          ),
        if (note != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(note, style: Look.small),
          ),
        _AfterARest(
          button: (ready) => SaveButton(
            yes,
            onSave: !ready
                ? null
                : () async {
                    final page = Navigator.of(sheet);
                    final record = await save();
                    if (sheet.mounted) page.pop(record);
                  },
          ),
        ),
        const SizedBox(height: 4),
        TextButton(onPressed: () => Navigator.of(sheet).pop(), child: const Text('Not yet')),
      ],
    ),
  );
}

/// The button works only a moment after the sheet opened. Otherwise the second of two quick taps on the
/// button of the form would say yes.
class _AfterARest extends StatefulWidget {
  const _AfterARest({required this.button});

  final Widget Function(bool ready) button;

  @override
  State<_AfterARest> createState() => _AfterARestState();
}

class _AfterARestState extends State<_AfterARest> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(quickTapRest, () {
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  Widget build(BuildContext context) => widget.button(_ready);
}

class _Row extends StatelessWidget {
  const _Row(this.name, this.words);

  final String name, words;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 9),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Look.line)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: Look.plain),
        const SizedBox(width: 12),
        Expanded(
          child: Text(words, style: Look.strong, textAlign: TextAlign.right),
        ),
      ],
    ),
  );
}
