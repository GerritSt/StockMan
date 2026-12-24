import 'package:flutter/widgets.dart';

import '../look/plain_page.dart';

/// Asks which one is right when two phones disagree. On Farm and Work, and empty without a question.
class QuestionCards extends StatelessWidget {
  const QuestionCards({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Gives a tag to an animal that lost its own to another one.
Future<void> openFirstTag(BuildContext context, String animalId) => openPlainPage(context, 'First tag');
