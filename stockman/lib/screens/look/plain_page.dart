import 'package:flutter/material.dart';

import '../../words/words.dart';
import 'header.dart';

/// Stands in for a screen that is not built yet, so that others can already open it.
class PlainPage extends StatelessWidget {
  const PlainPage(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: FarmHeader(title),
    body: Center(child: Text(tr('Not built yet'))),
  );
}

Future<T?> openPlainPage<T>(BuildContext context, String title) =>
    Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => PlainPage(title)));
