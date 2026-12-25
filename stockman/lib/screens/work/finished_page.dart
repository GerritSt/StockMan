import 'package:flutter/material.dart';

import '../../farm/photos.dart';
import '../../farm/session_report.dart';
import '../../farm/sessions.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/header.dart';
import '../look/land_photo.dart';
import '../look/look.dart';
import '../words/count_words.dart';
import '../words/day_words.dart';
import '../words/session_words.dart';
import 'record_popup.dart';
import 'session_files.dart';
import 'session_summary.dart';

/// Shows what came of a session right after it was finished, in the place of the page it was recorded on.
void showFinished(NavigatorState pages, String sessionId) =>
    pages.pushReplacement(MaterialPageRoute<void>(builder: (_) => _FinishedPage(sessionId)));

class _FinishedPage extends StatelessWidget {
  const _FinishedPage(this.sessionId);

  final String sessionId;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), session = scope.farm.session(sessionId)!;
    final day = dayWords(session.day, today: scope.book.today);
    return Scaffold(
      appBar: FarmHeader(tr('Session finished')),
      body: ListView(
        children: [
          LandPhoto(
            photo: scope.farm.farmPhoto?.bytes,
            title: sessionName(scope.farm, session),
            line: '${cattleWords(session.animals.length)}, ${dayInside(day)}',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Look.side, 18, Look.side, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SessionSummary(
                  session,
                  onAnimal: (animal) => openRecord(context, sessionId: sessionId, animalId: animal),
                ),
                const SizedBox(height: 18),
                FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Done'))),
                const SizedBox(height: 18),
                Text(tr('Share the results'), style: Look.small),
                const SizedBox(height: 8),
                SessionFiles(SessionReport.of(scope.farm, sessionId)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
