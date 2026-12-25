import 'package:flutter/material.dart';

import '../../words/words.dart';
import 'look.dart';

/// StockMan's own keys, large enough for a thumb at the crush.
///
/// What is typed stands in [typed], outside the pad. So a key counts at once, also when the page has not
/// been drawn again since the last one, or has just emptied it for the next animal.
class NumberPad extends StatefulWidget {
  /// For an ear tag: numbers, letters and a dash, at most 8.
  const NumberPad.tag({super.key, required this.typed, this.button}) : letters = true;

  /// For a weight or a dose: at most four numbers, and one more after the point.
  const NumberPad.number({super.key, required this.typed, this.button}) : letters = false;

  final ValueNotifier<String> typed;
  final bool letters;

  /// The button below the keys, such as Save.
  final Widget? button;

  @override
  State<NumberPad> createState() => _NumberPadState();
}

class _NumberPadState extends State<NumberPad> {
  static final _tag = RegExp(r'^[0-9A-Z-]{0,8}$');
  static final _number = RegExp(r'^\d{0,4}(\.\d?)?$');

  bool _abc = false;

  @override
  void initState() {
    super.initState();
    widget.typed.addListener(_numbersAgain);
  }

  @override
  void dispose() {
    widget.typed.removeListener(_numbersAgain);
    super.dispose();
  }

  /// After a tag such as B-04 is taken, the next one starts with numbers again.
  void _numbersAgain() {
    if (_abc && widget.typed.value.isEmpty) setState(() => _abc = false);
  }

  void _type(String key) {
    final next = widget.typed.value + key;
    if ((widget.letters ? _tag : _number).hasMatch(next)) widget.typed.value = next;
  }

  void _delete() {
    final now = widget.typed.value;
    if (now.isNotEmpty) widget.typed.value = now.substring(0, now.length - 1);
  }

  void _switch() => setState(() => _abc = !_abc);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (_abc)
        ..._rows(7, [
          for (final letter in 'ABCDEFGHIJKLMNOPQRSTUVWXYZ-'.split('')) _letter(letter),
          _Key(
            onTap: _switch,
            child: const Text('123', style: _word),
          ),
        ])
      else
        ..._rows(3, [
          for (final number in '123456789'.split('')) _letter(number),
          widget.letters
              ? _Key(
                  onTap: _switch,
                  child: const Text('ABC', style: _word),
                )
              : _letter('.'),
          _letter('0'),
          _Key(
            onTap: _delete,
            child: Icon(Icons.backspace_outlined, semanticLabel: tr('Delete')),
          ),
        ]),
      if (widget.button != null)
        DecoratedBox(
          decoration: const BoxDecoration(border: Border(top: _line)),
          child: Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 10), child: widget.button),
        ),
    ],
  );

  Widget _letter(String key) => _Key(
    onTap: () => _type(key),
    child: Text(
      key,
      style: TextStyle(fontSize: _abc ? 20 : 25, fontWeight: FontWeight.w500),
    ),
  );

  List<Widget> _rows(int wide, List<Widget> keys) => [
    for (var at = 0; at < keys.length; at += wide)
      Row(children: [for (final key in keys.sublist(at, at + wide)) Expanded(child: key)]),
  ];
}

const _line = BorderSide(color: Look.line);
const _word = TextStyle(fontSize: 18, fontWeight: FontWeight.w500);

/// One key. It counts when the finger comes down, so a quick or slipping tap is not lost.
class _Key extends StatefulWidget {
  const _Key({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  State<_Key> createState() => _KeyState();
}

class _KeyState extends State<_Key> {
  bool _down = false;

  /// The pad may be gone already, when the key closed something.
  void _up() {
    if (mounted) setState(() => _down = false);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    onTap: widget.onTap,
    child: Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) {
        widget.onTap();
        setState(() => _down = true);
      },
      onPointerUp: (_) => _up(),
      onPointerCancel: (_) => _up(),
      child: Container(
        // Lower on a small phone, so that what is typed stays in view.
        height: MediaQuery.sizeOf(context).height > 640 ? 47 : 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _down ? const Color(0xFFE4E9DA) : const Color(0xFFFBFCF9),
          border: const Border(top: _line, right: _line),
        ),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: Look.text),
          // The keys are large already. Larger text would not fit in them.
          child: MediaQuery.withNoTextScaling(child: widget.child),
        ),
      ),
    ),
  );
}
