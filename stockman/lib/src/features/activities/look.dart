import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../models/cattle_profile.dart';
import 'activity_book.dart';

/// The agreed colours. The study in docs/design/mockups shows them in use.
abstract final class Herdbook {
  static const deep = darkGreen;
  static const leaf = Color(0xff4d6332);
  static const paper = Color(0xfffffaf1);
  static const ink = Color(0xff1d2414);
  static const dim = Color(0xff5d6650);
  static const line = Color(0xffd9c9ad);
  static const ground = baige;
  static const field = Color(0xff948567);
  static const focus = Color(0xffc77700);
  static const amber = Color(0xff834a00);
  static const danger = Color(0xff8f1d12);
  static const done = Color(0xfff4f7e9);
  static const doneLine = Color(0xff788f56);
  static const skipped = Color(0xfffff4d7);
  static const skippedLine = Color(0xffc79a55);
  static const note = Color(0xffe5eccf);
  static const problem = Color(0xfffbe3de);
  static const problemLine = Color(0xffd79a90);
}

/// Every Activities route uses this theme, inside Demo and Development.
ThemeData herdbookTheme() {
  // Keeps the phone's own font, which a bare TextStyle would drop.
  final words = ThemeData().textTheme;
  final bold = words.labelLarge!.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.bold,
    letterSpacing: 0,
  );
  const pill = StadiumBorder();
  const button = Size(48, 50);
  final box = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: Herdbook.field),
  );
  OutlineInputBorder edge(Color colour) =>
      box.copyWith(borderSide: BorderSide(color: colour, width: 3));
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Herdbook.deep).copyWith(
      primary: Herdbook.deep,
      onPrimary: Herdbook.paper,
      surface: Herdbook.paper,
      onSurface: Herdbook.ink,
      onSurfaceVariant: Herdbook.dim,
      outline: Herdbook.field,
      outlineVariant: Herdbook.line,
      error: Herdbook.danger,
    ),
    scaffoldBackgroundColor: Herdbook.ground,
    dividerColor: Herdbook.line,
    appBarTheme: AppBarTheme(
      backgroundColor: Herdbook.ground,
      foregroundColor: Herdbook.ink,
      scrolledUnderElevation: 0,
      titleTextStyle: words.titleLarge!.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: Herdbook.ink,
      ),
    ),
    cardTheme: CardThemeData(
      color: Herdbook.paper,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Herdbook.line),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Herdbook.deep,
        foregroundColor: Herdbook.paper,
        disabledBackgroundColor: const Color(0xff83886d),
        disabledForegroundColor: Herdbook.paper,
        minimumSize: button,
        shape: pill,
        textStyle: bold,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: Herdbook.paper,
        foregroundColor: Herdbook.ink,
        side: const BorderSide(color: Herdbook.doneLine),
        minimumSize: button,
        shape: pill,
        textStyle: bold,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Herdbook.deep,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        textStyle: bold.copyWith(fontSize: 14),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: box,
      enabledBorder: box,
      focusedBorder: edge(Herdbook.focus),
      errorBorder: box.copyWith(
        borderSide: const BorderSide(color: Herdbook.danger),
      ),
      focusedErrorBorder: edge(Herdbook.danger),
      errorMaxLines: 2,
    ),
  );
}

const pageTitle = TextStyle(
  fontSize: 26,
  height: 1.2,
  fontWeight: FontWeight.bold,
  letterSpacing: -0.4,
  color: Herdbook.ink,
);

/// The small spaced line above a title, such as the farm and camp.
class Kicker extends StatelessWidget {
  const Kicker(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text.replaceAll(' / ', ' · ').toUpperCase(),
    style: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.bold,
      letterSpacing: 1.5,
      color: Herdbook.leaf,
    ),
  );
}

/// The one bar above every screen.
class StockHeader extends StatelessWidget implements PreferredSizeWidget {
  const StockHeader({super.key, this.note = '', this.action});
  final String note;
  final Widget? action;

  @override
  Size get preferredSize => const Size.fromHeight(52);

  @override
  Widget build(BuildContext context) => AppBar(
    toolbarHeight: 52,
    automaticallyImplyLeading: false,
    backgroundColor: Herdbook.deep,
    foregroundColor: Herdbook.paper,
    scrolledUnderElevation: 0,
    titleSpacing: 16,
    title: Row(
      children: [
        const CustomPaint(size: Size.square(30), painter: _Horns()),
        const SizedBox(width: 10),
        const Text(
          'StockMan',
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: Herdbook.paper,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            note,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Color(0xffe2eac5)),
          ),
        ),
      ],
    ),
    actions: [action ?? const SizedBox(width: 16)],
  );
}

class _Horns extends CustomPainter {
  const _Horns();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 40);
    canvas.drawPath(
      Path()
        ..moveTo(3, 5)
        ..quadraticBezierTo(4, 13, 14, 12)
        ..lineTo(20, 10)
        ..lineTo(26, 12)
        ..quadraticBezierTo(36, 13, 37, 5)
        ..moveTo(12, 14)
        ..quadraticBezierTo(2, 11, 4, 17)
        ..lineTo(12, 20)
        ..lineTo(15, 32)
        ..quadraticBezierTo(20, 37, 25, 32)
        ..lineTo(28, 20)
        ..lineTo(36, 17)
        ..quadraticBezierTo(38, 11, 28, 14)
        ..moveTo(15, 29)
        ..quadraticBezierTo(20, 26, 25, 29)
        ..moveTo(14, 20)
        ..lineTo(16, 21)
        ..moveTo(26, 20)
        ..lineTo(24, 21),
      Paint()
        ..color = Herdbook.paper
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_Horns old) => false;
}

/// Colour, breed and sex, such as Blue · Bonsmara cow. Leaves out what the
/// record does not say.
String animalTitle(Cattle a) {
  final breeds = a.breed?.keys.join(' / ') ?? '';
  final sex = a.sex?.trim().toLowerCase() ?? '';
  final kind = [
    if (breeds.isNotEmpty) breeds,
    if (sex.isNotEmpty) breeds.isEmpty ? a.sex!.trim() : sex,
  ].join(' ');
  return [
    if (a.tagColour?.trim().isNotEmpty ?? false) a.tagColour!.trim(),
    if (kind.isNotEmpty) kind,
  ].join(' · ');
}

/// The ear tag as the animal wears it, with the full number.
class TagBadge extends StatelessWidget {
  const TagBadge(this.animal, {super.key});
  final Cattle animal;

  @override
  Widget build(BuildContext context) {
    final (fill, line, ink) = switch (animal.tagColour?.trim().toLowerCase()) {
      'blue' => (0xffc1d8e3, 0xff80acbf, 0xff163440),
      'yellow' => (0xfff9df84, 0xffdfbf68, 0xff44300f),
      'green' => (0xffc5d9aa, 0xff93ae70, 0xff24350f),
      'orange' => (0xfff6c390, 0xffd99a57, 0xff4a2605),
      'red' => (0xfff0b5ab, 0xffcf8075, 0xff4d120a),
      'pink' => (0xfff3c6d5, 0xffd592aa, 0xff4b1427),
      _ => (0xffffffff, Herdbook.field.toARGB32(), Herdbook.ink.toARGB32()),
    };
    final tag = animal.tagNumber.trim();
    return CustomPaint(
      painter: _Tag(Color(fill), Color(line)),
      child: Container(
        height: 54,
        constraints: const BoxConstraints(minWidth: 63, maxWidth: 110),
        padding: const EdgeInsets.fromLTRB(7, 17, 7, 5),
        child: Center(
          widthFactor: 1,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              tag.isEmpty ? 'No tag' : tag,
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends CustomPainter {
  const _Tag(this.fill, this.line);
  final Color fill, line;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(:width, :height) = size;
    final shape = Path()
      ..addPolygon([
        Offset(0, height * .22),
        Offset(width * .28, 0),
        Offset(width * .72, 0),
        Offset(width, height * .22),
        Offset(width, height),
        Offset(0, height),
      ], true);
    final join = Paint()
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 3;
    canvas.drawPath(shape, join..color = fill);
    canvas.drawPath(
      shape,
      join
        ..color = line
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(
      Offset(width / 2, 9),
      3.5,
      Paint()..color = Herdbook.paper,
    );
  }

  @override
  bool shouldRepaint(_Tag old) => old.fill != fill || old.line != line;
}

/// Empty while outstanding, a green tick when done, an amber dash for a skip.
class JobMark extends StatelessWidget {
  const JobMark(this.entry, {super.key, this.size = 20});
  final Entry? entry;
  final double size;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final colour = e == null
        ? null
        : e.skipped
        ? Herdbook.amber
        : Herdbook.leaf;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colour ?? Colors.white,
        border: Border.all(color: colour ?? Herdbook.doneLine, width: 2),
      ),
      child: e == null
          ? null
          : Icon(
              e.skipped ? Icons.remove : Icons.check,
              size: size * .66,
              color: Colors.white,
            ),
    );
  }
}

/// What a job says beside its mark, in the list and the review.
String jobWords(ActivityJob job, Entry? e) {
  final title = job.definition.title;
  if (e == null) return '$title · Outstanding';
  if (e.skipped) return '$title · ${e.label}';
  return switch (job.definition.kind) {
    InputKind.weight => 'Weighed · ${e.label}',
    InputKind.vaccination => 'Vaccinated · ${job.product} · ${job.batch}',
    InputKind.confirmation => '$title · Done',
    InputKind.choice || InputKind.note => '$title · ${e.label}',
  };
}

/// One line for each job of one animal, in session order.
class JobMarks extends StatelessWidget {
  const JobMarks({super.key, required this.session, required this.animal});
  final FieldSession session;
  final Cattle animal;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final job in session.jobs.values)
        if (session.result(animal.id, job.id) case final entry)
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                JobMark(entry),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    jobWords(job, entry),
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      fontWeight: entry == null
                          ? FontWeight.normal
                          : FontWeight.bold,
                      color: entry == null
                          ? Herdbook.dim
                          : entry.skipped
                          ? Herdbook.amber
                          : Herdbook.deep,
                    ),
                  ),
                ),
              ],
            ),
          ),
    ],
  );
}

/// Done in green, then skipped in amber. The rest is still open.
class ProgressLine extends StatelessWidget {
  const ProgressLine({
    super.key,
    required this.done,
    required this.skipped,
    required this.all,
  });
  final int done, skipped, all;

  @override
  Widget build(BuildContext context) => Container(
    height: 6,
    margin: const EdgeInsets.symmetric(vertical: 10),
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: const Color(0xffe4dbc6),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        for (final (count, colour) in [
          (done, const Color(0xff647d39)),
          (skipped, const Color(0xffb06f1c)),
          (all - done - skipped, Colors.transparent),
        ])
          if (count > 0)
            Expanded(
              flex: count,
              child: ColoredBox(color: colour, child: const SizedBox.expand()),
            ),
      ],
    ),
  );
}

enum NoteKind { info, warning, problem }

/// A tinted line that says what is saved, or what went wrong.
class NoteBox extends StatelessWidget {
  const NoteBox(this.text, {super.key, this.kind = NoteKind.info});
  final String text;
  final NoteKind kind;

  @override
  Widget build(BuildContext context) {
    final (fill, line, ink) = switch (kind) {
      NoteKind.info => (Herdbook.note, Herdbook.note, Herdbook.ink),
      NoteKind.warning => (
        Herdbook.skipped,
        Herdbook.skippedLine,
        Herdbook.amber,
      ),
      NoteKind.problem => (
        Herdbook.problem,
        Herdbook.problemLine,
        const Color(0xff7a1b12),
      ),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: fill,
          border: Border.all(color: line),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(text, style: TextStyle(color: ink, height: 1.4)),
      ),
    );
  }
}

/// A name on the left and its value on the right, with a line above all but
/// the first.
class FactRow extends StatelessWidget {
  const FactRow(this.name, this.value, {super.key, this.first = false});
  final String name, value;
  final bool first;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 11),
    decoration: BoxDecoration(
      border: first
          ? null
          : const Border(top: BorderSide(color: Herdbook.line)),
    ),
    child: Row(
      children: [
        Text(name, style: const TextStyle(fontSize: 15)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    ),
  );
}

/// Buttons that stay in reach below a long page.
class ActionBar extends StatelessWidget {
  const ActionBar({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: children,
      ),
    ),
  );
}
