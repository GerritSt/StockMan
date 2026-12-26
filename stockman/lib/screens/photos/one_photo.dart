import 'package:flutter/material.dart';

import '../../farm/farm_book.dart';
import '../../farm/photos.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../words/photo_words.dart';
import '../words/problem_words.dart';
import 'ask_photo.dart';
import 'large_photo.dart';

/// Opens one photo large, with who added it. [onChange] and [onRemove] are null for someone who may not do that.
Future<void> openPhoto(
  BuildContext context,
  FarmPhoto photo, {
  required String title,
  VoidCallback? onChange,
  VoidCallback? onRemove,
}) {
  final scope = FarmScope.of(context);
  return showLargePhoto(
    context,
    MemoryImage(photo.bytes),
    title: title,
    line: photoAddedWords(scope.farm, photo, today: scope.book.today),
    buttons: [
      if (onChange != null) (words: tr('Change photo'), onTap: onChange),
      if (onRemove != null) (words: tr('Remove photo'), onTap: onRemove),
    ],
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
    onRemove: () {
      if (context.mounted) removeFacePhoto(context, of);
    },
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
