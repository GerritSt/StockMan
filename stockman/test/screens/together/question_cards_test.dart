import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/answers.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/questions.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/screens/words/question_words.dart';

import '../../pictures.dart';
import 'two_phones.dart';

void main() {
  setUpAll(loadFonts);

  /// Without signal, Anna and Ben both do something else with the same group, animal and tag.
  Future<TwoPhones> disagree(Set<String> about, {Profile ben = Profile.foreman}) async {
    final two = await TwoPhones.start(ben: ben), a = two.anna, b = two.ben;
    final river = await a.book.addCamp('River'), five = await a.book.addGroup('5');
    await two.connect();
    await two.loseSignal();
    if (about.contains(What.camp)) {
      await a.book.moveGroup(a.group('1').id, camp: river);
      await b.book.moveGroup(b.group('1').id, camp: b.camp('Valley'));
    }
    if (about.contains(What.group)) {
      await a.book.sortInto(a.group('2').id, [a.animal('0017').id]);
      await b.book.sortInto(five, [b.animal('0017').id]);
    }
    if (about.contains(What.tag)) {
      await a.book.addCattle([const NewAnimal(tag: '0450', colour: 'blue', kind: 'cow')]);
      await b.book.addCattle([const NewAnimal(tag: '0450', colour: 'yellow', kind: 'heifer')]);
    }
    return two;
  }

  final annaAnswered = find.textContaining('Anna answered');

  for (final annaFirst in [true, false]) {
    final order = annaFirst ? 'Anna' : 'Ben';

    testWidgets('a group in two camps is asked on both phones, $order has signal first', (tester) async {
      final two = await disagree({What.camp}), anna = two.anna, ben = two.ben;
      await two.connect(annaFirst ? anna : ben);
      for (final phone in [ben, anna]) {
        await two.show(tester, phone);
        // On the Farm page the group has both camps. A foreman starts on Work.
        await tapOn(tester, 'Farm');
        expect(
          find.textContaining(RegExp(r'^(River or Valley|Valley or River)\?$')).hitTestable(),
          findsOneWidget,
        );
        await tapOn(tester, 'Work');
        // The news tells where the group was for the one who moved it, not where the other had put it.
        await tapOn(tester, find.textContaining(RegExp(r'^\d changes? by')).hitTestable());
        expect(find.text('From Hill'), findsOneWidget);
        await tapOn(tester, 'Close');
        expect(find.text('Where is Group 1?').hitTestable(), findsOneWidget);
        expect(find.textContaining('both recorded this').hitTestable(), findsOneWidget);
      }

      // Anna answers.
      await tapOn(tester, 'Where is Group 1?');
      for (final name in ['Anna', 'Ben']) {
        final line = find.textContaining(RegExp('^$name, \\d\\d:\\d\\d\$'));
        expect(find.descendant(of: find.byType(BottomSheet), matching: line), findsOneWidget);
      }
      expect(isOff(tester, 'Choose what is right'), isTrue);
      await tapOn(tester, 'Valley');
      await tapOn(tester, button('Save the answer'));
      expect(find.text('Group 1 is in Valley'), findsOneWidget);
      expect(find.text('Nothing needs attention'), findsOneWidget);

      // Ben sees who answered. It was sent already, without Anna doing anything more.
      await ben.sharing.contact();
      await two.show(tester, ben);
      expect(ben.farm.questions, isEmpty);
      expect(find.text('Anna answered: Group 1 is in Valley').hitTestable(), findsOneWidget);
      // Both moves and the answer stay in the history.
      await tapOn(tester, 'Farm');
      await tapOn(tester, 'Group 1');
      for (final line in ['Group 1 moved to River', 'Group 1 moved to Valley', 'Group 1 is in Valley']) {
        expect(find.text(line), findsOneWidget);
      }
      expect(find.text('From Hill'), findsNWidgets(2));
      expect(find.text('Two phones disagreed'), findsOneWidget);
      expect(find.textContaining(RegExp(r'^Ben, \d\d:\d\d$')), findsOneWidget);
      await two.end(tester);
    });
  }

  testWidgets('until someone answers, no page puts the group in one camp', (tester) async {
    final two = await disagree({What.camp}), anna = two.anna;
    await two.connect();
    final both = campNow(anna.farm, anna.group('1'));
    expect(both.split(' or '), unorderedEquals(['River', 'Valley']));

    await two.show(tester, anna);
    await tapOn(tester, 'Group 1');
    expect(find.text('$both?').hitTestable(), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Answer'), findsOneWidget);
    await tapOn(tester, 'Move');
    expect(find.text(both).hitTestable(), findsOneWidget);
    expect(find.textContaining(', in $both '), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tapOn(tester, 'Herd');
    await tapOn(tester, find.text('204').hitTestable());
    await tapOn(tester, 'Change group');
    await tapOn(tester, find.text('Group 1').last);
    expect(find.text('Group 1 is in $both'), findsOneWidget);
    await two.end(tester);
  });

  testWidgets('an animal in two groups is asked from its card as well', (tester) async {
    final two = await disagree({What.group}), anna = two.anna;
    await two.connect(two.ben);
    await two.show(tester, anna);
    await tapOn(tester, 'Herd');
    await tapOn(tester, find.text('0017').hitTestable());
    expect(find.text('To check, two phones disagree').hitTestable(), findsWidgets);
    await tapOn(tester, find.widgetWithText(OutlinedButton, 'Answer'));
    expect(find.text('Which group is 0017 in?'), findsOneWidget);
    await tapOn(tester, find.text('Group 5').last);
    await tapOn(tester, button('Save the answer'));
    expect(anna.farm.group(anna.animal('0017').group!)!.name, '5');
    expect(find.text('0017 is in Group 5'), findsWidgets);
    expect(find.widgetWithText(OutlinedButton, 'Answer'), findsNothing);
    await two.end(tester);
  });

  testWidgets('a tag used twice: one keeps it, the other gets its first tag', (tester) async {
    final two = await disagree({What.tag}), anna = two.anna;
    await two.connect();
    await two.show(tester, anna);
    await tapOn(tester, 'Work');
    await tapOn(tester, 'Which one is 0450?');
    expect(find.text('It is one animal'), findsOneWidget);
    await tapOn(tester, 'Heifer');
    await tapOn(tester, button('Save the answer'));
    expect(find.text("0450 is Ben's heifer"), findsOneWidget);
    expect(anna.animal('0450').kind, 'heifer');

    // The cow is still in the herd, and asks for a tag.
    expect(find.text('Cow, was 0450'), findsOneWidget);
    // The heading and the button at the bottom count her.
    expect(find.text('1').hitTestable(), findsNWidgets(2));
    await tapOn(tester, 'No tag yet');
    await tapOn(tester, 'First tag');
    expect(find.text('Was 0450'), findsOneWidget);
    expect(isOff(tester, 'Type the new number'), isTrue);
    await type(tester, '0450');
    await tester.pumpAndSettle();
    expect(isOff(tester, '0450 is already in the herd'), isTrue);
    await tapOn(tester, find.byIcon(Icons.backspace_outlined));
    await type(tester, '1');
    await tester.pumpAndSettle();
    await tapOn(tester, 'Save tag 0451');
    expect(anna.animal('0451').kind, 'cow');
    expect(anna.farm.withoutTag, isEmpty);
    expect(find.text('Nothing needs attention'), findsOneWidget);
    await two.end(tester);
  });

  testWidgets('a tag used twice can be one animal', (tester) async {
    final two = await disagree({What.tag}), anna = two.anna;
    await two.connect();
    await two.show(tester, anna);
    await tapOn(tester, 'Work');
    await tapOn(tester, 'Which one is 0450?');
    await tapOn(tester, 'It is one animal');
    await tapOn(tester, button('Save the answer'));
    expect(find.text('0450 is one animal'), findsOneWidget);
    expect(anna.farm.cattle.where((one) => one.tag == '0450'), hasLength(1));
    await two.end(tester);
  });

  testWidgets('who answers second sees who was first, and saves nothing', (tester) async {
    final two = await disagree({What.camp}), anna = two.anna, ben = two.ben;
    await two.connect();
    await two.show(tester, ben);
    await tapOn(tester, 'Work');
    await tapOn(tester, 'Where is Group 1?');
    await tapOn(tester, 'Valley');

    // Anna is faster. Her answer is online, and Ben's phone doesn't have it yet.
    final question = anna.farm.questions.single;
    await anna.book.answerQuestion(question.id, anna.camp('River'));
    await anna.sharing.contact();
    final before = ben.store.own.length;
    await tapOn(tester, button('Save the answer'));
    expect(find.text('Anna already answered'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^Group 1 is in River, \d\d:\d\d$')), findsOneWidget);
    expect(ben.store.own, hasLength(before));
    await tapOn(tester, 'Close');
    expect(ben.farm.group(ben.group('1').id)!.camp, ben.camp('River'));
    await two.end(tester);
  });

  testWidgets('both answer in the same second: the second one is told, and it is in the history', (
    tester,
  ) async {
    final two = await disagree({What.camp}), anna = two.anna, ben = two.ben;
    await two.connect();
    await two.show(tester, ben);
    await tapOn(tester, 'Work');
    await tapOn(tester, 'Where is Group 1?');
    await tapOn(tester, 'Valley');
    // Ben's phone looks, sees no answer, and saves. While it is sending, Anna's answer gets there first.
    final question = anna.farm.questions.single;
    ben.service.slow = const Duration(seconds: 2);
    await tester.tap(button('Save the answer'));
    while (ben.service.calls.last != 'send') {
      await tester.pump(const Duration(seconds: 1));
    }
    await anna.book.answerQuestion(question.id, anna.camp('River'));
    await anna.sharing.contact();
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    ben.service.slow = Duration.zero;
    expect(find.text('Anna already answered'), findsOneWidget);
    await tapOn(tester, 'Close');
    expect(ben.farm.group(ben.group('1').id)!.camp, ben.camp('River'));
    expect(ben.farm.records.where((one) => one.answers != null), hasLength(2));

    await tapOn(tester, 'Farm');
    expect(annaAnswered.hitTestable(), findsOneWidget);
    await tapOn(tester, 'Group 1');
    expect(find.text('A second answer'), findsOneWidget);
    expect(find.text('Anna was first, so it does not count'), findsOneWidget);
    await two.end(tester);
  });

  testWidgets('without signal nobody can answer, and one tap later works', (tester) async {
    final two = await disagree({What.camp}), anna = two.anna;
    await two.connect();
    await two.show(tester, anna);
    await tapOn(tester, 'Work');
    // The phone finds out only when it tries.
    anna.service.noSignal = true;
    await tapOn(tester, 'Where is Group 1?');
    await tapOn(tester, 'River');
    await tapOn(tester, button('Save the answer'));
    expect(anna.farm.questions, hasLength(1));
    expect(isOff(tester, 'Answer when there is signal'), isTrue);

    anna.service.noSignal = false;
    await anna.sharing.contact();
    await tester.pumpAndSettle();
    await tapOn(tester, button('Save the answer'));
    expect(anna.farm.questions, isEmpty);
    await two.end(tester);
  });

  testWidgets('later is fine, and a newer move closes the question by itself', (tester) async {
    final two = await disagree({What.camp}), anna = two.anna;
    await two.connect();
    await two.show(tester, anna);
    await tapOn(tester, 'Work');
    await tapOn(tester, 'Where is Group 1?');
    await tapOn(tester, 'Ask me later');
    expect(anna.farm.questions, hasLength(1));

    await tapOn(tester, 'Where is Group 1?');
    await two.ben.book.moveGroup(two.ben.group('1').id, camp: two.ben.camp('Hill'));
    await two.connect();
    await tester.pumpAndSettle();
    expect(find.textContaining('not a question any more'), findsOneWidget);
    await tapOn(tester, 'Close');
    expect(find.text('Nothing needs attention'), findsOneWidget);
    await two.end(tester);
  });

  testWidgets('a worker is not asked, and gets no Answer button', (tester) async {
    final two = await disagree({What.group}, ben: Profile.foreman), ben = two.ben;
    await two.connect();
    await two.anna.book.changeProfile('ben', Profile.worker);
    await two.connect();
    await two.show(tester, ben);
    await tapOn(tester, 'Work');
    expect(find.textContaining('Which group'), findsNothing);
    await tapOn(tester, 'Herd');
    await tapOn(tester, find.text('0017').hitTestable());
    expect(find.text('To check, two phones disagree').hitTestable(), findsWidgets);
    expect(find.widgetWithText(OutlinedButton, 'Answer'), findsNothing);
    await two.end(tester);
  });

  testWidgets('three questions, the sheets and the first tag fit on a small phone', (tester) async {
    final two = await disagree({What.camp, What.group, What.tag}), anna = two.anna;
    await two.connect();
    await two.show(tester, anna, width: 320, height: 560, text: 1.3);
    await tapOn(tester, find.textContaining('3 to answer').hitTestable());
    expect(find.text('Seen, answer later'), findsOneWidget);
    await savePicture(tester, 'two-phones-one-herd-small-1');
    for (final title in ['Where is Group 1?', 'Which group is 0017 in?', 'Which one is 0450?']) {
      await tapOn(tester, title);
      await tapOn(tester, 'Ask me later');
    }
    await tapOn(tester, 'Which one is 0450?');
    await tapOn(tester, 'Heifer');
    await savePicture(tester, 'two-phones-one-herd-small-2');
    await tapOn(tester, button('Save the answer'));
    await tapOn(tester, 'Seen, answer later');
    await tapOn(tester, 'Work');
    // The message at the bottom goes away by itself.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tapOn(tester, 'No tag yet');
    await tapOn(tester, 'First tag');
    await type(tester, '0451');
    await tester.pumpAndSettle();
    expect(find.text('Save tag 0451'), findsOneWidget);
    await savePicture(tester, 'two-phones-one-herd-small-3');
    await two.end(tester);
  });
}
