import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../farm/session_report.dart';
import '../../output/session_excel.dart';
import '../../output/session_pdf.dart';
import '../../output/report_table.dart';
import '../../output/session_word.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../words/animal_words.dart';
import '../words/group_words.dart';
import '../words/job_words.dart';

/// The buttons that print a session or save it as a file. All three show the same [report].
///
/// What came of it stands above the buttons, because they can be in a sheet that covers the page.
class SessionFiles extends StatefulWidget {
  const SessionFiles(this.report, {super.key});

  final SessionReport report;

  @override
  State<SessionFiles> createState() => _SessionFilesState();
}

class _SessionFilesState extends State<SessionFiles> {
  static const _words = FileWords(
    jobTitle: jobTitle,
    jobColumn: jobResult,
    jobDone: jobDone,
    ml: mlWords,
    picked: pickedWords,
    groupTitle: groupTitle,
    animal: animalWords,
  );

  /// Such as "Word file saved". Null until something was tried.
  String? _outcome;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (_outcome case final outcome?)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Semantics(
            liveRegion: true,
            child: Text(outcome, textAlign: TextAlign.center, style: Look.strong),
          ),
        ),
      Row(
        spacing: 8,
        children: [
          for (final (name, make) in [(tr('Print'), _print), ('Word', _saveWord), ('Excel', _saveExcel)])
            Expanded(
              child: OutlinedButton(onPressed: make, child: Text(name, maxLines: 1, softWrap: false)),
            ),
        ],
      ),
    ],
  );

  ReportTable get _table => ReportTable(widget.report, _words);

  /// Such as "Group 1, 4 January 2027". A group can have a sign in its name that a file can't have.
  String get _name => '${_table.title}, ${_table.day}'.replaceAll(RegExp(r'[\\/:*?"<>|]'), '-');

  Future<void> _print() => _tell(done: tr('Printed'), cancelled: tr('Not printed'), () async {
    final page = await sessionPdf(_table);
    return Printing.layoutPdf(name: _name, dynamicLayout: false, onLayout: (_) => page);
  });

  Future<void> _saveWord() => _tell(
    done: tr('Word file saved'),
    cancelled: tr('Word file not saved'),
    () => AppScope.of(context).phone.saveFile('$_name.docx', sessionWord(_table)),
  );

  Future<void> _saveExcel() => _tell(
    done: tr('Excel file saved'),
    cancelled: tr('Excel file not saved'),
    () => AppScope.of(context).phone.saveFile('$_name.xlsx', sessionExcel(widget.report, _words)),
  );

  /// Does it and says what came of it. [make] gives false when the farmer changed their mind.
  Future<void> _tell(Future<bool> Function() make, {required String done, required String cancelled}) async {
    setState(() => _outcome = null);
    String outcome;
    try {
      outcome = await make() ? done : cancelled;
    } catch (_) {
      outcome = '$cancelled. ${tr('Something went wrong. Try again.')}';
    }
    if (mounted) setState(() => _outcome = outcome);
  }
}
