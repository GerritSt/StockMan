import 'package:flutter/widgets.dart';

import '../farm_scope.dart';
import 'attention_list.dart';

/// How many things wait for this person, for the number on the button of the Work page.
class CountWaiting extends StatelessWidget {
  const CountWaiting({super.key, required this.builder});

  final Widget Function(int waiting) builder;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: FarmScope.of(context).seen,
    builder: (context, _, _) => builder(
      [
        for (final (title: _, :rows) in waitingFor(FarmScope.of(context))) rows.length,
      ].fold(0, (a, b) => a + b),
    ),
  );
}
