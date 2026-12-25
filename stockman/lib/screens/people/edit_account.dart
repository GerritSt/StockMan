import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../words/words.dart';
import '../look/look.dart';
import '../look/save_button.dart';
import '../look/word_button.dart';
import '../start/form_page.dart';

/// Another name for yourself. The button says it back before it is saved.
class EditMyName extends StatefulWidget {
  const EditMyName({super.key, required this.now, required this.onSave});

  final String now;
  final Future<void> Function(String to) onSave;

  @override
  State<EditMyName> createState() => _EditMyNameState();
}

class _EditMyNameState extends State<EditMyName> {
  late final _typed = TextEditingController(text: widget.now);

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _typed,
    builder: (context, _) {
      final to = _typed.text.trim(), missing = to.isEmpty || to == widget.now;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TypeField(
            tr('Your name'),
            typed: _typed,
            longest: 30,
            capitals: TextCapitalization.words,
            fillIn: AutofillHints.name,
          ),
          SaveButton(
            missing ? tr('Type another name') : tr('Call me {to}', {'to': to}),
            onSave: missing ? null : () => widget.onSave(to),
          ),
        ],
      );
    },
  );
}

/// Another password. It asks the one of now first, so nobody else can change it on a phone that lies open.
class EditPassword extends StatefulWidget {
  const EditPassword({super.key, required this.onSave});

  final Future<void> Function(String old, String fresh) onSave;

  @override
  State<EditPassword> createState() => _EditPasswordState();
}

class _EditPasswordState extends State<EditPassword> {
  final _old = TextEditingController(), _fresh = TextEditingController();
  bool _show = false;

  @override
  void dispose() {
    _old.dispose();
    _fresh.dispose();
    super.dispose();
  }

  String? get _missing {
    if (_old.text.isEmpty) return tr('Enter the old password');
    if (_fresh.text.isEmpty) return tr('Enter a new password');
    if (_fresh.text == _old.text) return tr('Choose another password');
    return tooShort(_fresh.text);
  }

  Future<void> _save() async {
    await widget.onSave(_old.text, _fresh.text);
    // The phone may offer to keep the new one.
    TextInput.finishAutofillContext();
  }

  @override
  Widget build(BuildContext context) => AutofillGroup(
    // Only a password that works is worth keeping.
    onDisposeAction: AutofillContextAction.cancel,
    child: ListenableBuilder(
      listenable: Listenable.merge([_old, _fresh]),
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TypeField(
            tr('Old password'),
            typed: _old,
            longest: 60,
            hidden: !_show,
            fillIn: AutofillHints.password,
          ),
          TypeField(
            tr('New password, at least {shortestPassword} characters', {
              'shortestPassword': shortestPassword,
            }),
            typed: _fresh,
            longest: 60,
            hidden: !_show,
            fillIn: AutofillHints.newPassword,
          ),
          Transform.translate(
            // The space below the field is enough.
            offset: const Offset(8, -8),
            child: Align(
              alignment: Alignment.centerRight,
              child: WordButton(
                _show ? tr('Hide the passwords') : tr('Show the passwords'),
                onPressed: () => setState(() => _show = !_show),
              ),
            ),
          ),
          SaveButton(
            _missing ?? tr('Change the password'),
            whileBusy: tr('One moment'),
            onSave: _missing == null ? _save : null,
          ),
          const SizedBox(height: 8),
          Text(
            tr(
              'Needs signal. You stay signed in on this phone. On another phone you sign in again with the new one.',
            ),
            style: Look.small,
          ),
        ],
      ),
    ),
  );
}
