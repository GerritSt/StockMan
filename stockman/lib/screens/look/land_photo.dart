import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'look.dart';

/// The land, with a name and a line on it.
class LandPhoto extends StatelessWidget {
  const LandPhoto({
    super.key,
    required this.title,
    required this.line,
    this.height = 150,
    this.photo,
    this.onTap,
    this.opens = false,
  });

  final String title, line;
  final double height;

  /// The farmer's own photo. Without it the app shows its own.
  final Uint8List? photo;

  final VoidCallback? onTap;

  /// Whether an arrow says that a tap opens a page.
  final bool opens;

  /// The photo of the app itself.
  static const standard = AssetImage('assets/images/sample_farm.jpg');

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: height),
        decoration: BoxDecoration(
          // Behind a photo that can't be shown, so that the name can still be read.
          color: Look.main,
          image: photo == null
              ? const DecorationImage(image: standard, fit: BoxFit.cover, alignment: Alignment(0, 0.24))
              : DecorationImage(image: MemoryImage(photo!), fit: BoxFit.cover, onError: (_, _) {}),
        ),
        child: Container(
          constraints: BoxConstraints(minHeight: height),
          alignment: Alignment.bottomLeft,
          padding: const EdgeInsets.fromLTRB(Look.side, 40, Look.side, 14),
          // Darker at the bottom, so that the name can be read on any photo.
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(0, -0.2),
              end: Alignment.bottomCenter,
              colors: [Color(0x00141A0D), Color(0xCC141A0D)],
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Look.sheetTitle.copyWith(color: Colors.white, height: 1.1)),
                    Text(line, style: Look.plain.copyWith(color: Colors.white)),
                  ],
                ),
              ),
              if (opens) const Icon(Icons.chevron_right, color: Colors.white),
            ],
          ),
        ),
      ),
    ),
  );
}
