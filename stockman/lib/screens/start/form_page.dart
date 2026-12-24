import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../look/header.dart';
import '../look/look.dart';
import '../words/problem_words.dart';

/// A page that asks for something, with one button at the bottom. The button says what is still [missing],
/// and waits while [onDone] is busy. When that fails the page says why, and what was typed stays.
class FormPage extends StatefulWidget {
  const FormPage({
    super.key,
    required this.title,
    required this.fields,
    required this.button,
    required this.missing,
    required this.onDone,
    this.below,
  });

  final String title, button;
  final List<Widget> fields;
  final String? missing;
  final Future<void> Function() onDone;

  /// Another way to go on, below the fields.
  final Widget? below;

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  bool _busy = false;
  String? _problem;

  Future<void> _done() async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await widget.onDone();
    } catch (problem) {
      _problem = problemWords(problem);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: FarmHeader(widget.title),
    body: AutofillGroup(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Look.side, 14, Look.side, 14),
        children: [
          ...widget.fields,
          if (_problem != null)
            Semantics(
              liveRegion: true,
              child: Text(_problem!, style: Look.strong.copyWith(color: Look.warning)),
            ),
          if (widget.below != null)
            Transform.translate(
              // The words of the button stand below the fields, not its edge.
              offset: const Offset(-12, 0),
              child: Align(alignment: Alignment.centerLeft, child: widget.below),
            ),
        ],
      ),
    ),
    bottomNavigationBar: Padding(
      // The button stays above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const DoubleLine(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Look.boxSide, vertical: 9),
              child: FilledButton(
                onPressed: _busy || widget.missing != null ? null : _done,
                child: Text(_busy ? 'One moment' : widget.missing ?? widget.button),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A field with its name above it, and sometimes a button [beside] it.
class TypeField extends StatelessWidget {
  const TypeField(
    this.name, {
    super.key,
    required this.typed,
    required this.longest,
    this.keyboard = TextInputType.text,
    this.capitals = TextCapitalization.none,
    this.hidden = false,
    this.fillIn,
    this.beside,
  });

  final String name;
  final TextEditingController typed;

  /// How many characters it takes.
  final int longest;
  final TextInputType keyboard;
  final TextCapitalization capitals;

  /// Shows dots, for a password.
  final bool hidden;

  /// What the phone may fill in by itself, one of the [AutofillHints].
  final String? fillIn;
  final Widget? beside;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: Text(name, style: Look.strong.copyWith(fontSize: 15))),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: Semantics(
                label: name,
                child: TextField(
                  controller: typed,
                  keyboardType: keyboard,
                  textCapitalization: capitals,
                  obscureText: hidden,
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.next,
                  autofillHints: fillIn == null ? null : [fillIn!],
                  inputFormatters: [LengthLimitingTextInputFormatter(longest)],
                  style: Look.plain.copyWith(fontSize: 18),
                ),
              ),
            ),
            if (beside != null) ...[
              const SizedBox(width: 6),
              // As high as the field.
              SizedBox(height: 52, child: beside),
            ],
          ],
        ),
      ],
    ),
  );
}
