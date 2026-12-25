import 'package:flutter/material.dart';

import '../../words/words.dart';
import '../look/look.dart';

/// Stands in place of the whole farm when this person was taken off it.
class RemovedPage extends StatelessWidget {
  const RemovedPage({super.key, required this.farmName, required this.notSent, required this.onDone});

  final String farmName;

  /// How many things they saved that the farm never got.
  final int notSent;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Look.side),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(tr('You were taken off {farmName}', {'farmName': farmName}), style: Look.sheetTitle),
              const SizedBox(height: 8),
              Text(tr('What you recorded stays on the farm.')),
              if (notSent > 0) ...[
                const SizedBox(height: 8),
                Text(
                  tr('{things} had not been sent yet, so the farm does not have {them}.', {
                    'things': _things,
                    'them': _them,
                  }),
                  style: Look.strong.copyWith(color: Look.warning),
                ),
              ],
              const SizedBox(height: 8),
              Text(tr('Is this a mistake? Ask the farmer for a new code.')),
              const SizedBox(height: 20),
              FilledButton(onPressed: onDone, child: Text(tr('OK'))),
            ],
          ),
        ),
      ),
    ),
  );

  String get _things =>
      notSent == 1 ? tr('1 thing you saved') : tr('{notSent} things you saved', {'notSent': notSent});
  String get _them => notSent == 1 ? tr('it') : tr('them');
}
