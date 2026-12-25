import 'package:flutter/material.dart';

import '../../../farm/breed.dart';
import '../../../words/words.dart';
import '../../look/look.dart';
import '../../look/word_button.dart';
import '../../words/animal_words.dart';

/// The breed of a calf as it follows from its parents, with a button for when it is something else.
class CalfBreed extends StatelessWidget {
  const CalfBreed(
    this.breed, {
    super.key,
    required this.mother,
    required this.father,
    required this.byHand,
    required this.onChange,
  });

  final Breed? breed, mother, father;

  /// Someone chose it, so it is not worked out from the parents any more.
  final bool byHand;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 4,
    children: [
      if (breed case final breed? when !breed.isNotSure) _Bar(breed),
      Text(_words(breed) ?? tr('Not known yet'), style: Look.heading),
      if (!byHand) ...[
        _parent(tr('Mother'), mother),
        _parent(tr('Father'), father),
        Text(tr('Half of each share'), style: Look.small),
      ],
      const SizedBox(height: 2),
      Align(
        alignment: Alignment.centerRight,
        child: WordButton(tr('Change'), label: tr('Change breed'), onPressed: onChange),
      ),
    ],
  );

  static String? _words(Breed? breed) => breed == null ? null : breedWords(breed);

  Widget _parent(String title, Breed? breed) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 10,
    children: [
      Text(title, style: Look.small),
      Expanded(
        child: Text(_words(breed) ?? tr('Not known'), style: Look.small.copyWith(color: Look.text)),
      ),
    ],
  );
}

/// Each breed as long as its share. It can show a sixteenth, which the eight parts can't.
class _Bar extends StatelessWidget {
  const _Bar(this.breed);

  final Breed breed;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(6),
    child: SizedBox(
      height: 12,
      child: Row(
        spacing: 2,
        children: [
          for (final (index, part) in breed.parts.indexed)
            Expanded(
              flex: part.share * 1000 ~/ part.of,
              child: ColoredBox(
                color: part.name == null ? Look.notKnown : Look.shares[index % Look.shares.length],
                child: const SizedBox.expand(),
              ),
            ),
        ],
      ),
    ),
  );
}
