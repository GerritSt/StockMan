import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../words/words.dart';
import '../../photos/ask_photo.dart';
import '../../photos/photo_box.dart';
import '../../words/problem_words.dart';

String get _title => tr('Photo of the report');

/// Asks for a photo of the vet's report. Null when there is none.
Future<Uint8List?> askReportPhoto(BuildContext context) async {
  final say = ScaffoldMessenger.of(context);
  try {
    return await askPhoto(context, title: _title, size: PhotoSize.page);
  } catch (problem) {
    say.showSnackBar(SnackBar(content: Text(problemWords(problem))));
    return null;
  }
}

class ReportPhoto extends StatelessWidget {
  const ReportPhoto(this.photo, {super.key, this.height});

  final Uint8List photo;
  final double? height;

  @override
  Widget build(BuildContext context) => PhotoBox(photo, label: _title, height: height);
}
