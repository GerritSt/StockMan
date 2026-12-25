import 'package:flutter/material.dart';

import '../../../farm/cattle.dart';
import '../../../farm/jobs/all_jobs.dart';
import '../../../farm/record.dart';
import '../../../farm/undo.dart';
import '../../../words/words.dart';
import '../../farm_scope.dart';
import '../../look/fix_line.dart';
import '../../look/look.dart';
import '../../look/word_button.dart';
import '../../words/day_words.dart';
import '../../work/vet/visit_sheet.dart';
import '../animal_history.dart';
import 'fix_heading.dart';
import 'take_back.dart';

/// Everything that happened to the animal, the newest first. Fix history shows Wrong on every line that can be
/// put right.
class HistorySection extends StatefulWidget {
  const HistorySection(
    this.animal, {
    super.key,
    required this.inSession,
    required this.onFixed,
    required this.onOpen,
  });

  final Animal animal;
  final bool inSession;

  /// Gives the record that was wrong, and what became of it in words.
  final void Function(Record record, String said) onFixed;
  final VoidCallback onOpen;

  @override
  State<HistorySection> createState() => _HistorySectionState();
}

class _HistorySectionState extends State<HistorySection> {
  bool _fixing = false;
  String? _open;
  int _hints = 0;

  void _toggle(String record) {
    widget.onOpen();
    setState(() => _open = _open == record ? null : record);
  }

  /// A result of a session is put right there, and the line shows the way.
  bool _canFix(AnimalEvent event) {
    final book = FarmScope.of(context).book;
    if (!book.farm.has(widget.animal.id) || event.undone != null) return false;
    return jobOf(event.record.kind) != null ? event.record.session != null : book.mayTakeBack(event.record);
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context);
    final events = historyOf(scope.farm, widget.animal.id, scope.book.today).reversed.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FixHeading(
          tr('History'),
          button: tr('Fix history'),
          fixing: _fixing,
          hints: _hints,
          onTap: events.any(_canFix)
              ? () => setState(() {
                  _fixing = !_fixing;
                  _open = null;
                })
              : null,
        ),
        for (final event in events) _line(event),
      ],
    );
  }

  Widget _line(AnimalEvent event) {
    final id = event.record.id, canFix = _canFix(event), open = canFix && _open == id;
    final gone = event.undone != null;
    final struck = gone ? const TextStyle(decoration: TextDecoration.lineThrough, color: Look.quiet) : null;
    return FixLine(
      onHold: canFix && !open
          ? () {
              setState(() => _fixing = true);
              _toggle(id);
            }
          : null,
      onTap: canFix && !_fixing && !open ? () => setState(() => _hints++) : null,
      open: open
          ? TakeBack(
              widget.animal,
              event.record,
              inSession: widget.inSession,
              onDone: (said) {
                setState(() => _open = null);
                widget.onFixed(event.record, said);
              },
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: MergeSemantics(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 100,
                      child: Text(
                        dayWords(event.on, today: FarmScope.of(context).book.today),
                        style: Look.plain.copyWith(color: Look.quiet),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(event.title, style: Look.strong.merge(struck)),
                          for (final line in event.lines) Text(line, style: Look.small.merge(struck)),
                          if (event.undone case final undone?) Text(undone, style: Look.small),
                          if (event.visit case final visit?) VisitButton(visit),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (open || _fixing && canFix)
              WordButton(
                open ? tr('Close') : tr('Wrong'),
                label: '${open ? tr('Close') : tr('Wrong')}, ${event.title}',
                onPressed: () => _toggle(id),
              ),
          ],
        ),
      ),
    );
  }
}
