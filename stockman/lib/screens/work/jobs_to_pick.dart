import 'package:flutter/material.dart';

import '../../farm/jobs/all_jobs.dart';
import '../../farm/jobs/job.dart';
import '../../farm/medicine.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/form_rows.dart';
import '../look/look.dart';
import '../words/day_words.dart';
import '../words/job_words.dart';
import 'signs.dart';

/// All jobs, two beside each other, each with a tick.
class JobTicks extends StatelessWidget {
  const JobTicks({super.key, required this.picked, this.fixed = const {}, required this.onTap});

  final Set<Job> picked;

  /// Those that can't be let go of any more.
  final Set<Job> fixed;
  final ValueChanged<Job> onTap;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(border: Border(top: _line)),
    child: BoxGrid(
      inRow: 2,
      gap: 0,
      children: [
        for (final (index, job) in allJobs.indexed)
          Semantics(
            checked: picked.contains(job),
            child: InkWell(
              onTap: fixed.contains(job) ? null : () => onTap(job),
              child: Container(
                constraints: const BoxConstraints(minHeight: 50),
                padding: const EdgeInsets.symmetric(horizontal: Look.boxSide),
                decoration: BoxDecoration(
                  border: Border(bottom: _line, right: index.isEven ? _line : BorderSide.none),
                ),
                child: Row(
                  children: [
                    TickBox(picked.contains(job)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          jobTitle(job.id),
                          style: fixed.contains(job) ? Look.plain.copyWith(color: Look.quiet) : Look.strong,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );

  static const _line = BorderSide(color: Look.line);
}

/// Opens the bottles, and shows the one that was compared.
class BottleButton extends StatelessWidget {
  const BottleButton(this.bottle, {super.key, required this.onTap});

  final Bottle? bottle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PickLine(
    bottle == null ? null : tr('{name}, batch {batch}', {'name': bottle!.name, 'batch': bottle!.batch}),
    small: bottle == null
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(monthWords(bottle!.expires), style: Look.small),
              if (bottle!.expired(FarmScope.of(context).book.today)) WarningLine(tr('Expired')),
            ],
          ),
    what: tr('the bottle'),
    onPick: onTap,
  );
}

extension NeedsBottle on Job {
  bool get needsBottle => parts.any((part) => part.asks == Asks.bottle);
}
