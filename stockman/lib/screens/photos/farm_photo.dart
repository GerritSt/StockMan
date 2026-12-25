import 'package:flutter/material.dart';

import '../../farm/people.dart';
import '../../farm/photos.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/land_photo.dart';
import '../look/word_button.dart';
import '../words/photo_words.dart';
import 'ask_photo.dart';
import 'one_photo.dart';

/// The photo on the first page. While the farm has none of its own it says so. After that a tap on the photo
/// opens it, to change or remove it there.
class FarmPhotoTop extends StatelessWidget {
  const FarmPhotoTop({super.key, required this.title, required this.line, required this.height});

  final String title, line;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), own = scope.farm.farmPhoto;
    final mayChange = scope.can(Act.changeHerd);
    return LandPhoto(
      title: title,
      line: line,
      height: height,
      photo: own?.bytes,
      onTap: own == null ? null : () => openFarmPhoto(context),
      corner: own != null || !mayChange
          ? null
          : WordButton(tr('Add your photo'), colour: Colors.white, onPressed: () => openFarmPhoto(context)),
    );
  }
}

/// Opens the photo of the farm, or asks for it when there is none.
Future<void> openFarmPhoto(BuildContext context) {
  final scope = FarmScope.of(context), own = scope.farm.farmPhoto;
  if (own != null && !scope.can(Act.changeHerd)) return openPhoto(context, own, title: photoOfFarmWords);
  return openFacePhoto(context, scope.book.me.farm, title: photoOfFarmWords, size: PhotoSize.farm);
}
