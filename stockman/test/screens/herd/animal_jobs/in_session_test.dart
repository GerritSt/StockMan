import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/attention.dart';

import '../../../day_steps.dart';
import '../../../pictures.dart';
import '../../work/several_jobs_test.dart' show startAll;
import '../../work/session_page_test.dart' show bookOf, idOf, openAnimal, openWork;

/// The card over the popup of a session, for something that is no job of that session.
void main() {
  setUpAll(loadFonts);

  testWidgets('the card stays open, with Undo at its top', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: startAll);
    await tapOn(tester, find.textContaining('Continue'));
    await openAnimal(tester, '0017');
    final book = bookOf(tester), cow = idOf(book, '0017');
    bool isMissing() => book.farm.waiting(cow, Waits.missing) != null;

    await tapOn(tester, 'Something else for 0017');
    expect(find.text('Sell'), findsNothing, reason: 'its page would cover the popup of the session');
    await tapOn(tester, 'Missing');
    await tapOn(tester, 'Mark 0017 as missing');
    expect(isMissing(), isTrue);
    expect(find.text('0017 marked missing'), findsOneWidget);
    await savePicture(tester, 'animal-jobs-in-session');
    await tapOn(tester, 'Undo');
    expect(isMissing(), isFalse);
    expect(find.text('0017 marked missing'), findsNothing);

    await tapOn(tester, 'Death');
    await tapOn(tester, 'Illness');
    await tapOn(tester, 'Record the death of 0017');
    await tapOn(tester, 'Yes, 0017 died');
    expect(find.text('0017 left the herd'), findsOneWidget);
    expect(find.text('Put back in the herd'), findsOneWidget);
    await tapOn(tester, 'Undo');
    expect(book.farm.has(cow), isTrue);
    expect(find.text('Treat'), findsOneWidget, reason: 'the card is as it was');
    await tapOn(tester, find.byTooltip('Close').last);
    expect(find.text('Something else for 0017'), findsOneWidget);
  });
}
