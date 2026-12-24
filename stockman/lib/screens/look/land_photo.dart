import 'package:flutter/material.dart';

import 'look.dart';

/// The land, with a name and a line on it.
class LandPhoto extends StatelessWidget {
  const LandPhoto({super.key, required this.title, required this.line, this.height = 150});

  final String title, line;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: height),
    decoration: const BoxDecoration(
      image: DecorationImage(
        image: AssetImage('assets/images/sample_farm.jpg'),
        fit: BoxFit.cover,
        alignment: Alignment(0, 0.24),
      ),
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Look.sheetTitle.copyWith(color: Colors.white, height: 1.1)),
          Text(line, style: Look.plain.copyWith(color: Colors.white)),
        ],
      ),
    ),
  );
}
