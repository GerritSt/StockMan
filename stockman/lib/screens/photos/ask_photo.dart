import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/popup.dart';

/// How large a photo is kept, as the dots on its longest side. Small enough for weak signal, and large enough for
/// what it is for: a page can be read, and an animal fills the phone.
enum PhotoSize {
  person(400),
  animal(900),
  farm(1200),
  page(1600);

  const PhotoSize(this.dots);

  final int dots;
}

/// Asks for a photo: taken now, or one that is on the phone already, such as from WhatsApp. Null when the person
/// changed their mind.
Future<Uint8List?> askPhoto(BuildContext context, {required String title, required PhotoSize size}) async {
  final phone = AppScope.of(context).phone;
  final camera = await showSheet<bool>(
    context,
    title: title,
    builder: (sheet) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        FilledButton(onPressed: () => Navigator.of(sheet).pop(true), child: Text(tr('Take a photo'))),
        OutlinedButton(
          onPressed: () => Navigator.of(sheet).pop(false),
          child: Text(tr('Choose one on this phone')),
        ),
        TextButton(onPressed: () => Navigator.of(sheet).pop(), child: Text(tr('Cancel'))),
      ],
    ),
  );
  return camera == null ? null : phone.takePhoto(camera: camera, longest: size.dots);
}
