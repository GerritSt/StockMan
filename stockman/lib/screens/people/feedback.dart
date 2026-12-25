import 'package:flutter/material.dart';

import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/popup.dart';
import '../look/save_button.dart';

/// Which app the feedback is about. A file for testers gets its own number while building. Without one it is
/// the version in `pubspec.yaml`, and a test keeps it the same.
const appVersion = '1.0.0+${String.fromEnvironment('STOCKMAN_BUILD', defaultValue: '4')}';

/// Asks what is wrong, missing or good. The phone then asks how to send it, such as WhatsApp or email.
///
/// Nothing from the farm goes along: only what the person picked and typed, and the version of the app.
Future<void> openFeedback(BuildContext context) =>
    showSheet(context, title: 'Send feedback', builder: (_) => const _Feedback());

class _Feedback extends StatefulWidget {
  const _Feedback();

  @override
  State<_Feedback> createState() => _FeedbackState();
}

class _FeedbackState extends State<_Feedback> {
  static const _kinds = ['Something is wrong', 'I miss something', 'I like this'];

  final _typed = TextEditingController();
  String? _kind;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final sent = await AppScope.of(
      context,
    ).phone.sendText([?_kind, _typed.text.trim(), 'StockMan $appVersion'].join('\n\n'));
    // When they changed their mind, what was typed stays.
    if (sent && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Choices<String>(
        {for (final kind in _kinds) kind: kind},
        // On a narrow phone or with large text a word would be cut in two.
        inRow: MediaQuery.sizeOf(context).width < MediaQuery.textScalerOf(context).scale(340) ? 1 : null,
        picked: _kind,
        onPicked: (kind) => setState(() => _kind = _kind == kind ? null : kind),
      ),
      const SizedBox(height: 10),
      Semantics(
        label: 'Your feedback',
        child: TextField(
          controller: _typed,
          minLines: 4,
          maxLines: 4,
          maxLength: 300,
          // From the first line, so that Send stays above the keyboard.
          scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 190),
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Say it in your own words', counterText: ''),
        ),
      ),
      const SizedBox(height: 10),
      ListenableBuilder(
        listenable: _typed,
        builder: (context, _) => SaveButton('Send', onSave: _typed.text.trim().isEmpty ? null : _send),
      ),
      const SizedBox(height: 4),
      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
    ],
  );
}
