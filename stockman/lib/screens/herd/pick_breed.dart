import 'package:flutter/material.dart';

import '../../farm/breed.dart';
import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/ear_tag.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/word_button.dart';
import '../words/animal_words.dart';
import 'eighths.dart';

/// Asks for a breed and gives it back. Null when someone cancels. The page that asks saves it.
Future<Breed?> pickBreed(BuildContext context, {Breed? now, String? title}) async {
  final eighths = Eighths.of(now);
  final breed = await showSheet<Breed>(
    context,
    title: title ?? tr('Breed'),
    corner: ListenableBuilder(
      listenable: eighths,
      builder: (_, _) => Visibility.maintain(
        visible: eighths.value.isNotEmpty,
        child: WordButton(tr('Clear'), onPressed: eighths.clear),
      ),
    ),
    builder: (_) => _BreedSheet(eighths),
  );
  return breed;
}

/// The breeds that farmers in South Africa name most. A farm can type any other one.
const commonBreeds = [
  'Afrikaner',
  'Angus',
  'Beefmaster',
  'Bonsmara',
  'Brahman',
  'Brangus',
  'Charolais',
  'Drakensberger',
  'Hereford',
  'Limousin',
  'Nguni',
  'Santa Gertrudis',
  'Simbra',
  'Simmentaler',
  'Sussex',
];

class _BreedSheet extends StatelessWidget {
  const _BreedSheet(this.eighths);

  final Eighths eighths;

  /// Those of this herd are offered first. A new farm starts with four that are seen a lot.
  static List<String> _quick(Farm farm) =>
      farm.breeds.isEmpty ? const ['Bonsmara', 'Nguni', 'Angus', 'Brahman'] : farm.breeds.take(6).toList();

  Future<void> _another(BuildContext context, List<String> quick) async {
    final others = {
      ...FarmScope.of(context).farm.breeds,
      ...commonBreeds,
    }.where((breed) => !quick.contains(breed) && !eighths.value.containsKey(breed)).toList();
    final breed = await showSheet<String>(
      context,
      title: tr('Another breed'),
      builder: (_) => _AnotherBreed(others),
    );
    if (breed != null) eighths.add(breed);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: eighths,
    builder: (context, _) {
      final parts = eighths.value, breed = eighths.breed;
      final quick = _quick(FarmScope.of(context).farm);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Bar(parts),
          const SizedBox(height: 10),
          for (final (index, name) in parts.keys.indexed) _part(name, _colour(name, index)),
          if (eighths.canAdd) ...[
            const SizedBox(height: 10),
            Text(parts.isEmpty ? tr('Tap a breed') : tr('Add a breed'), style: Look.heading),
            const SizedBox(height: 6),
            BoxGrid(
              inRow: 3,
              children: [
                for (final breed in quick)
                  if (!parts.containsKey(breed)) _Name(breed, () => eighths.add(breed)),
                _Name(tr('Another'), () => _another(context, quick)),
                if (!parts.containsKey(null))
                  _Name(parts.isEmpty ? tr('Not sure') : tr('Not known'), () => eighths.add(null)),
              ],
            ),
          ],
          const SizedBox(height: 14),
          FilledButton(
            onPressed: breed == null ? null : () => Navigator.of(context).pop(breed),
            child: Text(
              breed == null
                  ? tr('Tap a breed')
                  : (breed.isNotSure
                        ? tr('Save as not sure')
                        : tr('Use {breed}', {'breed': breedWords(breed)})),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 4),
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Cancel'))),
        ],
      );
    },
  );

  /// One breed with its share, and a button for one part less and one part more.
  Widget _part(String? name, Color colour) {
    final parts = eighths.value[name]!, words = name ?? tr('Not known');
    return Row(
      children: [
        _Part(colour, size: 16),
        const SizedBox(width: 10),
        Expanded(child: Text(words, style: Look.heading)),
        Text(
          parts == 8 ? tr('All') : _share(parts),
          style: Look.heading.copyWith(fontSize: parts == 8 ? 16 : 22),
        ),
        const SizedBox(width: 6),
        IconButton.outlined(
          tooltip: tr('Less {words}', {'words': words}),
          onPressed: parts == 8 ? null : () => eighths.less(name),
          icon: const Icon(Icons.remove),
        ),
        IconButton.outlined(
          tooltip: tr('More {words}', {'words': words}),
          onPressed: parts == 8 ? null : () => eighths.more(name),
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }

  static String _share(int parts) {
    final part = BreedPart(null, parts, 8);
    return shareWords(part.share, part.of);
  }
}

Color _colour(String? breed, int index) => breed == null ? Look.notKnown : Look.shares[index];

/// The animal as eight parts in a row, in the colour of each breed.
class _Bar extends StatelessWidget {
  const _Bar(this.parts);

  final Map<String?, int> parts;

  @override
  Widget build(BuildContext context) {
    final colours = [
      for (final (index, MapEntry(key: breed, value: n)) in parts.entries.indexed)
        for (var i = 0; i < n; i++) _colour(breed, index),
    ];
    return Row(
      spacing: 3,
      children: [for (var i = 0; i < 8; i++) Expanded(child: _Part(colours.elementAtOrNull(i), size: 42))],
    );
  }
}

/// One coloured part, or an empty place for one.
class _Part extends StatelessWidget {
  const _Part(this.colour, {required this.size});

  final Color? colour;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: colour == null
        ? const CustomPaint(painter: _EmptyPart())
        : DecoratedBox(
            decoration: BoxDecoration(color: colour, borderRadius: BorderRadius.circular(size / 7)),
          ),
  );
}

class _EmptyPart extends CustomPainter {
  const _EmptyPart();

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(6));
    final pen = Paint()
      ..color = Look.edge
      ..style = PaintingStyle.stroke;
    canvas.drawPath(dashes(Path()..addRRect(box), dash: 3, gap: 3), pen);
  }

  @override
  bool shouldRepaint(_EmptyPart old) => false;
}

/// A button with the name of a breed. A long name gets smaller rather than broken in two.
class _Name extends StatelessWidget {
  const _Name(this.name, this.onTap);

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onTap,
    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6)),
    child: FittedBox(fit: BoxFit.scaleDown, child: Text(name)),
  );
}

/// All other breeds, and a line to type one that is not there.
class _AnotherBreed extends StatefulWidget {
  const _AnotherBreed(this.breeds);

  final List<String> breeds;

  @override
  State<_AnotherBreed> createState() => _AnotherBreedState();
}

class _AnotherBreedState extends State<_AnotherBreed> {
  final _typed = TextEditingController();

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _use() {
    final name = _typed.text.trim();
    if (name.isEmpty) return;
    // The same breed is not made twice because of a small letter.
    final known = {...FarmScope.of(context).farm.breeds, ...commonBreeds};
    final same = known.where((breed) => breed.toLowerCase() == name.toLowerCase()).firstOrNull;
    Navigator.of(context).pop(same ?? '${name[0].toUpperCase()}${name.substring(1)}');
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      BoxGrid(
        inRow: 2,
        gap: 6,
        children: [for (final breed in widget.breeds) _Name(breed, () => Navigator.of(context).pop(breed))],
      ),
      const SizedBox(height: 12),
      Row(
        spacing: 6,
        children: [
          Expanded(
            child: TextField(
              controller: _typed,
              maxLength: 24,
              textCapitalization: TextCapitalization.words,
              onSubmitted: (_) => _use(),
              decoration: InputDecoration(hintText: tr('Or type the breed'), counterText: ''),
            ),
          ),
          OutlinedButton(onPressed: _use, child: Text(tr('Use'))),
        ],
      ),
      const SizedBox(height: 8),
      TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Back'))),
    ],
  );
}
