import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../words/words.dart';
import '../look/look.dart';

/// A photo with rounded corners. When it can't be shown, it says so and the page goes on.
class PhotoBox extends StatelessWidget {
  const PhotoBox(this.photo, {super.key, required this.label, this.width, this.height});

  final Uint8List photo;

  /// What a screen reader says.
  final String label;

  /// Without a height the whole photo is shown. With one it is cut to fit.
  final double? width, height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: Image.memory(
      photo,
      width: width,
      height: height,
      fit: height == null ? BoxFit.fitWidth : BoxFit.cover,
      gaplessPlayback: true,
      semanticLabel: label,
      errorBuilder: (_, _, _) => Container(
        width: width,
        height: height ?? 160,
        color: Look.tint,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(8),
        child: Text(tr('This photo can\'t be shown'), textAlign: TextAlign.center),
      ),
    ),
  );
}
