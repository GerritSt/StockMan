import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/screens/look/choices.dart';
import 'package:stockman/screens/look/ear_tag.dart';
import 'package:stockman/screens/look/header.dart';
import 'package:stockman/screens/look/look.dart';
import 'package:stockman/screens/look/number_pad.dart';
import 'package:stockman/screens/look/popup.dart';

import '../../pictures.dart';

/// The shared parts on their own, on an empty page with the button Open.
Future<void> showPage(WidgetTester tester, {Widget? body, Future<void> Function(BuildContext)? open}) async {
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: farmTheme(),
      home: Builder(
        builder: (context) => Scaffold(
          appBar: const FarmHeader('Group 2'),
          body: body ?? TextButton(onPressed: () => open!(context), child: const Text('Open')),
        ),
      ),
    ),
  );
  if (open == null) return;
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

/// The popup of the design where 0011 is weighed.
class _Weigh extends StatefulWidget {
  const _Weigh();

  @override
  State<_Weigh> createState() => _WeighState();
}

class _WeighState extends State<_Weigh> {
  final _typed = ValueNotifier('');
  String? _seen;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _typed,
    builder: (context, _) => Popup(
      top: AnimalTop(
        tag: '0011',
        colour: 'blue',
        title: 'Bonsmara cow',
        lines: [Text('4 jobs to do', style: Look.small)],
      ),
      pad: NumberPad.number(
        typed: _typed,
        button: FilledButton(
          onPressed: _typed.value.isEmpty ? null : () {},
          child: Text(_typed.value.isEmpty ? 'Save weight' : 'Save ${_typed.value} kg for 0011'),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          spacing: 10,
          children: [
            Text('${_typed.value} kg', style: Look.sheetTitle),
            Choices(
              const {'yes': 'Pregnant', 'no': 'Not pregnant', '?': 'Unsure'},
              picked: _seen,
              onPicked: (value) => setState(() => _seen = value),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(loadFonts);

  for (final (width, height, text) in [(360.0, 780.0, 1.0), (320.0, 600.0, 1.0), (320.0, 600.0, 1.3)]) {
    testWidgets('the popup and its number pad fit at $width wide with text $text times', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      debugDisableShadows = false; // Real shadows in the pictures.
      await showPage(
        tester,
        open: (context) => showPopupWithPad<void>(context, builder: (_) => const _Weigh()),
      );
      for (final key in ['4', '3', '8']) {
        await tester.tap(find.text(key));
      }
      await tester.tap(find.text('Not pregnant'));
      await tester.pumpAndSettle();
      expect(find.text('Save 438 kg for 0011').hitTestable(), findsOneWidget);
      if (width == 360) await savePicture(tester, 'look-and-pages-popup');
      if (text == 1.3) await savePicture(tester, 'look-and-pages-popup-small');

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(Popup), findsNothing);
      debugDisableShadows = true;
    });
  }

  testWidgets('the phone\'s keyboard covers no button of a popup or sheet', (tester) async {
    onPhone(tester, width: 320, height: 600);
    final box = Column(
      children: [
        const TextField(),
        FilledButton(onPressed: () {}, child: const Text('Save')),
      ],
    );
    for (final open in [
      (BuildContext context) => showPopup<void>(context, builder: (_) => box),
      (BuildContext context) => showSheet<void>(context, title: 'New group', builder: (_) => box),
    ]) {
      await showPage(tester, open: open);
      tester.view.viewInsets = const FakeViewPadding(bottom: 280 * 2);
      await tester.pumpAndSettle();
      expect(tester.getBottomLeft(find.text('Save')).dy, lessThan(600 - 280));
      expect(find.text('Save').hitTestable(), findsOneWidget);
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the title keeps its place when another page lies on top', (tester) async {
    onPhone(tester);
    final again = ValueNotifier(0);
    addTearDown(again.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: farmTheme(),
        home: ValueListenableBuilder(
          valueListenable: again,
          // Not const, so that the header is drawn again while the other page is open.
          builder: (_, count, _) => Scaffold(appBar: FarmHeader('Herd $count')),
        ),
      ),
    );
    final before = tester.getTopLeft(find.text('Herd 0')).dx;
    expect(before, Look.side);

    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push<void>(MaterialPageRoute(builder: (_) => const Scaffold(appBar: FarmHeader('Group 1'))));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Group 1')).dx, greaterThan(50));

    again.value = 1;
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Herd 1', skipOffstage: false)).dx, before);
  });

  testWidgets('another tag colour is picked from the sheet', (tester) async {
    onPhone(tester);
    String? picked;
    await showPage(
      tester,
      body: Padding(
        padding: const EdgeInsets.all(Look.side),
        child: TagColours(
          const ['blue', 'yellow', 'green', 'white'],
          picked: 'blue',
          onPicked: (colour) => picked = colour,
        ),
      ),
    );
    await tester.tap(find.byWidgetPredicate((one) => one is BlankTag && one.colour == 'green'));
    expect(picked, 'green');
    await tester.tap(find.byType(TagOutline));
    await tester.pumpAndSettle();
    expect(find.text('Blue'), findsNothing);
    await savePicture(tester, 'look-and-pages-colours');
    await tester.tap(find.text('Purple'));
    await tester.pumpAndSettle();
    expect(picked, 'purple');
  });

  testWidgets('a tag says its number and colour, and a long number is not cut off', (tester) async {
    onPhone(tester);
    await showPage(
      tester,
      body: Padding(
        padding: const EdgeInsets.all(Look.side),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final (index, colour) in tagColours.keys.indexed)
              EarTag(tag: ['0017', '17', 'N-02', 'ZA-00451'][index % 4], colour: colour),
            const EarTag(tag: '', colour: ''),
            const EarTag(tag: '0451', colour: 'blue', width: 128),
          ],
        ),
      ),
    );
    expect(find.bySemanticsLabel('0017, blue tag'), findsOneWidget);
    expect(find.bySemanticsLabel('No tag'), findsOneWidget);
    for (final tag in find.text('ZA-00451').evaluate()) {
      final number = tester.getRect(find.byElementPredicate((one) => one == tag));
      final shape = tester.getRect(
        find.ancestor(of: find.byElementPredicate((one) => one == tag), matching: find.byType(EarTag)),
      );
      expect(shape.contains(number.topLeft) && shape.contains(number.bottomRight), isTrue);
    }
    await savePicture(tester, 'look-and-pages-tags');
  });

  testWidgets('five kinds fit beside each other on a small phone, each on one line', (tester) async {
    onPhone(tester, width: 320, height: 600, text: 1.3);
    const kinds = {'cow': 'Cow', 'heifer': 'Heifer', 'bull': 'Bull', 'steer': 'Steer', 'calf': 'Calf'};
    await showPage(
      tester,
      body: Choices(kinds, picked: 'cow', onPicked: (_) {}),
    );
    final heights = {for (final kind in kinds.values) tester.getSize(find.text(kind)).height};
    expect(heights, hasLength(1));
  });

  testWidgets('a box is ticked, and says so to a screen reader', (tester) async {
    final reader = tester.ensureSemantics();
    var ticked = false;
    await showPage(
      tester,
      body: StatefulBuilder(
        builder: (context, change) => BoxButton(
          'Group 1',
          lines: const [CampName('Ridge')],
          ticked: ticked,
          onTap: () => change(() => ticked = !ticked),
        ),
      ),
    );
    await tester.tap(find.text('Group 1'));
    await tester.pump();
    expect(
      tester.getSemantics(find.byType(BoxButton)),
      containsSemantics(hasCheckedState: true, isChecked: true, hasTapAction: true),
    );
    reader.dispose();
  });
}
