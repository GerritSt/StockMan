import 'package:flutter/widgets.dart';

import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/choices.dart';

/// Afrikaans or English, each in its own words, so that everybody can find their own. The page changes at once.
class PickLanguage extends StatelessWidget {
  const PickLanguage({super.key});

  @override
  Widget build(BuildContext context) => Choices<Language>(
    {
      for (final one in [Language.afrikaans, Language.english]) one: one.title,
    },
    picked: language,
    onPicked: AppScope.of(context).changeLanguage,
  );
}
