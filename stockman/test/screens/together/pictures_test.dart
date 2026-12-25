import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/breed.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/groups.dart';

import '../../pictures.dart';
import '../app_test.dart' show designFarm;
import 'two_phones.dart';

Future<void> scrollDown(WidgetTester tester) async {
  await tester.drag(find.byType(ListView).hitTestable().first, const Offset(0, -900));
  await tester.pumpAndSettle();
}

/// One afternoon from beginning to end on the farm of the design, to lay beside it.
void main() {
  setUpAll(loadFonts);

  testWidgets('an afternoon without signal, and what Anna is asked after it', (tester) async {
    final two = await TwoPhones.start(fill: designFarm), anna = two.anna, ben = two.ben;
    await two.loseSignal();
    await anna.book.moveGroup(anna.group('3').id, camp: anna.camp('Valley'));
    await anna.book.sortInto(anna.group('2').id, [anna.animal('0017').id]);
    await anna.book.addCattle([
      NewAnimal(tag: '0450', colour: 'blue', kind: 'cow', breed: Breed.pure('Nguni')),
    ]);
    await ben.book.moveGroup(ben.group('3').id, camp: ben.camp('Hill'));
    await ben.book.sortInto(ben.group('5').id, [ben.animal('0017').id]);
    await ben.book.addCattle([
      NewAnimal(tag: '0450', colour: 'blue', kind: 'heifer', breed: Breed.pure('Angus')),
    ]);
    await two.show(tester, anna);
    await savePicture(tester, 'two-phones-one-herd-1');
    await tapOn(tester, find.byIcon(Icons.cloud_off_outlined).hitTestable());
    await savePicture(tester, 'two-phones-one-herd-2');
    await tapOn(tester, 'Close');

    await two.connect();
    await tester.pumpAndSettle();
    await savePicture(tester, 'two-phones-one-herd-3');
    await tapOn(tester, find.textContaining('3 changes by Ben').hitTestable());
    await savePicture(tester, 'two-phones-one-herd-4');
    await tapOn(tester, 'Close');
    await scrollDown(tester);
    await savePicture(tester, 'two-phones-one-herd-11');
    await tapOn(tester, 'Work');
    await savePicture(tester, 'two-phones-one-herd-5');
    await tapOn(tester, 'Where is Group 3?');
    await tapOn(tester, 'Hill');
    await savePicture(tester, 'two-phones-one-herd-6');
    await tapOn(tester, button('Save the answer'));
    await tapOn(tester, 'Which one is 0450?');
    await savePicture(tester, 'two-phones-one-herd-7');
    await tapOn(tester, 'Angus heifer');
    await tapOn(tester, button('Save the answer'));
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    await tapOn(tester, 'No tag yet');
    await tapOn(tester, 'First tag');
    await type(tester, '0451');
    await tester.pumpAndSettle();
    await savePicture(tester, 'two-phones-one-herd-8');
    await tapOn(tester, find.byTooltip('Close').last);
    await tapOn(tester, find.byTooltip('Close'));

    await two.connect();
    await two.show(tester, ben);
    await savePicture(tester, 'two-phones-one-herd-9');
    await tapOn(tester, 'Farm');
    await scrollDown(tester);
    await tester.tap(find.text('Group 3').hitTestable());
    await tester.pumpAndSettle();
    await savePicture(tester, 'two-phones-one-herd-10');
    expect(find.text('Group 3 is in Hill'), findsOneWidget);
    await two.end(tester);
  });
}
