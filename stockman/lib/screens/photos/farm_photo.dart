import 'package:flutter/material.dart';

import '../../farm/people.dart';
import '../../farm/photos.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/land_photo.dart';
import '../words/photo_words.dart';
import 'ask_photo.dart';
import 'large_photo.dart';
import 'one_photo.dart';

/// The photo on the first page, with nothing on it but the name and the count. A tap opens it large, and only
/// there it can be added, changed or removed.
class FarmPhotoTop extends StatelessWidget {
  const FarmPhotoTop({super.key, required this.title, required this.line, required this.height});

  final String title, line;
  final double height;

  @override
  Widget build(BuildContext context) => LandPhoto(
    title: title,
    line: line,
    height: height,
    photo: FarmScope.of(context).farm.farmPhoto?.bytes,
    onTap: () => _open(context),
  );
}

/// Opens the farm's own photo, or asks for it when there is none.
Future<void> openFarmPhoto(BuildContext context) =>
    FarmScope.of(context).farm.farmPhoto == null ? _ask(context) : _open(context);

Future<void> _ask(BuildContext context) =>
    askFacePhoto(context, FarmScope.of(context).book.me.farm, title: photoOfFarmWords, size: PhotoSize.farm);

Future<void> _open(BuildContext context) {
  final scope = FarmScope.of(context), own = scope.farm.farmPhoto;
  void ask() {
    if (context.mounted) _ask(context);
  }

  return showLargePhoto(
    context,
    own == null ? LandPhoto.standard : MemoryImage(own.bytes),
    title: photoOfFarmWords,
    line: own == null ? '' : photoAddedWords(scope.farm, own, today: scope.book.today),
    buttons: [
      if (scope.can(Act.changeHerd)) ...[
        (words: own == null ? tr('Add your photo') : tr('Change photo'), onTap: ask),
        if (own != null)
          (
            words: tr('Remove photo'),
            onTap: () {
              if (context.mounted) removeFacePhoto(context, scope.book.me.farm);
            },
          ),
      ],
    ],
  );
}
