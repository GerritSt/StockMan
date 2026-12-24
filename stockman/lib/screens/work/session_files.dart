import 'package:flutter/material.dart';

import '../../farm/session_report.dart';
import '../../output/session_excel.dart';
import '../farm_scope.dart';
import '../words/job_words.dart';
import '../words/problem_words.dart';

/// Buttons to save or print a session.
class SessionFiles extends StatelessWidget {
  const SessionFiles(this.report, {super.key});

  final SessionReport report;

  Future<void> _saveExcel(BuildContext context) async {
    final say = ScaffoldMessenger.of(context);
    try {
      final file = sessionExcel(report, title: jobTitle);
      final saved = await AppScope.of(context).phone.saveFile('stockman-${report.day.text}.xlsx', file);
      if (saved) say.showSnackBar(const SnackBar(content: Text('Excel file saved')));
    } catch (problem) {
      say.showSnackBar(SnackBar(content: Text(problemWords(problem))));
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: OutlinedButton(onPressed: () => _saveExcel(context), child: const Text('Excel')),
  );
}
