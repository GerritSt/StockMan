import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../farm/session_report.dart';
import '../../output/session_excel.dart';
import '../../output/session_pdf.dart';
import '../../output/report_table.dart';
import '../../output/session_word.dart';
import '../farm_scope.dart';
import '../words/animal_words.dart';
import '../words/group_words.dart';
import '../words/job_words.dart';

/// The buttons that print a session or save it as a file. All three show the same [report].
class SessionFiles extends StatelessWidget {
  const SessionFiles(this.report, {super.key});

  final SessionReport report;

  static const _words = FileWords(
    jobTitle: jobTitle,
    jobColumn: jobColumn,
    jobDone: jobDone,
    groupTitle: groupTitle,
    animal: animalWords,
  );

  @override
  Widget build(BuildContext context) {
    final buttons = {'Print': _print, 'Word': _saveWord, 'Excel': _saveExcel};
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          spacing: 8,
          children: [
            for (final MapEntry(key: name, value: make) in buttons.entries)
              Expanded(
                child: OutlinedButton(
                  onPressed: () => make(context),
                  child: Text(name, maxLines: 1, softWrap: false),
                ),
              ),
          ],
        ),
      ),
    );
  }

  ReportTable get _table => ReportTable(report, _words);

  /// Such as "Group 1, 4 January 2027". A group can have a sign in its name that a file can't have.
  String get _name => '${_table.title}, ${_table.day}'.replaceAll(RegExp(r'[\\/:*?"<>|]'), '-');

  Future<void> _print(BuildContext context) =>
      _tell(context, done: 'Printed', cancelled: 'Not printed', () async {
        final page = await sessionPdf(_table);
        return Printing.layoutPdf(name: _name, dynamicLayout: false, onLayout: (_) => page);
      });

  Future<void> _saveWord(BuildContext context) {
    final phone = AppScope.of(context).phone;
    return _tell(
      context,
      done: 'Word file saved',
      cancelled: 'Word file not saved',
      () => phone.saveFile('$_name.docx', sessionWord(_table)),
    );
  }

  Future<void> _saveExcel(BuildContext context) {
    final phone = AppScope.of(context).phone;
    return _tell(
      context,
      done: 'Excel file saved',
      cancelled: 'Excel file not saved',
      () => phone.saveFile('$_name.xlsx', sessionExcel(report, _words)),
    );
  }

  /// Does it and says what came of it. [make] gives false when the farmer changed their mind.
  Future<void> _tell(
    BuildContext context,
    Future<bool> Function() make, {
    required String done,
    required String cancelled,
  }) async {
    final say = ScaffoldMessenger.of(context);
    String words;
    try {
      words = await make() ? done : cancelled;
    } catch (_) {
      words = '$cancelled. Something went wrong. Try again.';
    }
    say.showSnackBar(SnackBar(content: Text(words)));
  }
}
