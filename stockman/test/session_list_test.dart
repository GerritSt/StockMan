import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/src/features/activities/activity_book.dart';
import 'package:stockman/src/features/activities/journal.dart';
import 'package:stockman/src/features/activities/look.dart';
import 'package:stockman/src/features/activities/session_review.dart';
import 'package:stockman/src/features/activities/session_view.dart';
import 'package:stockman/src/models/cattle_profile.dart';

class _Journal implements ActivityJournal {
  final rows = <Map<String, dynamic>>[];
  bool fail = false;
  @override
  Future<List<Map<String, dynamic>>> read() async => [...rows];
  @override
  Future<void> append(Map<String, dynamic> action) async {
    if (fail) throw StateError('Storage failed');
    rows.add(action);
  }
}

/// Stands in for the phone's own save window.
class _Picker extends FilePicker {
  final names = <String>[];
  String? answer;
  bool broken = false;
  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async {
    names.add(fileName!);
    if (broken) throw const FileSystemException('No space left');
    return answer;
  }
}

void main() {
  late _Journal journal;
  late ActivityBook book;
  late FieldSession s;
  late _Picker picker;

  setUpAll(() async {
    final dir =
        '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
    final roboto = FontLoader('Roboto');
    for (final weight in ['Regular', 'Medium', 'Bold']) {
      final bytes = await File('$dir/Roboto-$weight.ttf').readAsBytes();
      roboto.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await roboto.load();
  });

  Cattle cow(String id, String tag, String colour) => Cattle(
    id: id,
    tagNumber: tag,
    tagColour: colour,
    sex: 'Cow',
    breed: {'Bonsmara': 100.0},
    farmId: 'north',
    campId: 'ridge',
  );

  setUp(() async {
    FilePicker.platform = picker = _Picker();
    journal = _Journal();
    book = await ActivityBook.open('u', journal);
    final list = [
      cow('a', '0017', 'Blue'),
      cow('b', '17', 'Yellow'),
      cow('c', 'B-04', 'Blue'),
    ];
    s = await book.start(
      (
        farmId: 'north',
        campId: 'ridge',
        label: 'Sample Farm / Ridge',
        load: () async => list,
      ),
      list,
      [
        ActivityJob(book.templates.firstWhere((t) => t.id == 'weight')),
        ActivityJob(
          book.templates.firstWhere((t) => t.id == 'vaccine'),
          product: 'Sample',
          batch: '007',
        ),
      ],
    );
  });

  Future<void> weigh(String id) =>
      book.record(s.id, id, 'weight', raw: '348.5');
  Future<void> dose(String id) =>
      book.record(s.id, id, 'vaccine', raw: 'confirmed');
  Future<void> skip(String id) =>
      book.record(s.id, id, 'vaccine', skip: 'Needs review');
  Future<void> resolveAll() async {
    for (final id in ['a', 'b', 'c']) {
      await weigh(id);
    }
    await dose('a');
    await skip('b');
    await dose('c');
  }

  Future<void> open(
    WidgetTester tester, {
    double width = 360,
    double scale = 1,
    Widget? page,
  }) async {
    tester.view.physicalSize = Size(width, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: herdbookTheme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => page ?? SessionView(book: book, session: s),
                ),
              ),
              child: const Text('Open list'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open list'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  testWidgets('every job has words, and open cattle lead the list', (
    tester,
  ) async {
    await weigh('a');
    await dose('a');
    await weigh('b');
    await skip('b');
    for (final (width, scale) in [(360.0, 1.0), (320.0, 1.3)]) {
      await open(tester, width: width, scale: scale);
      expect(tester.takeException(), isNull);
    }
    await open(tester);
    expect(find.text('Weigh · Outstanding'), findsOneWidget);
    expect(find.text('Vaccinate · Outstanding'), findsOneWidget);
    expect(find.text('Weighed · 348.5 kg'), findsNWidgets(2));
    expect(find.text('Vaccinated · Sample · 007'), findsOneWidget);
    expect(find.text('Vaccinate · Skipped · Needs review'), findsOneWidget);
    expect(find.textContaining('1 of 3 cattle need work'), findsOneWidget);
    expect(top(tester, 'Outstanding · 1'), lessThan(top(tester, 'B-04')));
    expect(top(tester, 'B-04'), lessThan(top(tester, 'Skipped jobs · 1')));
    expect(top(tester, 'Skipped jobs · 1'), lessThan(top(tester, '17')));
    expect(top(tester, '17'), lessThan(top(tester, 'Finished · 1')));
    expect(top(tester, 'Finished · 1'), lessThan(top(tester, '0017')));

    await tap(tester, 'Only outstanding');
    expect(find.text('B-04'), findsOneWidget);
    expect(find.text('0017'), findsNothing);
    await tap(tester, 'All cattle');
    await tester.enterText(find.byType(TextField), '17');
    await tester.pumpAndSettle();
    expect(find.text('Finished · 1'), findsNothing);
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('b'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const ValueKey('a'))).dy),
    );
  });

  testWidgets('review leads back to open cattle and exports a backup', (
    tester,
  ) async {
    await weigh('a');
    await open(tester);
    expect(find.text('Review and finish'), findsNothing);
    await tap(tester, 'Review session');
    expect(find.text('Finish session'), findsNothing);
    picker.answer = 'content://copy';
    await tap(tester, 'Export without finishing');
    await tester.drag(find.byType(ListView), const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(find.textContaining('Excel copy saved'), findsOneWidget);
    expect(picker.names.single, startsWith('StockMan-'));
    expect(picker.names.single, contains('-Ridge-'));
    expect(picker.names.single, endsWith('-1.xlsx'));
    await tap(tester, 'Continue · 3 cattle outstanding');
    expect(find.text('Review session'), findsOneWidget);
    expect(s.closed, isFalse);
  });

  for (final width in [320.0, 360.0, 390.0, 412.0]) {
    testWidgets('a second tap on Finish keeps the session open at $width', (
      tester,
    ) async {
      await resolveAll();
      await open(tester, width: width, scale: width == 320 ? 1.3 : 1);
      await tester.tap(find.text('Review and finish'));
      await tester.pumpAndSettle();
      final button = tester.getRect(find.byType(FilledButton));
      for (final part in [0.05, 0.5, 0.95]) {
        final at = Offset(button.center.dx, button.top + button.height * part);
        await tester.tapAt(at);
        await tester.pump();
        expect(find.text('Finish session?'), findsOneWidget);
        await tester.tapAt(at);
        await tester.pumpAndSettle();
        expect(find.text('Finish session?'), findsNothing);
      }
      expect(s.closed, isFalse);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('finishing leads to export, and export says how it went', (
    tester,
  ) async {
    await resolveAll();
    await open(tester);
    await tap(tester, 'Review and finish');
    await tap(tester, 'Finish session');
    journal.fail = true;
    await tap(tester, 'Finish session');
    expect(find.textContaining('Could not confirm the save'), findsOneWidget);
    expect(s.closed, isFalse);
    journal.fail = false;
    await tap(tester, 'Finish session');
    expect(s.closed, isTrue);
    expect(find.text('Session finished'), findsOneWidget);
    expect(find.textContaining('5 done · 1 skipped'), findsOneWidget);

    await tap(tester, 'Excel');
    expect(find.textContaining('Nothing was exported'), findsOneWidget);
    picker.broken = true;
    await tap(tester, 'Excel');
    expect(find.textContaining('was not saved'), findsOneWidget);
    expect(find.textContaining('still on this phone'), findsOneWidget);
    picker
      ..broken = false
      ..answer = 'content://copy';
    await tap(tester, 'Try again');
    expect(find.textContaining('Excel copy saved'), findsOneWidget);
    expect(find.textContaining(picker.names.last), findsOneWidget);

    await tap(tester, '0017');
    expect(find.text('Locked results'), findsOneWidget);
    await tap(tester, 'Back to results');
    await tap(tester, 'Done');
    expect(find.text('Open list'), findsOneWidget);
  });

  testWidgets('a finished session opens on its results', (tester) async {
    await resolveAll();
    await book.finish(s.id);
    await open(
      tester,
      page: SessionReview(book: book, session: s),
    );
    expect(find.text('Excel'), findsOneWidget);
    expect(find.text('Vaccinate · Skipped · Needs review'), findsOneWidget);
    expect(find.textContaining('Finish session'), findsNothing);
  });
}
