import 'package:flutter/material.dart';

import '../../../farm/cattle.dart';
import '../../../words/words.dart';
import '../../look/choices.dart';
import '../../look/ear_tag.dart';
import '../../look/look.dart';
import '../../words/animal_words.dart';

/// Picks one of [cattle] by its tag. The first few stand there at once, so put the likely ones first.
class FindTag extends StatefulWidget {
  const FindTag(this.cattle, {super.key, required this.picked, required this.onPicked});

  final List<Animal> cattle;

  /// The ID of the animal.
  final String? picked;
  final ValueChanged<String> onPicked;

  @override
  State<FindTag> createState() => _FindTagState();
}

class _FindTagState extends State<FindTag> {
  final _typed = TextEditingController();

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  /// The exact tag first, so that 17 is not taken for 0017.
  List<Animal> get _found {
    final typed = _typed.text.trim().toUpperCase();
    if (typed.isEmpty) {
      final picked = widget.cattle.where((one) => one.id == widget.picked);
      return {...picked, ...widget.cattle}.take(3).toList();
    }
    final found = widget.cattle.where((one) => one.tag.toUpperCase().contains(typed)).toList();
    return [
      ...found.where((one) => one.tag.toUpperCase() == typed),
      ...found.where((one) => one.tag.toUpperCase() != typed),
    ].take(6).toList();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TextField(
        controller: _typed,
        autocorrect: false,
        textCapitalization: TextCapitalization.characters,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(isDense: true, hintText: tr('Type the tag')),
      ),
      const SizedBox(height: 8),
      if (_found.isEmpty)
        Text(tr('Nothing here with this tag'), style: Look.small)
      else
        BoxGrid(inRow: 3, children: [for (final animal in _found) _box(animal)]),
    ],
  );

  Widget _box(Animal animal) {
    final picked = animal.id == widget.picked;
    return Semantics(
      button: true,
      selected: picked,
      child: Material(
        color: Look.background,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: picked ? Look.main : Look.edge, width: picked ? 3 : 1),
        ),
        child: InkWell(
          onTap: () => widget.onPicked(animal.id),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 6),
            child: Column(
              children: [
                EarTag(tag: animal.tag, colour: animal.colour),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(kindWords(animal.kind), style: Look.small.copyWith(color: Look.text)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
