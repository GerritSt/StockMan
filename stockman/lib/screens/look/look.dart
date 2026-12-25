import 'package:flutter/material.dart';

import '../../words/words.dart';

/// Colours, sizes and text for the whole app. No page picks its own.
///
/// They come from docs/design/mockups/2026-12-24-fourth-review/src/look.css.
abstract final class Look {
  static const background = Colors.white;

  /// Buttons, titles and everything that can be tapped.
  static const main = Color(0xFF354422);
  static const text = Color(0xFF1D2414);

  /// Smaller text that explains.
  static const quiet = Color(0xFF5D6650);

  /// Something to look at, such as a lame cow. Always with words, never the colour alone.
  static const warning = Color(0xFF8A4B00);
  static const warningTint = Color(0xFFFBF0DD);

  /// Work that is done.
  static const done = Color(0xFF4D6332);

  /// Lines between rows, and the edge of a box or button.
  static const line = Color(0xFFD7DED0);
  static const edge = Color(0xFFAEB9A0);

  /// The red line beside the tags, as in a paper herd book.
  static const tagLine = Color(0xFFCF8F80);

  /// Behind a row that is picked, and behind a quiet strip.
  static const picked = Color(0xFFF0F5E6);
  static const tint = Color(0xFFEEF2E7);

  /// The breeds of one animal beside each other, and the part that nobody knows.
  static const shares = [done, Color(0xFFC08A2E), Color(0xFF9C4A2F), Color(0xFF6D93A8)];
  static const notKnown = Color(0xFFC9D1BE);

  /// What darkens the page behind a popup or sheet.
  static const veil = Color(0x661D2414);

  /// The space beside text, and beside buttons and boxes.
  static const side = 18.0;
  static const boxSide = 14.0;

  /// The width of the column with ear tags in every list.
  static const tagColumn = 78.0;

  /// The font of an Android phone itself. A phone without it takes its own.
  static const _font = 'Roboto';

  static const plain = TextStyle(
    fontFamily: _font,
    fontSize: 16,
    height: 1.35,
    letterSpacing: 0,
    color: text,
  );
  static final small = plain.copyWith(fontSize: 14.5, color: quiet);
  static final strong = plain.copyWith(fontWeight: FontWeight.w500);
  static final heading = plain.copyWith(fontWeight: FontWeight.w700);
  static final sheetTitle = heading.copyWith(fontSize: 24, height: 1.2);
  static final pageTitle = heading.copyWith(fontSize: 25, height: 1.1, color: main);

  /// The words on a button. The button gives them their colour.
  static const button = TextStyle(
    fontFamily: _font,
    fontSize: 17,
    letterSpacing: 0,
    fontWeight: FontWeight.w500,
  );
}

/// Gives the buttons, fields and rows of Flutter the look of StockMan, so a page needs no colours.
ThemeData farmTheme() {
  const edge = BorderSide(color: Look.edge);
  final round = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  final field = OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: edge);

  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Look.main,
      primary: Look.main,
      surface: Look.background,
      onSurface: Look.text,
      onSurfaceVariant: Look.quiet,
    ),
    scaffoldBackgroundColor: Look.background,
    textTheme: const TextTheme(bodyMedium: Look.plain),

    // The one main button of a page. It is as wide as its place, so in a row it needs an Expanded.
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        shape: round,
        textStyle: Look.button,
        foregroundBuilder: _inTheMiddle,
        disabledBackgroundColor: const Color(0xFFE3E7DC),
        disabledForegroundColor: const Color(0xFF59624F),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: round,
        foregroundBuilder: _inTheMiddle,
        side: edge,
        textStyle: Look.strong,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48), shape: round, textStyle: Look.strong),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: Look.main,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      extendedTextStyle: Look.button,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Look.background,
      hintStyle: const TextStyle(color: Look.quiet),
      border: field,
      enabledBorder: field,
      focusedBorder: field.copyWith(borderSide: const BorderSide(color: Look.main, width: 2)),
    ),

    // A row that opens something: an ear tag or sign, a title, a small line and an arrow.
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.fromLTRB(15, 4, 8, 4),
      minTileHeight: 60,
      horizontalTitleGap: 24,
      titleTextStyle: Look.strong,
      subtitleTextStyle: Look.small,
      iconColor: Look.main,
      shape: const Border(bottom: BorderSide(color: Look.line)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Look.text,
      contentTextStyle: Look.plain.copyWith(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}

/// The two thin lines under a page title or heading, as in a paper herd book.
class DoubleLine extends StatelessWidget {
  const DoubleLine({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 3,
    width: double.infinity,
    child: DecoratedBox(
      decoration: BoxDecoration(
        border: Border.symmetric(horizontal: BorderSide(color: Look.main)),
      ),
    ),
  );
}

/// The heading of one part of a page, with a [number] of things to look at when there is one.
class PartHeading extends StatelessWidget {
  const PartHeading(this.title, {super.key, this.number});

  final String title;
  final int? number;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(Look.side, 22, Look.side, 8),
        child: Row(
          children: [
            Expanded(child: Text(title, style: Look.heading)),
            if (number != null) Text('$number', style: Look.strong.copyWith(color: Look.warning)),
          ],
        ),
      ),
      const DoubleLine(),
    ],
  );
}

/// The name of a camp with its sign, so that nobody takes it for a group. Empty without a camp.
class CampName extends StatelessWidget {
  const CampName(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) => name.isEmpty
      ? const SizedBox.shrink()
      : Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.place_outlined, size: 16, color: Look.quiet, semanticLabel: tr('Camp')),
            const SizedBox(width: 2),
            Flexible(
              child: Text(name, style: Look.small, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        );
}

/// Words of a button that need a second line stay in the middle of it.
Widget _inTheMiddle(BuildContext _, Set<WidgetState> _, Widget? words) =>
    DefaultTextStyle.merge(textAlign: TextAlign.center, child: words ?? const SizedBox());
