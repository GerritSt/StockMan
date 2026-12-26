import 'package:flutter/material.dart';

import '../look/look.dart';

/// The corners of a block, also of the photo above them.
const settingsCorners = BorderRadius.all(Radius.circular(16));

/// One block of the settings: a sign, what it is, and how it stands now. It has a colour and no edge.
class SettingsBlock extends StatelessWidget {
  const SettingsBlock(
    this.sign,
    this.title, {
    super.key,
    required this.line,
    this.attention = false,
    required this.onTap,
  });

  final IconData sign;
  final String title, line;

  /// Whether the [line] is something to look at.
  final bool attention;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      color: Look.tint,
      borderRadius: settingsCorners,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 124),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(sign, size: 28, color: Look.main),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Look.heading.copyWith(fontSize: 18, height: 1.2)),
                  const SizedBox(height: 2),
                  Text(
                    line,
                    style: Look.small.copyWith(fontSize: 15, color: attention ? Look.warning : null),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
