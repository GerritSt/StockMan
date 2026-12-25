import 'package:flutter/material.dart';

import '../../../farm/breed.dart';
import '../../../farm/cattle.dart';
import '../../../farm/details.dart';
import '../../../farm/list/list_animal.dart';
import '../../../farm/list/loads.dart';
import '../../../farm/people.dart';
import '../../../farm/record.dart';
import '../../../words/words.dart';
import '../../farm_scope.dart';
import '../../look/fix_line.dart';
import '../../look/look.dart';
import '../../look/word_button.dart';
import '../../words/detail_words.dart';
import '../animal_facts.dart';
import 'edit_detail.dart';
import 'fix_heading.dart';

/// What an animal is, one line for each detail. Only Add stands there, where something is missing. Fix details
/// shows a Change on every line.
class DetailsSection extends StatefulWidget {
  const DetailsSection(this.animal, {super.key, required this.onFixed, required this.onOpen});

  final Animal animal;

  /// Gives the record, and what was saved in words.
  final void Function(Record record, String said) onFixed;

  /// Called when a line opens, so that an older message goes away.
  final VoidCallback onOpen;

  @override
  State<DetailsSection> createState() => _DetailsSectionState();
}

class _DetailsSectionState extends State<DetailsSection> {
  bool _fixing = false;
  Detail? _open;
  int _hints = 0;

  void _toggle(Detail detail) {
    widget.onOpen();
    setState(() => _open = _open == detail ? null : detail);
  }

  Future<void> _save(Detail detail, Object? to, String said) async {
    final book = FarmScope.of(context).book, id = widget.animal.id;
    final addsBreed = detail == Detail.breed && (widget.animal.breed?.isNotSure ?? true);
    if (detail == Detail.colour) await book.addTagColour(to! as String);
    final record = addsBreed
        ? await book.addBreed(id, Breed.fromData(to)!)
        : await book.fixDetail(id, detail, to);
    if (!mounted) return;
    setState(() => _open = null);
    widget.onFixed(record, said);
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm, id = widget.animal.id;
    final mayFix = farm.has(id) && scope.can(Act.changeHerd);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FixHeading(
          tr('Details'),
          button: tr('Fix details'),
          fixing: _fixing,
          hints: _hints,
          onTap: mayFix
              ? () => setState(() {
                  _fixing = !_fixing;
                  _open = null;
                })
              : null,
        ),
        for (final detail in Detail.values) _line(detail, mayFix),
        AnimalFacts(id),
      ],
    );
  }

  Widget _line(Detail detail, bool mayFix) {
    final farm = FarmScope.of(context).farm, id = widget.animal.id, title = detailTitle(detail);
    final value = detailWords(farm, detail, farm.detail(id, detail));
    final open = mayFix && _open == detail,
        notSure = detail == Detail.breed && widget.animal.breed?.isNotSure == true;
    final button = open
        ? tr('Close')
        : (value == null || notSure) && (_fixing || detail != Detail.colour)
        ? tr('Add')
        : (_fixing ? tr('Change') : null);
    return FixLine(
      onHold: mayFix && !open
          ? () {
              setState(() => _fixing = true);
              _toggle(detail);
            }
          : null,
      onTap: mayFix && !_fixing && !open ? () => setState(() => _hints++) : null,
      open: open
          ? EditDetail(
              key: ValueKey(detail),
              widget.animal,
              detail,
              onSave: (to, said) => _save(detail, to, said),
            )
          : null,
      child: Row(
        children: [
          SizedBox(
            width: 92,
            child: Text(title, style: Look.plain.copyWith(color: Look.quiet)),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value ?? tr('Not known'),
                    style: value == null ? Look.plain.copyWith(color: Look.quiet) : Look.strong,
                  ),
                  if (_inList(detail) case final words? when value == null)
                    Text(tr('Your list says {words}', {'words': words}), style: Look.small),
                ],
              ),
            ),
          ),
          if (mayFix && button != null)
            WordButton(button, label: '$button ${title.toLowerCase()}', onPressed: () => _toggle(detail)),
        ],
      ),
    );
  }

  /// What the farmer's own list said, where the app could not read it.
  String? _inList(Detail detail) =>
      FarmScope.of(context).farm.detailsOf(widget.animal.id)[switch (detail) {
        Detail.kind => Kept.kind,
        Detail.breed => Kept.breed,
        Detail.mother => Kept.mother,
        Detail.colour => Kept.colour,
        Detail.born || Detail.father => null,
      }];
}
