import 'dart:typed_data';

import '../farm/session_report.dart';
import 'excel.dart';

/// The session as an Excel file, with one row for each animal and job.
///
/// [title] gives the name of a job in words. The report itself has none.
Uint8List sessionExcel(SessionReport report, {required String Function(String job) title}) => excelFile(
  sheet: 'Session',
  rows: [
    ['Tag', 'Tag colour', 'Job', 'Result', 'Unit', 'Status', 'Date'],
    for (final row in report.rows)
      for (final (index, result) in row.results.indexed)
        [
          row.tag,
          row.colour,
          title(report.jobs[index].job),
          result.value ?? '',
          result.value == null ? '' : report.jobs[index].unit ?? '',
          switch (result.outcome) {
            Outcome.done => 'Done',
            Outcome.skipped => 'Skipped',
            Outcome.left => 'Not done',
          },
          report.day.text,
        ],
  ],
);
