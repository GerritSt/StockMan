import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../words/words.dart';
import '../../farm_scope.dart';
import '../../look/look.dart';
import '../../look/popup.dart';
import '../../words/problem_words.dart';

/// Asks for a photo of the vet's report: taken now, or one that is on the phone already, such as from
/// WhatsApp. Null when there is none.
Future<Uint8List?> askReportPhoto(BuildContext context) async {
  final phone = AppScope.of(context).phone, say = ScaffoldMessenger.of(context);
  final camera = await showSheet<bool>(
    context,
    title: tr('Photo of the report'),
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
  if (camera == null) return null;
  try {
    return await phone.takePhoto(camera: camera);
  } catch (problem) {
    say.showSnackBar(SnackBar(content: Text(problemWords(problem))));
    return null;
  }
}

/// The photo with rounded corners. When it can't be shown, it says so and the page goes on.
class ReportPhoto extends StatelessWidget {
  const ReportPhoto(this.photo, {super.key, this.height});

  final Uint8List photo;
  final double? height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: Image.memory(
      photo,
      height: height,
      fit: height == null ? BoxFit.fitWidth : BoxFit.cover,
      gaplessPlayback: true,
      semanticLabel: tr('Photo of the report'),
      errorBuilder: (_, _, _) => Container(
        height: height ?? 160,
        color: Look.tint,
        alignment: Alignment.center,
        child: Text(tr('This photo can\'t be shown')),
      ),
    ),
  );
}
