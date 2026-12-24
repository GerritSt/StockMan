import 'package:flutter/material.dart';

/// Colours and sizes for the whole app. No page picks its own.
abstract final class Look {
  static const background = Colors.white;
  static const main = Color(0xFF1F5A3A);

  /// The space at the side of every page.
  static const side = 16.0;
}

ThemeData farmTheme() => ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: Look.main, surface: Look.background),
  scaffoldBackgroundColor: Look.background,
);
