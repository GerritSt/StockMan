import 'package:flutter/material.dart';

import '../../farm/breed.dart';
import '../../farm/cattle.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/look.dart';
import '../words/animal_words.dart';
import '../words/problem_words.dart';
import 'pick_breed.dart';

/// What a new animal is, besides its tag. It stays the same for the next one until the farmer changes it.
class AnimalDetails {
  const AnimalDetails({this.kind = 'cow', this.colour = 'blue', this.breed});

  final String kind, colour;
  final Breed? breed;

  AnimalDetails copyWith({String? kind, String? colour, Breed? breed}) =>
      AnimalDetails(kind: kind ?? this.kind, colour: colour ?? this.colour, breed: breed ?? this.breed);

  NewAnimal withTag(String tag, {String? group}) =>
      NewAnimal(tag: tag, colour: colour, kind: kind, breed: breed, group: group);

  /// Bonsmara cow, blue tag.
  String get words => '${animalWords(kind, breed?.name ?? '')}, $colour tag';
}

/// Kind, breed and tag colour below each other, for a sheet.
class DetailsForm extends StatelessWidget {
  const DetailsForm(this.details, {super.key, required this.onChanged});

  final AnimalDetails details;
  final ValueChanged<AnimalDetails> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Kind', style: Look.heading),
      const SizedBox(height: 6),
      PickKind(details, onChanged: onChanged),
      const SizedBox(height: 12),
      Text('Breed', style: Look.heading),
      const SizedBox(height: 6),
      PickBreedButton(details, onChanged: onChanged),
      const SizedBox(height: 12),
      Text('Tag colour', style: Look.heading),
      const SizedBox(height: 6),
      PickTagColour(details, onChanged: onChanged),
      const SizedBox(height: 14),
    ],
  );
}

/// Cow, Heifer, Bull, Steer or Calf.
class PickKind extends StatelessWidget {
  const PickKind(this.details, {super.key, required this.onChanged});

  final AnimalDetails details;
  final ValueChanged<AnimalDetails> onChanged;

  @override
  Widget build(BuildContext context) => Choices(
    {for (final kind in animalKinds) kind: kindWords(kind)},
    picked: details.kind,
    onPicked: (kind) => onChanged(details.copyWith(kind: kind)),
  );
}

/// Shows the breed and opens the sheet to pick one. With a [title] in the button, for a page without
/// headings.
class PickBreedButton extends StatelessWidget {
  const PickBreedButton(this.details, {super.key, this.title, required this.onChanged});

  final AnimalDetails details;
  final String? title;
  final ValueChanged<AnimalDetails> onChanged;

  Future<void> _pick(BuildContext context) async {
    final breed = await pickBreed(context, now: details.breed);
    if (breed != null) onChanged(details.copyWith(breed: breed));
  }

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: () => _pick(context),
    style: OutlinedButton.styleFrom(padding: const EdgeInsets.fromLTRB(12, 5, 6, 5)),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null) Text(title!, style: Look.small.copyWith(height: 1.2)),
              Text(
                details.breed == null ? 'Choose' : breedWords(details.breed!),
                style: Look.heading.copyWith(height: 1.2),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right),
      ],
    ),
  );
}

/// The tag colours of the farm. One that is added with the plus stays for the next time.
class PickTagColour extends StatelessWidget {
  const PickTagColour(this.details, {super.key, required this.onChanged});

  final AnimalDetails details;
  final ValueChanged<AnimalDetails> onChanged;

  Future<void> _picked(BuildContext context, String colour) async {
    final say = ScaffoldMessenger.of(context), book = FarmScope.of(context).book;
    onChanged(details.copyWith(colour: colour));
    try {
      await book.addTagColour(colour);
    } catch (problem) {
      say.showSnackBar(SnackBar(content: Text(problemWords(problem))));
    }
  }

  @override
  Widget build(BuildContext context) => TagColours(
    FarmScope.of(context).farm.tagColours,
    picked: details.colour,
    onPicked: (colour) => _picked(context, colour),
  );
}
