import 'package:flutter/material.dart';

import '../../farm/jobs/condition.dart';
import '../../farm/jobs/job.dart';
import '../../farm/record.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/look.dart';
import '../words/day_words.dart';
import '../words/job_words.dart';

/// What can be picked for one job of an animal, and what is asked after that: a due month after Pregnant,
/// and a place and a note after Check again.
///
/// It saves nothing. The popup keeps [picked] and has one Save for everything.
class JobChoices extends StatelessWidget {
  const JobChoices(this.job, this.picked, {super.key, required this.onPicked});

  final Job job;

  /// Empty while nothing is picked.
  final Data picked;
  final ValueChanged<Data> onPicked;

  void _pick(Part part, Object value) {
    // A second tap lets go again.
    final same = picked[part.name] == value;
    if (part == job.parts.first) return onPicked(same ? const {} : {part.name: value});
    _add(part, same ? null : value);
  }

  void _add(Part part, Object? value) => onPicked({
    for (final MapEntry(:key, value: old) in picked.entries)
      if (key != part.name) key: old,
    part.name: ?value,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [for (final part in job.asked(picked)) ?_part(context, part)],
  );

  Widget? _part(BuildContext context, Part part) => switch (part.asks) {
    Asks.choice => Choices<Object>(
      {for (final choice in part.choices) choice: choiceWords(job.id, choice)},
      small: job is Condition ? {1: tr('Thin'), 5: tr('Fat')} : const {},
      picked: picked[part.name],
      onPicked: (value) => _pick(part, value),
    ),
    Asks.month => _month(context, part),
    Asks.note => TextFormField(
      initialValue: picked[part.name] as String?,
      maxLength: 80,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(isDense: true, hintText: tr('Note'), counterText: ''),
      onChanged: (note) => _add(part, note.trim().isEmpty ? null : note.trim()),
    ),
    Asks.weight || Asks.bottle || Asks.mark => null,
  };

  /// The next nine months, and the one that was picked before.
  Widget _month(BuildContext context, Part part) {
    final now = DateTime.parse(FarmScope.of(context).book.today.text);
    final months = {
      ?picked[part.name] as String?,
      for (var i = 0; i < 10; i++) Day.of(DateTime(now.year, now.month + i)).text.substring(0, 7),
    }.toList()..sort();
    return DropdownButtonFormField<String?>(
      value: picked[part.name] as String?,
      isExpanded: true,
      decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.fromLTRB(12, 12, 4, 12)),
      style: Look.plain,
      items: [
        DropdownMenuItem(child: Text(tr('Due month not known'))),
        for (final month in months)
          DropdownMenuItem(value: month, child: Text(tr('Due {month}', {'month': monthWords(month)}))),
      ],
      onChanged: (month) => _add(part, month),
    );
  }
}

extension JobParts on Job {
  /// The name under which it saves what is asked, such as a weight. Null when the job does not ask that.
  String? partFor(Asks asks) => parts.where((part) => part.asks == asks).firstOrNull?.name;

  /// Whether the farmer picks something, instead of typing or giving it.
  bool get isPicked => partFor(Asks.choice) != null;
}
