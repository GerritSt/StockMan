import 'package:flutter/material.dart';

import '../../../farm/people.dart';
import '../../../farm/record.dart';
import '../../../farm/vet_visit.dart';
import '../../farm_scope.dart';
import '../../look/look.dart';
import '../../look/popup.dart';
import '../../words/count_words.dart';
import '../../words/day_words.dart';
import '../../words/problem_words.dart';
import '../../words/vet_words.dart';
import 'report_photo.dart';

/// The visits of which the report is still to come, for someone who may add it.
List<VetVisit> reportsToCome(FarmScope scope) => [
  if (scope.can(Act.recordWork))
    for (final visit in scope.farm.vetVisits)
      if (visit.report == VetReport.later) visit,
];

/// One row under Needs attention for each report that is still to come.
class ReportsToCome extends StatelessWidget {
  const ReportsToCome({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), today = scope.book.today;
    return Column(
      children: [
        for (final visit in reportsToCome(scope))
          ListTile(
            leading: const SizedBox(width: 50, child: Icon(vetSign, color: Look.main)),
            title: Text('Report from ${visit.vet}'),
            subtitle: Text('Visit of ${_day(visit, today)}, take a photo of it'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openVisit(context, visit.id),
          ),
      ],
    );
  }
}

/// The sign of the vet, also on the button of the Work page.
const vetSign = Icons.medical_services_outlined;

/// The button below a visit in the history of an animal. Nothing when there is no report.
class VisitButton extends StatelessWidget {
  const VisitButton(this.visit, {super.key});

  final String visit;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), visit = scope.farm.vetVisit(this.visit);
    final words = switch (visit?.report) {
      VetReport.photo => 'Report',
      VetReport.later when scope.can(Act.recordWork) => 'Add the report',
      _ => null,
    };
    return words == null
        ? const SizedBox.shrink()
        : Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: OutlinedButton(onPressed: () => openVisit(context, visit!.id), child: Text(words)),
            ),
          );
  }
}

/// A visit with the photo of its report, or with the buttons to add it.
Future<void> openVisit(BuildContext context, String visit) {
  final farm = FarmScope.of(context).farm;
  return showSheet(
    context,
    title: 'Report from ${farm.vetVisit(visit)?.vet ?? 'the vet'}',
    builder: (_) => _Visit(visit),
  );
}

class _Visit extends StatefulWidget {
  const _Visit(this.visit);

  final String visit;

  @override
  State<_Visit> createState() => _VisitState();
}

class _VisitState extends State<_Visit> {
  bool _busy = false;
  String? _problem;

  /// Saves the photo, or that no report is coming.
  Future<void> _add({required bool photo}) async {
    if (_busy) return;
    final say = ScaffoldMessenger.of(context), sheet = Navigator.of(context);
    final book = FarmScope.of(context).book;
    setState(() => _busy = true);
    try {
      final taken = photo ? await askReportPhoto(context) : null;
      if (!photo || taken != null) {
        await book.addReport(widget.visit, taken);
        say.showSnackBar(SnackBar(content: Text(photo ? 'The report is saved' : 'Saved')));
        if (mounted) return sheet.pop();
      }
    } catch (problem) {
      if (mounted) setState(() => _problem = problemWords(problem));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), today = scope.book.today;
    // Another phone may have undone the visit while this is open.
    final visit = scope.farm.vetVisit(widget.visit);
    if (visit == null) return const Text('This is not on the farm any more.');
    final day = _day(visit, today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          [
            '${day[0].toUpperCase()}${day.substring(1)}',
            vetDoneWords(visit).toLowerCase(),
            if (visit.cattle > 0) cattleWords(visit.cattle),
          ].join(', '),
          style: Look.small,
        ),
        if (visit.said.isNotEmpty) Text(visit.said),
        if (_problem case final problem?) Text(problem, style: Look.strong.copyWith(color: Look.warning)),
        if (visit.photo case final photo?)
          ReportPhoto(photo)
        else if (visit.report == VetReport.later && scope.can(Act.recordWork)) ...[
          FilledButton(
            onPressed: _busy ? null : () => _add(photo: true),
            child: const Text('Add the report'),
          ),
          OutlinedButton(onPressed: _busy ? null : () => _add(photo: false), child: const Text('No report')),
        ],
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
      ],
    );
  }
}

/// In the middle of a sentence: today, yesterday or 12 Dec.
String _day(VetVisit visit, Day today) {
  final day = dayWords(visit.on, today: today);
  return const {'Today', 'Yesterday'}.contains(day) ? day.toLowerCase() : day;
}
