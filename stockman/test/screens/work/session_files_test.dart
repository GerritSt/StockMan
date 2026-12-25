import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/screens/farm_scope.dart';
import 'package:stockman/screens/look/look.dart';
import 'package:stockman/screens/work/session_files.dart';

import '../../output/known_answers.dart';
import '../../pictures.dart';
import '../../stand_ins.dart';

/// How the phone's own print window ends.
enum Ends { printed, cancelled, failed }

void main() {
  setUpAll(loadFonts);

  /// Shows the buttons. [save] stands in for the phone's own window to save a file.
  Future<void> open(WidgetTester tester, {SaveFile? save, double width = 360, double text = 1}) async {
    onPhone(tester, width: width, height: 160, text: text);
    final phone = testPhone();
    await tester.pumpWidget(
      AppScope(
        key: UniqueKey(),
        phone: Phone(
          account: phone.account,
          files: phone.files,
          service: phone.service,
          clock: phone.clock,
          newId: phone.newId,
          saveFile: save ?? phone.saveFile,
          pickFile: phone.pickFile,
          takePhoto: phone.takePhoto,
          sendText: phone.sendText,
          sendFile: phone.sendFile,
        ),
        openFarm: (_) async {},
        leaveFarm: () {},
        changeLanguage: (_) {},
        child: MaterialApp(
          theme: farmTheme(),
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            body: Center(
              child: Padding(padding: const EdgeInsets.all(8), child: SessionFiles(knownAnswers)),
            ),
          ),
        ),
      ),
    );
  }

  /// Stands in for the print window of Android. It asks for the page and then says how it ended. Gives the
  /// name and the page that it got.
  List<(String, Uint8List)> printWindow(WidgetTester tester, Ends ends) {
    const channel = MethodChannel('net.nfet.printing');
    final printed = <(String, Uint8List)>[];
    final messages = tester.binding.defaultBinaryMessenger;
    Future<ByteData?> tell(String what, Map<String, Object?> data) => messages.handlePlatformMessage(
      channel.name,
      channel.codec.encodeMethodCall(MethodCall(what, data)),
      null,
    );
    Future<void> window(Map<Object?, Object?> asked) async {
      final page = await tell('onLayout', {
        for (final MapEntry(:key, :value) in asked.entries) '$key': value,
      });
      printed.add((asked['name'] as String, channel.codec.decodeEnvelope(page!) as Uint8List));
      await tell('onCompleted', {
        'job': asked['job'],
        'completed': ends == Ends.printed,
        'error': ends == Ends.failed ? 'Unable to print' : null,
      });
    }

    // As on Android, the app hears first that the window opened.
    messages.setMockMethodCallHandler(channel, (call) async {
      Future(() => window(call.arguments as Map<Object?, Object?>));
      return 1;
    });
    addTearDown(() => messages.setMockMethodCallHandler(channel, null));
    return printed;
  }

  Future<void> tap(WidgetTester tester, String button) async {
    await tester.tap(find.text(button));
    await tester.pumpAndSettle();
  }

  testWidgets('Word and Excel go through the window of the phone, with the name of the group', (
    tester,
  ) async {
    final saved = <String>[];
    Future<bool> save(String name, Uint8List bytes) async {
      saved.add(name);
      return bytes.isNotEmpty;
    }

    await open(tester, save: save);
    await tap(tester, 'Word');
    expect(find.text('Word file saved'), findsOneWidget);
    await savePicture(tester, 'session-files-buttons');
    await open(tester, save: save);
    await tap(tester, 'Excel');
    expect(find.text('Excel file saved'), findsOneWidget);
    expect(saved, ['Group 1, 4 January 2027.docx', 'Group 1, 4 January 2027.xlsx']);
  });

  testWidgets('it says when saving was cancelled or failed', (tester) async {
    await open(tester, save: (_, _) async => false);
    await tap(tester, 'Excel');
    expect(find.text('Excel file not saved'), findsOneWidget);

    await open(tester, save: (_, _) => throw const FormatException('No space left'));
    await tap(tester, 'Word');
    expect(find.text('Word file not saved. Something went wrong. Try again.'), findsOneWidget);
  });

  for (final (ends, words) in const [
    (Ends.printed, 'Printed'),
    (Ends.cancelled, 'Not printed'),
    (Ends.failed, 'Not printed. Something went wrong. Try again.'),
  ]) {
    testWidgets('printing ends as ${ends.name}', (tester) async {
      final printed = printWindow(tester, ends);
      await open(tester);
      await tap(tester, 'Print');
      expect(find.text(words), findsOneWidget);
      final (name, page) = printed.single;
      expect(name, 'Group 1, 4 January 2027');
      expect(String.fromCharCodes(page.take(5)), '%PDF-');
    });
  }

  testWidgets('the three buttons fit on a small phone with large letters', (tester) async {
    await open(tester, width: 320, text: 1.3);
    expect(tester.takeException(), isNull);
    for (final button in ['Print', 'Word', 'Excel']) {
      expect(tester.getSize(find.widgetWithText(OutlinedButton, button)).height, greaterThanOrEqualTo(48));
    }
  });
}
