import 'package:flutter/material.dart';

import '../../../farm/cattle.dart';
import '../../../farm/record.dart';
import '../../../farm/undo.dart';
import '../../farm_scope.dart';
import '../../look/look.dart';
import '../../look/popup.dart';
import '../../look/save_button.dart';
import '../../look/undo_bar.dart';

/// What every form gets from the card it stands in.
class OnCard {
  const OnCard(this.animal, {required this.top, required this.onBack});

  final Animal animal;

  /// The tag and what the animal is. It stays in view, so that nothing lands on the wrong animal.
  final Widget top;

  /// Goes back to the card without saving.
  final VoidCallback onBack;

  /// The tag, or "this animal" while it has none.
  String get who => animal.tag.isEmpty ? 'this animal' : animal.tag;
}

/// The frame of every job on the card of an animal: a title with an arrow back, the lines to fill in, and
/// one button that names what it saves and for which animal.
class JobForm extends StatelessWidget {
  const JobForm(
    this.card, {
    super.key,
    required this.title,
    required this.filledIn,
    required this.missing,
    required this.button,
    required this.onSave,
    this.withKeys,
    required this.children,
  });

  final OnCard card;
  final String title;

  /// Whether something was typed or picked. Closing then asks first.
  final bool filledIn;

  /// What still has to be filled in, as the words on the button. Null when it can be saved.
  final String? missing;

  /// What will be saved, such as "Mark 0017 as missing".
  final String button;
  final Future<void> Function() onSave;

  /// The form's own keys with the button below them, for an ear tag.
  final Widget Function(Widget button)? withKeys;
  final List<Widget> children;

  /// Asks before something that was filled in is lost. True when it may go.
  Future<bool> _mayLeave(BuildContext context) async {
    if (!filledIn) return true;
    FocusManager.instance.primaryFocus?.unfocus();
    final leave = await showSheet<bool>(
      context,
      title: 'Not saved for ${card.who}',
      builder: (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(onPressed: () => Navigator.of(sheet).pop(false), child: const Text('Keep recording')),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => Navigator.of(sheet).pop(true),
            style: TextButton.styleFrom(foregroundColor: Look.warning),
            child: const Text('Close without saving'),
          ),
        ],
      ),
    );
    return leave ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final save = SaveButton(missing ?? button, onSave: missing == null ? onSave : null);
    return PopScope(
      canPop: !filledIn,
      onPopInvokedWithResult: (closed, _) async {
        if (closed) return;
        final page = Navigator.of(context);
        if (await _mayLeave(context) && context.mounted) page.pop();
      },
      child: Popup(
        top: card.top,
        pad: withKeys?.call(save),
        bottom: withKeys == null
            ? Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 12), child: save)
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TitleLine(
              title,
              onBack: () async {
                if (await _mayLeave(context) && context.mounted) card.onBack();
              },
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Closes the card after [record] was saved, and [said] stands at the bottom of the page with Undo beside it.
void closeCard(BuildContext context, Record record, String said) {
  final book = FarmScope.of(context).book;
  showUndo(
    ScaffoldMessenger.of(context),
    '${said[0].toUpperCase()}${said.substring(1)}',
    () => book.undo(record),
  );
  Navigator.of(context).pop();
}

class _TitleLine extends StatelessWidget {
  const _TitleLine(this.words, {required this.onBack});

  final String words;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      border: Border(
        top: BorderSide(color: Look.line),
        bottom: BorderSide(color: Look.line),
      ),
    ),
    child: Row(
      children: [
        IconButton(
          tooltip: 'Back to the card',
          color: Look.main,
          icon: const Icon(Icons.arrow_back),
          onPressed: onBack,
        ),
        Expanded(child: Text(words, style: Look.heading.copyWith(fontSize: 18))),
      ],
    ),
  );
}
