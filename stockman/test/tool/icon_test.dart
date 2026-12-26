import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

/// The app's icon: the bull that Gerrit drew, in the parts that Android puts together.
void main() {
  String read(String path) => File(path).readAsStringSync();
  const res = 'android/app/src/main/res';
  List<String> inside(String text, String before, String after) => [
    for (final match in RegExp('$before(.*?)$after').allMatches(text)) match[1]!,
  ];

  final bull = inside(
    read('$res/values/bull.xml'),
    '<string name="bull_(?:horns|head)" translatable="false">',
    '</string>',
  );

  test('Android draws the same bull as the picture of it', () {
    final picture = read('assets/icon/stockman.svg');
    expect(bull, hasLength(2));
    expect(inside(picture, '<path id="(?:horns|head)" d="', '"'), bull);
    final shadow = inside(read('$res/values/bull.xml'), '"bull_long_shadow" translatable="false">', '<');
    expect(shadow, hasLength(1));
    expect(inside(picture, '<path id="long" d="', '"'), shadow);
  });

  test('the horns have the colour of the face', () {
    final light = inside(
      read('$res/drawable-v26/icon_bull.xml').replaceAll('\n', ' '),
      '<gradient ',
      '</gradient>',
    );
    // The first is the long shadow, then the head, and the horns over it.
    expect(light, hasLength(3));
    expect(light[1], light[2]);
  });

  test('no phone cuts off the horns, however it shapes its icons', () {
    // The page is 108 wide, and Android never cuts inside a circle of 66 in its middle.
    for (final part in bull) {
      final numbers = [for (final one in RegExp(r'-?\d+(\.\d+)?').allMatches(part)) double.parse(one[0]!)];
      expect(numbers.length.isEven, isTrue);
      for (var i = 0; i < numbers.length; i += 2) {
        expect(sqrt(pow(numbers[i] - 54, 2) + pow(numbers[i + 1] - 54, 2)), lessThan(33));
      }
    }
  });

  test('the phone gets this icon', () {
    expect(read('android/app/src/main/AndroidManifest.xml'), contains('android:icon="@mipmap/ic_launcher"'));
    final icon = read('$res/mipmap-anydpi-v26/ic_launcher.xml');
    expect(inside(icon, '<(?:background|foreground|monochrome) android:drawable="', '"'), [
      '@drawable/icon_ground',
      '@drawable/icon_bull',
      '@drawable/bull',
    ]);
  });
}
