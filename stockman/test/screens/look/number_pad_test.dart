import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/screens/look/look.dart';
import 'package:stockman/screens/look/number_pad.dart';

void main() {
  final typed = ValueNotifier('');
  setUp(() => typed.value = '');

  Future<void> show(WidgetTester tester, NumberPad pad) => tester.pumpWidget(
    MaterialApp(
      theme: farmTheme(),
      home: Scaffold(body: pad),
    ),
  );

  testWidgets('0451 typed without waiting for the screen reads 0451', (tester) async {
    await show(tester, NumberPad.tag(typed: typed));
    // Every finger is down before the first one is up, and nothing is drawn in between. The keys count in
    // the order in which the fingers came down.
    final fingers = [
      for (final key in ['0', '4', '5', '1']) await tester.startGesture(tester.getCenter(find.text(key))),
    ];
    for (final finger in fingers.reversed) {
      await finger.up();
    }
    expect(typed.value, '0451');
    await tester.pump();
  });

  testWidgets('a number typed right after Add belongs to the next animal', (tester) async {
    final added = <String>[];
    await show(
      tester,
      NumberPad.tag(
        typed: typed,
        button: FilledButton(
          onPressed: () {
            added.add(typed.value);
            typed.value = '';
          },
          child: const Text('Add'),
        ),
      ),
    );
    for (final key in ['0', '0', '1', '7', 'Add', '1', '7', 'Add', '0', '4', '5', '1', 'Add']) {
      await tester.tap(find.text(key));
    }
    expect(added, ['0017', '17', '0451']);
    await tester.pump();
  });

  testWidgets('a finger that slips off the key still counts', (tester) async {
    await show(tester, NumberPad.tag(typed: typed));
    await tester.drag(find.text('5'), const Offset(60, 40));
    await tester.pump();
    expect(typed.value, '5');
  });

  testWidgets('letters and a dash, at most 8', (tester) async {
    await show(tester, NumberPad.tag(typed: typed));
    await tester.tap(find.text('ABC'));
    await tester.pump();
    await tester.tap(find.text('N'));
    await tester.tap(find.text('-'));
    await tester.tap(find.text('123'));
    await tester.pump();
    for (var i = 0; i < 9; i++) {
      await tester.tap(find.text('2'));
    }
    expect(typed.value, 'N-222222');
    await tester.tap(find.bySemanticsLabel('Delete'));
    expect(typed.value, 'N-22222');
    await tester.pump();
  });

  testWidgets('a weight has at most four numbers and one after the point', (tester) async {
    await show(tester, NumberPad.number(typed: typed));
    expect(find.text('ABC'), findsNothing);
    for (final key in ['3', '4', '8', '.', '.', '5', '5']) {
      await tester.tap(find.text(key));
    }
    expect(typed.value, '348.5');
    typed.value = '1234';
    await tester.tap(find.text('5'));
    expect(typed.value, '1234');
    await tester.pump();
  });

  testWidgets('a screen reader can type', (tester) async {
    final reader = tester.ensureSemantics();
    await show(tester, NumberPad.tag(typed: typed));
    tester.semantics.tap(find.semantics.byLabel('7'));
    expect(typed.value, '7');
    await tester.pump();
    reader.dispose();
  });
}
