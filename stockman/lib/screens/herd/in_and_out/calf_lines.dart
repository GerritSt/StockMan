import 'package:flutter/material.dart' hide FormField;

import '../../../farm/farm.dart';
import '../../../farm/in_and_out.dart';
import '../../../farm/jobs/weigh.dart';
import '../../../words/words.dart';
import '../../farm_scope.dart';
import '../../look/choices.dart';
import '../../look/form_rows.dart';
import '../../look/look.dart';
import '../../look/word_button.dart';
import '../animal_details.dart';
import '../typed_tag.dart';

/// One calf while it is filled in.
class CalfOnPage {
  /// Tells [onChanged] about every letter that is typed.
  CalfOnPage(VoidCallback onChanged) {
    typedTag.addListener(onChanged);
    typedWeight.addListener(onChanged);
  }

  final typedTag = TextEditingController(), typedWeight = TextEditingController();

  /// Null until someone says it.
  String? sex;
  bool bornDead = false;

  /// Empty as long as it is that of the mother.
  String colour = '';

  /// A calf that was born dead gets no tag.
  String get tag => bornDead ? '' : typedTag.text.trim().toUpperCase();
  bool get isEmpty => sex == null && !bornDead && typedTag.text.isEmpty && typedWeight.text.isEmpty;

  /// The weight in whole grams, or null when nothing readable was typed.
  int? get grams => Weigh.gramsFrom(typedWeight.text);

  /// What still has to be filled in or put right. [others] are the tags of the other calves.
  String? missing(Farm farm, {required bool alone, required Iterable<String> others}) {
    if (sex == null) return alone ? tr('Choose heifer or bull') : tr('Choose the sex of each calf');
    if (bornDead) return null;
    if (tagRefused(farm, tag, others: others) case final refused?) return refused;
    return typedWeight.text.trim().isNotEmpty && grams == null ? tr('Check the weight') : null;
  }

  NewCalf get toSave =>
      NewCalf(sex: sex!, bornDead: bornDead, tag: tag, colour: colour, grams: bornDead ? null : grams);

  void dispose() {
    typedTag.dispose();
    typedWeight.dispose();
  }
}

/// What is asked about one calf.
class CalfLines extends StatelessWidget {
  const CalfLines(
    this.calf, {
    super.key,
    this.number,
    this.onRemove,
    required this.motherColour,
    required this.onChanged,
  });

  final CalfOnPage calf;

  /// Which one it is, when there are more.
  final int? number;
  final VoidCallback? onRemove;

  /// A calf gets the colour of its mother's tag, until someone picks another.
  final String motherColour;
  final VoidCallback onChanged;

  void _change(VoidCallback what) {
    what();
    onChanged();
  }

  /// No calf weighs this much at birth. It only warns, for a comma that was forgotten.
  static const _veryHeavy = 80000;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (number != null) _heading(),
      FormLine(
        tr('Calf'),
        child: Column(
          spacing: 6,
          children: [
            Choices(
              {NewCalf.female: tr('Heifer'), NewCalf.male: tr('Bull')},
              picked: calf.sex,
              onPicked: (sex) => _change(() => calf.sex = sex),
            ),
            Choices(
              {false: tr('Alive'), true: tr('Born dead')},
              picked: calf.bornDead,
              onPicked: (dead) => _change(() => calf.bornDead = dead),
            ),
          ],
        ),
      ),
      if (!calf.bornDead) ...[
        FormField(
          tr('Tag'),
          calf.typedTag,
          most: 8,
          capitals: true,
          hint: tr('Later, if no tag yet'),
          warning: _tagWarning(FarmScope.of(context).farm),
        ),
        if (calf.tag.isNotEmpty)
          FormLine(
            tr('Tag colour'),
            child: PickTagColour(
              AnimalDetails(colour: calf.colour.isEmpty ? motherColour : calf.colour),
              onChanged: (details) => _change(() => calf.colour = details.colour),
            ),
          ),
        FormField(
          tr('Weight'),
          calf.typedWeight,
          most: 6,
          number: true,
          unit: tr('kg, if weighed'),
          warning: (calf.grams ?? 0) > _veryHeavy ? tr('Very heavy for a calf. Read the scale again.') : null,
        ),
      ],
    ],
  );

  String? _tagWarning(Farm farm) {
    if (calf.tag.isEmpty) return null;
    final refused = tagRefused(farm, calf.tag), similar = tagWarning(farm, calf.tag);
    return refused ?? (similar.isEmpty ? null : similar);
  }

  Widget _heading() => Container(
    constraints: const BoxConstraints(minHeight: 52),
    padding: const EdgeInsets.only(left: Look.boxSide, right: 6),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Look.line)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(tr('Calf {number}', {'number': number}), style: Look.heading.copyWith(fontSize: 18)),
        ),
        if (onRemove != null)
          WordButton(
            tr('Remove'),
            label: tr('Remove calf {number}', {'number': number}),
            onPressed: onRemove,
          ),
      ],
    ),
  );
}
