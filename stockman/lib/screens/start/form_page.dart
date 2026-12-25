import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../words/words.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../look/save_button.dart';

/// A page that asks for something, with one button at the bottom. The button says what is still [missing].
/// When [onDone] fails it says why, and what was typed stays.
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
  /// Keeps what the button says went wrong, also when it moves between the bottom and the fields.
  final _button = GlobalKey();

  @override
  Widget build(BuildContext context) {
    // With large letters and the keyboard open there is no room left for a button that stays.
    final room = MediaQuery.sizeOf(context).height - MediaQuery.viewInsetsOf(context).bottom;
    final scrolls = room / MediaQuery.textScalerOf(context).scale(1) < 330;
    final FormPage(:title, :fields, :missing, :below) = widget;
    final button = SaveButton(
      key: _button,
      missing ?? widget.button,
      whileBusy: tr('One moment'),
      onSave: missing == null ? widget.onDone : null,
    );
    return Scaffold(
      appBar: FarmHeader(title),
      body: AutofillGroup(
        // Only an account that works is worth keeping. The page says so itself.
        onDisposeAction: AutofillContextAction.cancel,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Look.side, 14, Look.side, 14),
          children: [
            ...fields,
            if (scrolls) ...[button, const SizedBox(height: 6)],
            if (below != null)
              Transform.translate(
                // The words of the button stand below the fields, not its edge.
                offset: const Offset(-8, 0),
                child: Align(alignment: Alignment.centerLeft, child: below),
              ),
          ],
        ),
      ),
      bottomNavigationBar: scrolls
          ? null
          : Padding(
              // The button stays above the keyboard.
              padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const DoubleLine(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Look.boxSide, vertical: 9),
                      child: button,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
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

/// The shortest password an account can have.
const shortestPassword = 8;

/// Says how many characters are missing, or null.
String? tooShort(String password) => switch (shortestPassword - password.length) {
  <= 0 => null,
  1 => tr('1 more character'),
  final missing => tr('{missing} more characters', {'missing': missing}),
};
