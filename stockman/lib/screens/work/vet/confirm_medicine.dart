import 'package:flutter/material.dart';

import '../../../farm/cattle.dart';
import '../../../words/words.dart';
import '../../farm/pick_cattle.dart';
import '../../look/look.dart';
import '../../look/popup.dart';
import '../../words/count_words.dart';

/// Asks once more before medicine is written down, the same as for a dose that the farmer gives. [until] is
/// the last day without slaughter, in words.
Future<bool> confirmVetMedicine(
  BuildContext context, {
  required List<Animal> cattle,
  required String medicine,
  required String vet,
  required String until,
}) async {
  final who = cattle.length == 1 && cattle.single.tag.isNotEmpty
      ? cattle.single.tag
      : cattleWords(cattle.length);
  final sure = await showSheet<bool>(
    context,
    title: tr('Medicine given to {who}?', {'who': who}),
    builder: (sheet) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TagsOf(cattle),
        const SizedBox(height: 10),
        for (final (name, value) in [
          (tr('Medicine'), medicine),
          (tr('Given by'), vet),
          (tr('No slaughter'), until),
        ])
          Container(
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Look.line)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Text(name, style: Look.plain.copyWith(color: Look.quiet)),
                ),
                Expanded(flex: 3, child: Text(value, style: Look.strong)),
              ],
            ),
          ),
        const SizedBox(height: 14),
        FilledButton(onPressed: () => Navigator.of(sheet).pop(true), child: Text(tr('Yes, save the visit'))),
        const SizedBox(height: 4),
        TextButton(onPressed: () => Navigator.of(sheet).pop(), child: Text(tr('Not yet'))),
      ],
    ),
  );
  return sure ?? false;
}
