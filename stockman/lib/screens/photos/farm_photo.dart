import 'package:flutter/material.dart';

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
    openFacePhoto(context, FarmScope.of(context).book.me.farm, title: photoOfFarmWords, size: PhotoSize.farm);

Future<void> _open(BuildContext context) => FarmScope.of(context).farm.farmPhoto != null
    ? openFarmPhoto(context)
    : showLargePhoto(
        context,
        LandPhoto.standard,
        title: photoOfFarmWords,
        buttons: [
          (
            words: tr('Add your photo'),
            onTap: () {
              if (context.mounted) openFarmPhoto(context);
            },
          ),
        ],
      );
