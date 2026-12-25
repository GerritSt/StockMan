import 'package:flutter/material.dart';

import '../../../farm/cattle.dart';
import '../../../farm/farm.dart';
import '../../../farm/groups.dart';
import '../../../words/words.dart';
import '../../farm_scope.dart';
import '../../look/ear_tag.dart';
import '../../look/look.dart';
import '../../look/popup.dart';
import '../../together/camp_of.dart';
import '../../words/animal_words.dart';
import '../../words/group_words.dart';

/// The cattle that can have a calf. One that is missing can't be seen with a calf.
List<Animal> mothersOf(Farm farm) => _present(farm, const {'cow', 'heifer'});
List<Animal> fathersOf(Farm farm) => _present(farm, const {'bull'});

List<Animal> _present(Farm farm, Set<String> kinds) => [
  for (final animal in farm.cattle)
    if (kinds.contains(animal.kind) && !animal.isMissing) animal,
];

/// Lets someone pick the mother or the father out of [cattle], by looking or by typing its tag. Null when it
/// was closed.
Future<String?> pickParent(BuildContext context, {required String title, required List<Animal> cattle}) =>
    showPopupWithPad(context, builder: (_) => _PickParent(title, cattle));

class _PickParent extends StatefulWidget {
  const _PickParent(this.title, this.cattle);

  final String title;
  final List<Animal> cattle;

  @override
  State<_PickParent> createState() => _PickParentState();
}

class _PickParentState extends State<_PickParent> {
  final _typed = TextEditingController();

  /// More than this is quicker to find by typing.
  static const _atMost = 60;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  /// The exact tag comes first, so that 17 is not taken for 0017.
  List<Animal> get _found {
    final typed = _typed.text.trim().toUpperCase();
    final found = widget.cattle.where((animal) => animal.tag.toUpperCase().contains(typed)).toList();
    return [...found.where((one) => one.tag == typed), ...found.where((one) => one.tag != typed)];
  }

  @override
  Widget build(BuildContext context) {
    final found = _found, more = found.length - _atMost;
    return Popup(
      top: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Look.side, 6, 4, 6),
            child: Row(
              children: [
                Expanded(child: Text(widget.title, style: Look.heading.copyWith(fontSize: 20))),
                IconButton(
                  tooltip: tr('Close'),
                  color: Look.main,
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Look.line),
          Padding(
            padding: const EdgeInsets.fromLTRB(Look.boxSide, 10, Look.boxSide, 10),
            child: TextField(
              controller: _typed,
              autocorrect: false,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(isDense: true, hintText: tr('Tag number')),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final animal in found.take(_atMost))
            ParentRow(animal, onTap: () => Navigator.of(context).pop(animal.id)),
          if (found.isEmpty) _Line(tr('Nothing here with this tag')),
          if (more > 0) _Line(tr('{more} more. Type the tag to find one.', {'more': more})),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.words);

  final String words;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20),
    child: Text(words, style: Look.small),
  );
}

/// One animal with its tag, what it is, its group and its camp.
class ParentRow extends StatelessWidget {
  const ParentRow(this.animal, {super.key, this.onTap, this.boxed = false});

  final Animal animal;
  final VoidCallback? onTap;

  /// On the page itself, instead of a row in the list.
  final bool boxed;

  @override
  Widget build(BuildContext context) {
    final farm = FarmScope.of(context).farm;
    final group = animal.group == null ? null : farm.group(animal.group!);
    return ListTile(
      contentPadding: boxed ? EdgeInsets.zero : const EdgeInsets.fromLTRB(Look.boxSide, 4, 8, 4),
      horizontalTitleGap: boxed ? 10 : 24,
      shape: boxed ? const Border() : null,
      leading: EarTag(tag: animal.tag, colour: animal.colour, width: boxed ? 46 : 50),
      title: Text(animalWords(animal.kind, animal.breed?.name ?? '')),
      subtitle: Wrap(
        spacing: 6,
        children: [
          Text(group == null ? tr('No group yet') : groupTitle(group.name)),
          if (group != null) CampOf(group),
        ],
      ),
      onTap: onTap,
    );
  }
}
