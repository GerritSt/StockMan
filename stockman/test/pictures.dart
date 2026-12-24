import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Makes a picture of what a test shows, to lay beside the design. It goes to docs/build-log/pictures/.
/// Nothing happens unless the test runs with STOCKMAN_PICTURES=1, so normal runs stay fast.
///
/// Call [loadFonts] first in the test and give the size with [onPhone]. Text is boxes without it.
Future<void> savePicture(WidgetTester tester, String name) async {
  if (Platform.environment['STOCKMAN_PICTURES'] != '1') return;
  final view = tester.binding.renderViews.first;
  void drawAgain(RenderObject part) {
    part.markNeedsPaint();
    part.visitChildren(drawAgain);
  }

  // Tests draw a shadow as a black edge. The picture needs the real one.
  final without = debugDisableShadows;
  debugDisableShadows = false;
  drawAgain(view);
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    final image = await (view.debugLayer! as OffsetLayer).toImage(view.paintBounds);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('../docs/build-log/pictures/$name.png');
    await file.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
  });
  debugDisableShadows = without;
  drawAgain(view);
  await tester.pumpAndSettle();
}

/// A phone of this width, with text enlarged [text] times.
void onPhone(WidgetTester tester, {double width = 360, double height = 780, double text = 1}) {
  tester.view.physicalSize = Size(width, height) * 2;
  tester.view.devicePixelRatio = 2;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> loadFonts() async {
  final fonts = Directory('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts');
  Future<ByteData> read(String name) async =>
      ByteData.sublistView(await File('${fonts.path}/$name').readAsBytes());
  final text = FontLoader('Roboto');
  for (final weight in ['Regular', 'Medium', 'Bold']) {
    text.addFont(read('Roboto-$weight.ttf'));
  }
  await text.load();
  await (FontLoader('MaterialIcons')..addFont(read('MaterialIcons-Regular.otf'))).load();
}
