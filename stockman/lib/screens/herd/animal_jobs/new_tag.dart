import 'package:flutter/material.dart' hide FormField;

import '../../../farm/cattle.dart';
import '../../../farm/farm.dart';
import '../../../words/words.dart';
import '../../farm_scope.dart';
import '../../look/choices.dart';
import '../../look/ear_tag.dart';
import '../../look/form_rows.dart';
import '../../look/look.dart';
import '../../look/number_pad.dart';
import '../typed_tag.dart';
import 'job_form.dart';

/// Gives an animal another ear tag, or the first one when it has none. Its history stays with it.
class NewTagForm extends StatefulWidget {
  const NewTagForm(this.card, {super.key});

  final OnCard card;

  @override
  State<NewTagForm> createState() => _NewTagFormState();
}

class _NewTagFormState extends State<NewTagForm> {
  final _typed = ValueNotifier('');

  /// Null until another one is picked than the animal has.
  String? _colour;

  /// What happened to the old tag.
  String? _reason;

  Animal get _animal => widget.card.animal;
  bool get _isFirst => _animal.tag.isEmpty;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Future<void> _save(String colour) async {
    final book = FarmScope.of(context).book, tag = _typed.value, who = widget.card.who;
    await book.addTagColour(colour);
    final record = await book.changeTag(_animal.id, tag: tag, colour: colour, reason: _reason);
    if (mounted) {
      widget.card.onSaved(
        record,
        _isFirst ? tr('{tag} is saved', {'tag': tag}) : tr('{who} is now {tag}', {'who': who, 'tag': tag}),
      );
    }
  }

  String? _missing(Farm farm, String tag) {
    if (tag.isEmpty) return tr('Type the new number');
    if (tag == _animal.tag) return tr('This is the same number');
    if (farm.tagInUse(tag)) return tr('{tag} is already in the herd', {'tag': tag});
    if (farm.tagHasLeft(tag)) return tr('{tag} left the herd, use another', {'tag': tag});
    return _isFirst || _reason != null ? null : tr('Choose what happened to {tag}', {'tag': _animal.tag});
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _typed,
    builder: (context, tag, _) {
      final farm = FarmScope.of(context).farm, colour = _colour ?? _animal.colour;
      return JobForm(
        widget.card,
        title: _isFirst ? tr('First tag') : tr('New tag'),
        filledIn: tag.isNotEmpty || _colour != null || _reason != null,
        missing: _missing(farm, tag),
        button: _isFirst
            ? tr('Save tag {tag}', {'tag': tag})
            : tr('Give {tag} the tag {tag2}', {'tag': _animal.tag, 'tag2': tag}),
        onSave: () => _save(colour),
        withKeys: (button) => NumberPad.tag(typed: _typed, button: button),
        children: [
          FormLine(
            tr('New number'),
            warning: tag.isEmpty ? null : _lookTwice(farm, tag),
            child: Align(
              alignment: Alignment.centerLeft,
              child: tag.isEmpty
                  ? const TagOutline(colour: Look.quiet, width: 56, line: 2)
                  : EarTag(tag: tag, colour: colour, width: 56),
            ),
          ),
          if (!_isFirst)
            FormLine(
              tr('Old tag'),
              child: Choices<String>(
                {'Lost': tr('Lost'), 'Damaged': tr('Damaged'), 'Wrong': tr('Wrong')},
                picked: _reason,
                onPicked: (reason) => setState(() => _reason = reason),
              ),
            ),
          FormLine(
            tr('Colour'),
            child: TagColours(
              {...farm.tagColours, colour}.where(tagColours.containsKey).toList(),
              picked: colour,
              onPicked: (picked) => setState(() => _colour = picked),
            ),
          ),
        ],
      );
    },
  );

  /// A tag that looks like another one, or that another animal had before.
  String? _lookTwice(Farm farm, String tag) {
    final alike = tagWarning(farm, tag, except: _animal.tag);
    final had = [
      for (final other in farm.cattle)
        if (other.id != _animal.id && farm.oldTags(other.id).contains(tag)) other.tag,
    ];
    return [
      if (alike.isNotEmpty) alike,
      if (had.isNotEmpty) tr('{had} had this number before', {'had': had.join(', ')}),
    ].join('\n').nullIfEmpty;
  }
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}
