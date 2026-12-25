import 'package:flutter/material.dart';

import '../words/problem_words.dart';
import 'look.dart';

/// The main button of a page or sheet that saves something.
///
/// Two quick taps save once. When it did not work, the reason stands above the button and it can be tapped
/// again. What was typed stays, because nothing closes until [onSave] is done.
class SaveButton extends StatefulWidget {
  const SaveButton(
    this.words, {
    super.key,
    required this.onSave,
    this.whileBusy,
    this.quiet = false,
    this.warns = false,
    this.outlined = false,
  });

  /// What will be saved, such as "Move Group 2 to Dam". Or what is still missing, while [onSave] is null.
  final String words;
  final Future<void> Function()? onSave;

  /// What it says meanwhile, when that can take long, such as with a weak signal.
  final String? whileBusy;

  /// Only words, for something that is not the main button.
  final bool quiet;

  /// For something that is hard to undo. It then looks less like the button to choose.
  final bool warns;

  /// For another answer beside the main button.
  final bool outlined;

  @override
  State<SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<SaveButton> {
  bool _busy = false;
  String? _problem;

  Future<void> _save() async {
    // Asked here as well, because a second tap can come before the button is drawn again.
    if (_busy) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await widget.onSave!();
    } catch (problem) {
      if (mounted) setState(() => _problem = problemWords(problem));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (_problem case final problem?)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Semantics(
            liveRegion: true,
            child: Text(problem, style: Look.strong.copyWith(color: Look.warning)),
          ),
        ),
      if (widget.quiet || widget.warns)
        TextButton(
          onPressed: _onPressed,
          style: TextButton.styleFrom(foregroundColor: widget.warns ? Look.warning : null),
          child: _words,
        )
      else if (widget.outlined)
        OutlinedButton(onPressed: _onPressed, child: _words)
      else
        FilledButton(onPressed: _onPressed, child: _words),
    ],
  );

  VoidCallback? get _onPressed => widget.onSave == null || _busy ? null : _save;

  Widget get _words =>
      Text(_busy ? widget.whileBusy ?? widget.words : widget.words, textAlign: TextAlign.center);
}
