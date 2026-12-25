import 'package:flutter/material.dart';

import '../../farm/groups.dart';
import '../../farm/questions.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../words/question_words.dart';

/// The camp of a group. While two phones disagree, both camps stand here: Dam or House?
class CampOf extends StatelessWidget {
  const CampOf(this.group, {super.key});

  final Group group;

  @override
  Widget build(BuildContext context) {
    final farm = FarmScope.of(context).farm, camps = farm.campsInQuestion(group.id);
    if (camps.isEmpty) return CampName(farm.campName(group.camp));
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.place_outlined, size: 16, color: Look.warning, semanticLabel: tr('Camp')),
        const SizedBox(width: 2),
        Flexible(
          child: Text(
            '${campNow(farm, group)}?',
            style: Look.small.copyWith(color: Look.warning, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
