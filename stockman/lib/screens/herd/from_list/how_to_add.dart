import 'package:flutter/material.dart';

import '../../look/popup.dart';
import '../add_cattle.dart';
import 'choose_file.dart';

/// Asks how the cattle come in: typed tag after tag, or from the farmer's own list.
Future<void> openHowToAdd(BuildContext context) => showSheet(
  context,
  title: 'Add cattle',
  builder: (sheet) {
    void go(Future<void> Function(BuildContext context) open) {
      Navigator.of(sheet).pop();
      open(context);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        FilledButton(onPressed: () => go(openAddCattle), child: const Text('Type the tags')),
        OutlinedButton(onPressed: () => go(openChooseFile), child: const Text('From an Excel list')),
        TextButton(onPressed: () => Navigator.of(sheet).pop(), child: const Text('Close')),
      ],
    );
  },
);
