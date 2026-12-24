import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/answers.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/questions.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/farm/take_over.dart';
import 'package:stockman/screens/together/question_cards.dart';
import 'package:stockman/screens/words/question_words.dart';

import '../../pictures.dart';
import 'two_phones.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('one tap shows what the other did, and Seen puts it away', (tester) async {
    final two = await TwoPhones.start(), anna = two.anna, ben = two.ben;
    await two.show(tester, anna);
    expect(find.textContaining('by Ben'), findsNothing);

    await ben.book.moveGroup(ben.group('1').id, camp: ben.camp('Valley'));
    await ben.book.addCattle([const NewAnimal(tag: '0450', colour: 'blue', kind: 'heifer')]);
    final weighing = await ben.book.startSession(groups: [ben.group('2').id], jobs: const [Weigh()]);
    await ben.book.record(weighing, ben.animal('204').id, const Weigh(), {Weigh.grams: 612000});
    await ben.book.changeTag(ben.animal('18').id, tag: '181', colour: 'blue', reason: 'Lost');
    await two.connect();
    await tester.pumpAndSettle();

    await tapOn(tester, find.text('4 changes by Ben').hitTestable());
    expect(find.text('What Ben did'), findsOneWidget);
    for (final (title, line) in [
      ('Group 1 moved to Valley', 'From Hill'),
      ('0450 added', 'Heifer'),
      ('Group 2, weigh', '1 result, still busy'),
      ('18 is now 181', 'Lost'),
    ]) {
      expect(find.text(title), findsOneWidget);
      expect(find.text(line), findsOneWidget);
    }
    expect(find.text('To answer'), findsNothing);
    await tapOn(tester, 'Close');
    expect(find.text('4 changes by Ben').hitTestable(), findsOneWidget);

    await tapOn(tester, find.text('4 changes by Ben').hitTestable());
    await tapOn(tester, 'Seen');
    expect(find.text('What Ben did'), findsNothing);
    expect(find.textContaining('by Ben'), findsNothing);
    await two.end(tester);
  });

  testWidgets('a phone that can\'t write says so, and keeps the news', (tester) async {
    final two = await TwoPhones.start(), anna = two.anna;
    await two.ben.book.addCamp('River');
    await two.connect();
    await two.show(tester, anna);
    anna.store.fails = true;
    await tapOn(tester, find.text('1 change by Ben').hitTestable());
    await tapOn(tester, 'Seen');
    expect(find.text('Not saved. Try again.'), findsOneWidget);
    expect(find.text('River added'), findsOneWidget);
    await two.end(tester);
  });

  testWidgets('who came, who may do more, and who answered stay until OK', (tester) async {
    final two = await TwoPhones.start(), anna = two.anna, ben = two.ben;
    final cara = OnePhone('cara', two.online);
    await two.join(cara, Profile.worker);
    await anna.book.changeProfile('ben', Profile.farmer);
    final river = await anna.book.addCamp('River');
    await two.connect();
    final group = ben.group('1').id;
    await anna.book.moveGroup(group, camp: river);
    await ben.book.moveGroup(group, camp: ben.camp('Valley'));
    await two.connect();
    await anna.book.answerQuestion(anna.farm.questions.single.id, river);
    await two.connect();

    await two.show(tester, ben);
    // The oldest first.
    for (final words in [
      'Cara joined as a worker',
      'Anna made you farmer',
      'Anna answered: Group 1 is in River',
    ]) {
      final row = find.ancestor(of: find.text(words).hitTestable(), matching: find.byType(Row)).first;
      await tapOn(tester, find.descendant(of: row, matching: find.text('OK')));
      expect(find.text(words), findsNothing);
    }
    expect(find.text('OK'), findsNothing);
    // The work is still there. OK is only for the notice.
    expect(find.text('2 changes by Anna').hitTestable(), findsOneWidget);
    cara.book.close();
    await two.end(tester);
  });

  testWidgets('a session that Ben took over tells Anna where her weights are', (tester) async {
    final two = await TwoPhones.start(), anna = two.anna;
    final session = await anna.book.startSession(groups: [anna.group('1').id], jobs: const [Weigh()]);
    await two.connect();
    await two.ben.book.takeOver(session);
    await two.connect();
    // Her phone gives it up by itself.
    await two.show(tester, anna);
    expect(find.text('Ben took over Group 1. What you saved is in it.').hitTestable(), findsOneWidget);
    await two.end(tester);
  });

  testWidgets('two people at work are both named, and a long list is cut', (tester) async {
    final two = await TwoPhones.start(), ben = two.ben;
    final cara = OnePhone('cara', two.online);
    await two.join(cara, Profile.foreman);
    await two.anna.readNotices();
    for (var i = 1; i <= 20; i++) {
      await ben.book.addCamp('A camp with quite a long name $i');
    }
    await cara.book.addCamp('River');
    await cara.sharing.contact();
    await two.connect();
    await two.show(tester, two.anna, width: 320, height: 560, text: 1.3);
    await tapOn(tester, find.text('21 changes by Ben and Cara').hitTestable());
    expect(find.text('What they did'), findsOneWidget);
    // Cara was last, so hers is on top.
    expect(find.text('New camp, Cara'), findsOneWidget);
    expect(find.text('New camp, Ben'), findsNWidgets(19));
    expect(find.text('and 1 more'), findsOneWidget);
    cara.book.close();
    await two.end(tester);
  });

  testWidgets('a worker sees what was done, and nothing to answer', (tester) async {
    final two = await TwoPhones.start(ben: Profile.worker);
    final cara = OnePhone('cara', two.online);
    await two.join(cara, Profile.foreman);
    final group = cara.group('1').id,
        valley = cara.camp('Valley'),
        river = await two.anna.book.addCamp('River');
    await two.anna.sharing.contact();
    await cara.sharing.contact();
    await two.anna.book.moveGroup(group, camp: river);
    await cara.book.moveGroup(group, camp: valley);
    await cara.sharing.contact();
    await two.connect();
    expect(two.ben.farm.questions, hasLength(1));

    await two.show(tester, two.ben);
    expect(find.textContaining('to answer'), findsNothing);
    await tapOn(tester, 'Work');
    expect(find.byType(QuestionCards), findsNothing);
    // But no page pretends that the group is in one camp.
    final both = campNow(two.ben.farm, two.ben.group('1'));
    expect(both.split(' or '), unorderedEquals(['River', 'Valley']));
    await tapOn(tester, 'Start new session');
    expect(find.text('$both?'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapOn(tester, 'Herd');
    await tapOn(tester, find.text('0017').hitTestable());
    expect(find.text('$both?'), findsWidgets);
    cara.book.close();
    await two.end(tester);
  });
}
