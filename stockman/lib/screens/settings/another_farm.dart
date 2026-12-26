import 'package:flutter/material.dart';

import '../../farm/people.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../people/join_farm.dart';
import '../start/first_minutes.dart';
import '../start/start_farm.dart';
import '../words/problem_words.dart';

/// The way to the sample farm or back to the own one, and joining a farm with a code.
Future<void> openAnotherFarm(BuildContext page) {
  final sample = FarmScope.of(page).farm.isSample;
  return showSheet(
    page,
    title: tr('Another farm'),
    builder: (context) {
      Widget way(String title, String line, VoidCallback go) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: BoxButton(
          title,
          lines: [Text(line, style: Look.small)],
          onTap: () => closeThen(context, go),
        ),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          way(
            sample ? tr('Go to my own farm') : tr('Go to the sample farm'),
            sample ? tr('The sample farm stays here') : tr('Your own farm stays here'),
            () => _changeFarm(page),
          ),
          way(tr('Join a farm'), tr('With the code someone gave you'), () => openJoinFarm(page)),
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Close'))),
        ],
      );
    },
  );
}

/// Goes to the sample farm from an own farm, and the other way round. Both stay on the phone.
Future<void> _changeFarm(BuildContext context) async {
  final scope = FarmScope.of(context), app = AppScope.of(context);
  final myName = scope.farm.personName(scope.book.me.person);
  try {
    if (!scope.farm.isSample) return await openSampleFarm(app, personName: myName);
    final own = await farmOnPhone(app.phone, sample: false);
    if (own != null) return await goToFarm(app, own);
    if (context.mounted) await openNewFarm(context, personName: myName);
  } catch (problem) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(problemWords(problem))));
    }
  }
}
