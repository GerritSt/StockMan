import 'package:flutter/material.dart';

import '../../farm/farm_book.dart';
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
  final now = FarmScope.of(context).farm.facePhoto(of);
  if (now == null) return askFacePhoto(context, of, title: title, size: size);
  await openPhoto(
    context,
    now,
    title: title,
    onChange: () {
      if (context.mounted) askFacePhoto(context, of, title: title, size: size);
    },
    onRemove: () => removeFacePhoto(context, of),
  );
}

/// Asks for the photo of the farm or of a person, and says below whether it is saved.
Future<void> askFacePhoto(
  BuildContext context,
  String of, {
  required String title,
  required PhotoSize size,
}) => _tell(context, tr('The photo is saved'), (book) async {
  final photo = await askPhoto(context, title: title, size: size);
  if (photo != null) await book.addPhoto(of, photo);
  return photo != null;
});

/// Goes back to no photo of the farm or of a person, and says so below.
Future<void> removeFacePhoto(BuildContext context, String of) =>
    _tell(context, tr('The photo is removed'), (book) async {
      await book.removePhotos(of);
      return true;
    });

Future<void> _tell(BuildContext context, String done, Future<bool> Function(FarmBook book) save) async {
  final book = FarmScope.of(context).book, below = ScaffoldMessenger.of(context);
  String said;
  try {
    if (!await save(book)) return;
    said = done;
  } catch (problem) {
    said = problemWords(problem);
  }
  below.showSnackBar(SnackBar(content: Text(said)));
}
