import 'package:flutter/material.dart';

import '../../words/words.dart';
import 'ear_tag.dart';
import 'look.dart';

/// Shows something over the page, in a box that leaves the page visible behind it.
Future<T?> showPopup<T>(BuildContext context, {required WidgetBuilder builder}) => showPopupWithPad(
  context,
  builder: (_) => Popup(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Builder(builder: builder),
    ),
  ),
);

/// The same, but here [builder] gives the whole [Popup]. Use it when what is typed on the number pad
/// also changes the box, so that one widget can hold both.
Future<T?> showPopupWithPad<T>(BuildContext context, {required WidgetBuilder builder}) =>
    showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: tr('Close'),
      barrierColor: Look.veil,
      transitionDuration: const Duration(milliseconds: 150),
      pageBuilder: (context, _, _) => builder(context),
      transitionBuilder: (_, shown, _, popup) => FadeTransition(opacity: shown, child: popup),
    );

/// The box itself. The [top] and [bottom] stay in view while the middle scrolls. A [pad] stands at the
/// bottom of the screen, and the box never goes behind it or behind the phone's own keyboard.
///
/// The top of the box stays in one place when the keyboard comes up. If it moved, a second tap on a field
/// would land on what is now below that finger, such as another animal.
class Popup extends StatelessWidget {
  const Popup({super.key, this.top, required this.child, this.bottom, this.pad});

  final Widget? top, bottom, pad;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The keyboard does not count here. Else the box would move when it comes up.
    final phone = MediaQuery.of(context), room = phone.size.height - phone.viewPadding.vertical;
    return Padding(
      padding: EdgeInsets.only(bottom: phone.viewInsets.bottom),
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  // Below the header when there is room, else at the very top.
                  padding: EdgeInsets.fromLTRB(10, room > 640 ? 76 : 6, 10, 10),
                  child: _box(),
                ),
              ),
            ),
            if (pad != null) Material(elevation: 8, color: Look.background, child: pad),
          ],
        ),
      ),
    );
  }

  Widget _box() => Material(
    color: Look.background,
    elevation: 8,
    shadowColor: Look.veil,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Look.main, width: 2),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?top,
        Flexible(child: _Scrolls(child: child)),
        ?bottom,
      ],
    ),
  );
}

/// What does not fit on the phone scrolls. A bar at the side says that there is more, because a sheet can
/// end just above its button. Scrolling puts the keyboard away.
class _Scrolls extends StatefulWidget {
  const _Scrolls({this.padding, required this.child});

  final EdgeInsets? padding;
  final Widget child;

  @override
  State<_Scrolls> createState() => _ScrollsState();
}

class _ScrollsState extends State<_Scrolls> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scrollbar(
    controller: _scroll,
    thumbVisibility: true,
    child: SingleChildScrollView(
      controller: _scroll,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: widget.padding,
      child: widget.child,
    ),
  );
}

/// For a field with a button right below it. The keyboard then leaves room for both.
const roomForButton = EdgeInsets.fromLTRB(20, 4, 20, 85);

/// The top of a popup about one animal: its tag, what it is, and a cross to close.
class AnimalTop extends StatelessWidget {
  const AnimalTop({
    super.key,
    required this.tag,
    required this.colour,
    required this.title,
    this.lines = const [],
  });

  final String tag, colour, title;

  /// Small lines below the title, such as a camp or a warning.
  final List<Widget> lines;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
    child: Row(
      children: [
        EarTag(tag: tag, colour: colour, width: 62),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Look.heading.copyWith(fontSize: 18)),
              ...lines,
            ],
          ),
        ),
        IconButton(
          tooltip: tr('Close'),
          color: Look.main,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ],
    ),
  );
}

/// Closes this sheet and goes on with [next]. A second quick tap does nothing, so it never closes the page too.
void closeThen(BuildContext sheet, VoidCallback next) {
  if (!(ModalRoute.of(sheet)?.isCurrent ?? false)) return;
  Navigator.of(sheet).pop();
  next();
}

/// Shows a sheet from below, for a choice or a last look. It moves up with the keyboard, so no button is
/// covered. A [corner] is something small beside the title, such as Clear.
Future<T?> showSheet<T>(
  BuildContext context, {
  required String title,
  Widget? corner,
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Look.background,
  barrierColor: Look.veil,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
  clipBehavior: Clip.antiAlias,
  builder: (context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      child: _Scrolls(
        padding: const EdgeInsets.fromLTRB(Look.side, 20, Look.side, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: Look.sheetTitle)),
                ?corner,
              ],
            ),
            const SizedBox(height: 10),
            Builder(builder: builder),
          ],
        ),
      ),
    ),
  ),
);
