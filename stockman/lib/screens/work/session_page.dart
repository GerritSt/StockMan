import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/jobs/job.dart';
import '../../farm/session_report.dart';
import '../../farm/sessions.dart';
import '../farm_scope.dart';
import '../look/ear_tag.dart';
import '../look/header.dart';
import '../words/job_words.dart';
import 'record_popup.dart';
import 'session_files.dart';
import 'take_over_bar.dart';

/// The table of a session: a row for each animal and a column for each job.
Future<void> openSession(BuildContext context, String sessionId) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => _SessionPage(sessionId)));

class _SessionPage extends StatelessWidget {
  const _SessionPage(this.sessionId);

  final String sessionId;

  @override
  Widget build(BuildContext context) {
    final farm = FarmScope.of(context).farm;
    final session = farm.session(sessionId)!;
    return Scaffold(
      appBar: FarmHeader(session.jobs.map((job) => jobTitle(job.id)).join(' and ')),
      body: Column(
        children: [
          TakeOverBar(sessionId),
          Expanded(
            child: ListView.builder(
              itemCount: session.animals.length,
              itemBuilder: (context, index) {
                final animal = farm.animal(session.animals[index])!;
                return ListTile(
                  title: EarTag(tag: animal.tag, colour: animal.colour),
                  trailing: Text(
                    session.jobs.map((job) => _shown(session.result(animal.id, job), job)).join('  '),
                  ),
                  onTap: () => openRecord(context, sessionId: sessionId, animalId: animal.id),
                );
              },
            ),
          ),
          SessionFiles(SessionReport.of(farm, sessionId)),
        ],
      ),
    );
  }

  String _shown(Result? result, Job job) {
    if (result == null) return '';
    return [job.result(result.data) ?? '✓', ?job.unit].join(' ');
  }
}
