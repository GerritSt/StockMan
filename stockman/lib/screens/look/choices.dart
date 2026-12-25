import 'package:flutter/material.dart';

import '../../words/words.dart';
import 'ear_tag.dart';
import 'look.dart';
import 'popup.dart';

/// Buttons side by side, of which one is picked. The first of each pair is what is picked, the second is
/// what the farmer reads.
class Choices<T> extends StatelessWidget {
  const Choices(
    this.options, {
    super.key,
    this.small = const {},
    required this.picked,
    required this.onPicked,
    this.inRow,
  });

  final Map<T, String> options;

  /// A small line under a choice, such as the camp under a group.
  final Map<T, String> small;
  final T? picked;
  final ValueChanged<T> onPicked;

  /// How many stand beside each other. All of them when it is not given.
  final int? inRow;

  @override
  Widget build(BuildContext context) => BoxGrid(
    inRow: inRow ?? options.length,
    gap: 5,
    children: [
      for (final MapEntry(key: value, value: words) in options.entries)
        _Choice(words, small[value], picked: value == picked, onTap: () => onPicked(value)),
    ],
  );
}

/// The same, but more than one can be picked. A tap on one that is picked lets it go.
class ManyChoices<T> extends StatelessWidget {
  const ManyChoices(
    this.options, {
    super.key,
    this.small = const {},
    required this.picked,
    required this.onTap,
    this.inRow,
  });

  final Map<T, String> options, small;
  final Set<T> picked;
  final ValueChanged<T> onTap;
  final int? inRow;

  @override
  Widget build(BuildContext context) => BoxGrid(
    inRow: inRow ?? options.length,
    gap: 5,
    children: [
      for (final MapEntry(key: value, value: words) in options.entries)
        _Choice(words, small[value], picked: picked.contains(value), many: true, onTap: () => onTap(value)),
    ],
  );
}

class _Choice extends StatelessWidget {
  const _Choice(this.words, this.line, {required this.picked, this.many = false, required this.onTap});

  final String words;
  final String? line;
  final bool picked, many;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _Tappable(
    picked: picked,
    solid: true,
    checkbox: many,
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 46),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _title(),
          if (line case final line?)
            Text(
              line,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Look.small.copyWith(fontSize: 13, color: picked ? Colors.white : Look.quiet),
            ),
        ],
      ),
    ),
  );

  Widget _title() {
    final text = Text(
      words,
      textAlign: TextAlign.center,
      style: Look.strong.copyWith(fontSize: 15, height: 1.15, color: picked ? Colors.white : Look.text),
    );
    // A single word gets smaller on a narrow phone. It is never cut in two.
    return words.contains(' ') ? text : FittedBox(fit: BoxFit.scaleDown, child: text);
  }
}

/// A box with a name and small lines, such as a group with its cattle and camp.
///
/// It opens something. With [ticked] it is ticked instead, and more than one can be.
class BoxButton extends StatelessWidget {
  const BoxButton(this.title, {super.key, this.lines = const [], required this.onTap, this.ticked});

  final String title;
  final List<Widget> lines;
  final VoidCallback onTap;
  final bool? ticked;

  @override
  Widget build(BuildContext context) => _Tappable(
    picked: ticked ?? false,
    checkbox: ticked != null,
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 62),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          if (ticked != null) ...[TickBox(ticked!), const SizedBox(width: 10)],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Look.heading, maxLines: 3, overflow: TextOverflow.ellipsis),
                ...lines,
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// One of a few boxes below each other, of which one is picked. A small [line] says what it means.
class PickBox extends StatelessWidget {
  const PickBox(this.title, {super.key, required this.line, required this.picked, required this.onTap});

  final String title, line;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _Tappable(
    picked: picked,
    solid: true,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Look.heading.copyWith(fontSize: 17, color: picked ? Colors.white : null)),
          Text(line, style: Look.small.copyWith(color: picked ? Look.tint : null)),
        ],
      ),
    ),
  );
}

/// The square that shows whether something is ticked. What stands around it takes the tap.
class TickBox extends StatelessWidget {
  const TickBox(this.ticked, {super.key});

  final bool ticked;

  @override
  Widget build(BuildContext context) => Container(
    width: 28,
    height: 28,
    decoration: BoxDecoration(
      color: ticked ? Look.main : null,
      border: Border.all(color: ticked ? Look.main : const Color(0xFF7D8A6C), width: 2),
      borderRadius: BorderRadius.circular(7),
    ),
    child: ticked ? const Icon(Icons.check, size: 20, color: Colors.white) : null,
  );
}

/// The tag colours of the farm in a row. The plus offers the others, and [onPicked] gets that one too.
class TagColours extends StatelessWidget {
  const TagColours(this.colours, {super.key, required this.picked, required this.onPicked});

  final List<String> colours;
  final String picked;
  final ValueChanged<String> onPicked;

  Future<void> _another(BuildContext context) async {
    final colour = await showSheet<String>(
      context,
      title: tr('Another tag colour'),
      builder: (context) => Column(
        children: [
          BoxGrid(
            inRow: 3,
            children: [
              for (final colour in tagColours.keys)
                if (!colours.contains(colour))
                  _Tappable(
                    onTap: () => Navigator.of(context).pop(colour),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
                      child: Column(
                        children: [
                          BlankTag(colour: colour, width: 56),
                          const SizedBox(height: 4),
                          Text(_words(colour), style: Look.strong.copyWith(fontSize: 15)),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Back'))),
        ],
      ),
    );
    if (colour != null) onPicked(colour);
  }

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 3,
    runSpacing: 3,
    children: [
      for (final colour in colours)
        Semantics(
          button: true,
          selected: colour == picked,
          label: tr('{words} tag', {'words': _words(colour)}),
          child: _place(
            picked: colour == picked,
            onTap: () => onPicked(colour),
            child: BlankTag(colour: colour),
          ),
        ),
      if (colours.length < tagColours.length)
        Semantics(
          button: true,
          label: tr('Another tag colour'),
          child: _place(
            onTap: () => _another(context),
            child: const TagOutline(colour: Look.quiet, plus: true),
          ),
        ),
    ],
  );

  Widget _place({bool picked = false, required VoidCallback onTap, required Widget child}) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      width: 36,
      height: 44,
      alignment: Alignment.center,
      decoration: picked
          ? BoxDecoration(
              color: Look.tint,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Look.main, width: 2),
            )
          : null,
      child: child,
    ),
  );

  static String _words(String colour) => capital(tr(colour));
}

/// Boxes of the same width beside each other, and in each row of the same height.
class BoxGrid extends StatelessWidget {
  const BoxGrid({super.key, required this.inRow, this.gap = 8, required this.children});

  final int inRow;
  final double gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var row = 0; row < children.length; row += inRow)
        Padding(
          padding: EdgeInsets.only(top: row == 0 ? 0 : gap),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var at = row; at < row + inRow; at++) ...[
                  if (at > row) SizedBox(width: gap),
                  Expanded(child: at < children.length ? children[at] : const SizedBox()),
                ],
              ],
            ),
          ),
        ),
    ],
  );
}

/// The edge that every choice has, and how it looks when it is picked.
class _Tappable extends StatelessWidget {
  const _Tappable({
    required this.onTap,
    required this.child,
    this.picked = false,
    this.solid = false,
    this.checkbox = false,
  });

  final VoidCallback onTap;
  final Widget child;
  final bool picked, checkbox;

  /// Dark when picked, for one out of a few. Otherwise only a little green.
  final bool solid;

  @override
  Widget build(BuildContext context) => Semantics(
    button: !checkbox,
    checked: checkbox ? picked : null,
    selected: solid && !checkbox ? picked : null,
    child: Material(
      color: !picked ? Look.background : (solid ? Look.main : Look.picked),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: picked ? Look.main : Look.edge),
      ),
      child: InkWell(onTap: onTap, child: child),
    ),
  );
}
