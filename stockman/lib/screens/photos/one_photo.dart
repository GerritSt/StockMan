import 'package:flutter/material.dart';

import '../../farm/photos.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../words/photo_words.dart';
import '../words/problem_words.dart';
import 'ask_photo.dart';
import 'photo_box.dart';

/// Shows one photo large, with who added it. [onChange] and [onRemove] are null for someone who may not do that.
Future<void> openPhoto(
  BuildContext context,
  FarmPhoto photo, {
  required String title,
  VoidCallback? onChange,
  Future<void> Function()? onRemove,
}) {
  final scope = FarmScope.of(context);
  final added = photoAddedWords(scope.farm, photo, today: scope.book.today);
  return showSheet(
    context,
    title: title,
    builder: (sheet) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PhotoBox(photo.bytes, label: title),
        const SizedBox(height: 8),
        Text(added, style: Look.small),
        const SizedBox(height: 8),
        if (onChange != null)
          FilledButton(
            onPressed: () {
              Navigator.of(sheet).pop();
              onChange();
            },
            child: Text(tr('Change photo')),
          ),
        if (onRemove != null)
          SaveButton(
            tr('Remove photo'),
            quiet: true,
            warns: true,
            onSave: () async {
              await onRemove();
              if (sheet.mounted) Navigator.of(sheet).pop();
            },
          ),
        TextButton(onPressed: () => Navigator.of(sheet).pop(), child: Text(tr('Close'))),
      ],
    ),
  );
}

/// The one photo that stands for the farm or for a person: opens it when it is there, and else asks for it.
Future<void> openFacePhoto(
  BuildContext context,
  String of, {
  required String title,
  required PhotoSize size,
}) async {
  final book = FarmScope.of(context).book, say = ScaffoldMessenger.of(context);
  void tell(String words) => say.showSnackBar(SnackBar(content: Text(words)));

  Future<void> ask() async {
    try {
      final photo = await askPhoto(context, title: title, size: size);
      if (photo == null) return;
      await book.addPhoto(of, photo);
      tell(tr('The photo is saved'));
    } catch (problem) {
      tell(problemWords(problem));
    }
  }

  final now = book.farm.facePhoto(of);
  if (now == null) return ask();
  await openPhoto(
    context,
    now,
    title: title,
    onChange: () {
      if (context.mounted) ask();
    },
    onRemove: () async {
      await book.removePhotos(of);
      tell(tr('The photo is removed'));
    },
  );
}
