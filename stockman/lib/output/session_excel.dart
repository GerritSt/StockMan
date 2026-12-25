import 'dart:typed_data';

import '../farm/session_report.dart';
import '../words/words.dart';
import 'excel.dart';
import 'report_table.dart';

/// The session as an Excel file, with one row for each animal and job, so that it can be sorted, filtered
/// and added up. Every row stands on its own.
Uint8List sessionExcel(SessionReport report, FileWords words) => excelFile(
  sheet: tr('Session'),
  widths: const [10, 12, 12, 18, 14, 14, 12, 10, 6, 11, 28, 16, 20, 12, 10, 16, 12],
  rows: [
    [
      tr('Tag'),
      tr('Tag colour'),
      tr('Animal'),
      tr('Breed'),
      tr('Group'),
      tr('Camp'),
      tr('Job'),
      tr('Result'),
      tr('Unit'),
      tr('Status'), //
      tr('Reason'),
      tr('Value before'),
      tr('Product'),
      tr('Batch'),
      tr('Expires'),
      tr('Recorded by'),
      tr('Date'),
    ],
    for (final row in report.rows)
      for (final (index, result) in row.results.indexed)
        if (result.outcome != Outcome.notAsked) _row(report, row, report.jobs[index], result, words),
  ],
);

List<Object> _row(SessionReport report, ReportRow row, ReportJob job, ReportResult result, FileWords words) =>
    [
      row.tag,
      row.colour.isEmpty ? '' : tr(row.colour),
      row.kind.isEmpty ? '' : tr(row.kind),
      row.breed,
      row.group,
      row.camp,
      words.jobTitle(job.job),
      // A dose is a number too, so that it can be added up.
      switch ((result.value, result.given)) {
        (null, null) => '',
        (null, final given?) => given / 1000,
        (final num number, _) => number,
        (final value?, _) => shownValue(job, value, words),
      },
      result.value != null ? job.unit ?? '' : (result.given == null ? '' : 'ml'),
      switch (result.outcome) {
        Outcome.done => tr('Done'),
        Outcome.skipped => tr('Skipped'),
        Outcome.left || Outcome.notAsked => tr('Not done'),
      },
      said(result.reason ?? ''),
      _before(job, result, words),
      result.bottle?.product ?? '',
      result.bottle?.batch ?? '',
      result.bottle?.expires ?? '',
      report.people.join(', '),
      report.day.text,
    ];

/// What stood there before it was corrected. One number stays a number.
Object _before(ReportJob job, ReportResult result, FileWords words) => switch (result.earlier) {
  [final num one] => one,
  final all => [
    for (final value in all) value == null ? words.jobDone(job.job) : shownValue(job, value, words),
  ].join(', '),
};
