import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

/// A fixture replaces online map tiles and real device location in Demo.
Future<void> chooseDemoLocation(
  BuildContext context,
  void Function(double, double, String) select,
) async {
  final point = await showDialog<(double, double, String)>(
    context: context,
    builder: (context) => SimpleDialog(
      title: const Text('Choose a sample location'),
      children: [
        for (final p in [
          (-28.52, 27.24, 'North gate'),
          (-28.55, 27.23, 'Lower dam'),
          (-28.57, 27.28, 'River crossing'),
        ])
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, p),
            child: Text('${p.$3}  ·  ${p.$1}, ${p.$2}'),
          ),
      ],
    ),
  );
  if (point != null && context.mounted) select(point.$1, point.$2, point.$3);
}

Future<void> viewLocalDocument(
  BuildContext context,
  Uri uri,
  String title,
) async {
  final file = File.fromUri(uri);
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(
          child: file.path.endsWith('.pdf')
              ? FilledButton.icon(
                  icon: const Icon(Icons.save_alt),
                  label: const Text('Save a copy to view PDF'),
                  onPressed: () async {
                    final bytes = await file.readAsBytes();
                    await FilePicker.platform.saveFile(
                      fileName: 'stockman-demo.pdf',
                      bytes: bytes,
                    );
                  },
                )
              : InteractiveViewer(child: Image.file(file)),
        ),
      ),
    ),
  );
}
