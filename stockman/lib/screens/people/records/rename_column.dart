import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../words/words.dart';
import '../../look/look.dart';
import '../../look/popup.dart';
import '../../look/save_button.dart';

/// Asks for another heading above a column. [own] is the one that StockMan gives it, and [taken] are those of
/// the other columns, in small letters. Null when nothing changes.
Future<String?> askHeading(
  BuildContext context, {
  required String now,
  required String own,
  required Set<String> taken,
}) => showSheet(
  context,
  title: tr('What should {now} be called?', {'now': now}),
  builder: (_) => _HeadingSheet(now: now, own: own, taken: taken),
);

class _HeadingSheet extends StatefulWidget {
  const _HeadingSheet({required this.now, required this.own, required this.taken});

  final String now, own;
  final Set<String> taken;

  @override
  State<_HeadingSheet> createState() => _HeadingSheetState();
}

class _HeadingSheetState extends State<_HeadingSheet> {
  late final _typed = TextEditingController(text: widget.now)
    ..selection = TextSelection(baseOffset: 0, extentOffset: widget.now.length);

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _typed,
    builder: (context, _) {
      final to = _typed.text.trim();
      final missing = to.isEmpty || to == widget.now
          ? tr('Type another name')
          : widget.taken.contains(to.toLowerCase())
          ? tr('Another column has this name')
          : null;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label: tr('Heading in the file'),
            child: TextField(
              controller: _typed,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: [LengthLimitingTextInputFormatter(30)],
              style: Look.plain.copyWith(fontSize: 18),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            tr('Only the heading changes. What stands below it stays as it was recorded.'),
            style: Look.small,
          ),
          const SizedBox(height: 10),
          SaveButton(
            missing ?? tr('Call it {to}', {'to': to}),
            onSave: missing == null ? () async => Navigator.of(context).pop(to) : null,
          ),
          if (widget.now != widget.own)
            TextButton(
              onPressed: () => Navigator.of(context).pop(widget.own),
              child: Text(tr('Call it {own} again', {'own': widget.own})),
            ),
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Cancel'))),
        ],
      );
    },
  );
}
