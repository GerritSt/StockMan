import 'package:flutter/material.dart';

import '../../farm/jobs/brand.dart';
import '../../farm/jobs/job.dart';
import '../../farm/sessions.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';

/// Asks the mark of the farm, and whether it is a brand or a tattoo. It starts with the mark that was used
/// last.
class MarkField extends StatefulWidget {
  const MarkField(this.start, {super.key, required this.onChanged});

  final Mark? start;

  /// Gives null while there is no mark.
  final ValueChanged<Mark?> onChanged;

  @override
  State<MarkField> createState() => _MarkFieldState();
}

class _MarkFieldState extends State<MarkField> {
  late final _typed = TextEditingController(text: widget.start?.text);
  late bool _tattoo = widget.start?.tattoo ?? false;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _tell() => widget.onChanged(Mark.typed(_typed.text, tattoo: _tattoo));

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        flex: 2,
        child: TextField(
          controller: _typed,
          maxLength: Mark.longest,
          autocorrect: false,
          enableSuggestions: false,
          textAlign: TextAlign.center,
          textCapitalization: TextCapitalization.characters,
          style: Look.heading.copyWith(fontSize: 26, letterSpacing: 2),
          decoration: const InputDecoration(
            isDense: true,
            counterText: '',
            semanticCounterText: '',
            hintText: 'ABC',
          ),
          onChanged: (_) => _tell(),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        flex: 3,
        child: Choices<bool>(
          {false: tr('Brand'), true: tr('Tattoo')},
          picked: _tattoo,
          onPicked: (tattoo) {
            setState(() => _tattoo = tattoo);
            _tell();
          },
        ),
      ),
    ],
  );
}

/// Puts another mark in the place of one that was typed wrong, for the animals that still come.
Future<void> openChangeMark(BuildContext context, String sessionId) =>
    showSheet(context, title: tr('Mark of the farm'), builder: (_) => _ChangeMark(sessionId));

class _ChangeMark extends StatefulWidget {
  const _ChangeMark(this.sessionId);

  final String sessionId;

  @override
  State<_ChangeMark> createState() => _ChangeMarkState();
}

class _ChangeMarkState extends State<_ChangeMark> {
  late final Mark? _was = FarmScope.of(context).farm.session(widget.sessionId)?.mark;
  late Mark? _mark = _was;

  Future<void> _save() async {
    final sheet = Navigator.of(context);
    await FarmScope.of(context).book.changeMark(widget.sessionId, _mark!);
    if (mounted) sheet.pop();
  }

  @override
  Widget build(BuildContext context) {
    final mark = _mark;
    final done = FarmScope.of(context).farm.session(widget.sessionId)!.done(const Brand());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        MarkField(_was, onChanged: (mark) => setState(() => _mark = mark)),
        if (done > 0)
          Text(
            done == 1
                ? tr('The one that is done keeps {text}. Tap Change on it when that is wrong too.', {
                    'text': _was?.text,
                  })
                : tr('The {done} that are done keep {text}. Tap Change on each one when that is wrong too.', {
                    'done': done,
                    'text': _was?.text,
                  }),
            style: Look.small,
          ),
        SaveButton(
          mark == null ? tr('Type the mark') : tr('Use {text} from now on', {'text': mark.text}),
          onSave: mark == null || mark == _was ? null : _save,
        ),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Cancel'))),
      ],
    );
  }
}

extension NeedsMark on Job {
  bool get needsMark => parts.any((part) => part.asks == Asks.mark);
}
