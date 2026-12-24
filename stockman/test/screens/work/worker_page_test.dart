import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/dose.dart';
import 'package:stockman/farm/jobs/vaccinate.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/screens/herd/herd_page.dart';

import '../../pictures.dart';
import '../people/two_phones.dart';
import '../start/open_app.dart';
import 'session_page_test.dart' hide tap;

void main() {
  setUpAll(loadFonts);

  for (final (width, text) in [(360.0, 1.0), (320.0, 1.3)]) {
    testWidgets('a worker sees the open session and how far it is, at $width with letters $text', (
      tester,
    ) async {
      onPhone(tester, width: width, text: text);
      await openWork(tester, profile: Profile.worker, fill: (book) async => _weighAndDose(book, '0011'));
      expect(find.text('Open session'), findsOneWidget);
      expect(find.text('1 of 5 done'), findsOneWidget);
      expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, 1 / 5);
      expect(button('Start new session'), findsNothing);
      if (text == 1) await savePicture(tester, 'work-of-a-worker');
      await tap(tester, 'Continue');
      expect(find.text('Group 2'), findsWidgets);
      expect(find.text('Finish session'), findsOneWidget);
    });
  }

  testWidgets('a worker sees no jobs of the farmer, and finds an animal from the page', (tester) async {
    onPhone(tester);
    await openWork(tester, profile: Profile.worker);
    for (final words in ['Needs attention', 'Done', 'All earlier work', 'Find 0017']) {
      expect(find.text(words), findsNothing);
    }
    await tap(tester, 'Find an animal');
    expect(find.byType(FindTagPage), findsOneWidget);
  });

  testWidgets('My work today has only what this worker finished', (tester) async {
    onPhone(tester);
    final (_, ben) = await farmOfTwo(tester);
    // Anna finishes a session on her own phone.
    final hers = openFarm(tester);
    await _finishWeighing(hers, '1');
    await tester.pump(const Duration(seconds: 16));

    await ben.pickUp(tester);
    await tester.pump(const Duration(seconds: 16));
    await tester.pumpAndSettle();
    final farm = openFarm(tester).farm;
    expect(farm.personName(farm.sessions.first.recorder), 'Anna');
    expect(find.text('Nothing yet'), findsOneWidget);

    final his = openFarm(tester);
    await _finishWeighing(his, '2');
    await tester.pumpAndSettle();
    expect(find.text('Nothing yet'), findsNothing);
    expect(find.text('Group 1, weigh'), findsNothing);
    expect(find.text('Group 2, weigh'), findsOneWidget);
    expect(find.textContaining('Ben, '), findsOneWidget);
  });
}

Future<void> _finishWeighing(FarmBook book, String group) async {
  final id = book.farm.groups.singleWhere((one) => one.name == group).id;
  await book.finishSession(
    await book.startSession(groups: [id], jobs: const [Weigh()]),
    reason: 'Later',
  );
}

Future<void> _weighAndDose(FarmBook book, String tag) async {
  final id = await startBoth(book), bottle = book.farm.session(id)!.bottle(const Vaccinate())!;
  await weigh(book, id, tag, 448);
  await book.record(id, idOf(book, tag), const Vaccinate(), Dose.dataOf(bottle));
}
