import 'package:flutter/material.dart';

import '../../words/words.dart';
import 'look.dart';
import 'popup.dart';

/// One way to go on, with its sign.
typedef Way = (String words, IconData sign, Future<void> Function(BuildContext context) open);

/// A sheet with a few ways to go on. A tap closes the sheet and opens that page. [close] is what the last
/// button says, for when it can wait.
Future<void> openWays(BuildContext context, String title, List<Way> ways, {String? close}) async {
  final way = await showSheet<Way>(
    context,
    title: title,
    builder: (sheet) => Column(
      children: [
        for (final way in ways)
          ListTile(
            contentPadding: EdgeInsets.zero,
            horizontalTitleGap: 16,
            leading: Icon(way.$2),
            title: Text(way.$1, style: Look.strong.copyWith(fontSize: 18)),
            onTap: () => Navigator.of(sheet).pop(way),
          ),
        const SizedBox(height: 8),
        TextButton(onPressed: () => Navigator.of(sheet).pop(), child: Text(close ?? tr('Close'))),
      ],
    ),
  );
  if (context.mounted) await way?.$3(context);
}
