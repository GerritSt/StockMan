import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/record.dart';
import '../farm_scope.dart';
import '../herd/typed_tag.dart';
import '../look/choices.dart';
import '../look/ear_tag.dart';
import '../look/look.dart';
import '../look/number_pad.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../words/animal_words.dart';

/// Gives a tag to an animal that lost its own to another one.
Future<void> openFirstTag(BuildContext context, String animalId) =>
    showPopupWithPad(context, builder: (_) => _FirstTag(animalId));

/// The tag that this animal had before, so that people know which one is meant. Null when it never had one.
String? lastTag(Farm farm, String animal) =>
    farm.changes(animal, What.tag).map((one) => one.to as String?).where((tag) => tag != '').lastOrNull;

class _FirstTag extends StatefulWidget {
  const _FirstTag(this.animalId);

  final String animalId;

  @override
  State<_FirstTag> createState() => _FirstTagState();
}

class _FirstTagState extends State<_FirstTag> {
  final _typed = ValueNotifier('');

  /// Null until another one is picked than the animal has.
  String? _colour;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Future<void> _save(String colour) async {
    final book = FarmScope.of(context).book, page = Navigator.of(context), tag = _typed.value;
    final messenger = ScaffoldMessenger.maybeOf(context);
    await book.addTagColour(colour);
    await book.changeTag(widget.animalId, tag: tag, colour: colour);
    messenger?.showSnackBar(SnackBar(content: Text('$tag is saved')));
    if (page.mounted) page.pop();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _typed,
    builder: (context, tag, _) {
      final farm = FarmScope.of(context).farm, animal = farm.animal(widget.animalId);
      // Someone else may have answered that it is one animal after all.
      if (animal == null || !farm.has(animal.id)) return const SizedBox.shrink();
      final colour = _colour ?? animal.colour, before = lastTag(farm, animal.id);
      final inHerd = farm.cattle.any((other) => other.tag == tag);
      final warning = inHerd ? '$tag is already in the herd' : tagWarning(farm, tag);
      return Popup(
        top: AnimalTop(
          tag: tag,
          colour: colour,
          title: 'First tag',
          lines: [
            Text(
              [
                animalWords(animal.kind, animal.breed?.name ?? ''),
                if (before != null) 'was $before',
              ].join(', '),
              style: Look.small,
            ),
            if (tag.isNotEmpty && warning.isNotEmpty)
              Text(
                warning,
                style: Look.small.copyWith(color: Look.warning, fontWeight: FontWeight.w700),
              ),
          ],
        ),
        pad: NumberPad.tag(
          typed: _typed,
          button: SaveButton(
            tag.isEmpty ? 'Type a tag' : 'Save tag $tag',
            onSave: tag.isEmpty || inHerd ? null : () => _save(colour),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
          child: TagColours(
            {...farm.tagColours, colour}.where(tagColours.containsKey).toList(),
            picked: colour,
            onPicked: (picked) => setState(() => _colour = picked),
          ),
        ),
      );
    },
  );
}
