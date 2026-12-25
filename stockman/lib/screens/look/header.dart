import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../words/words.dart';
import '../together/signal_sign.dart';
import 'look.dart';

/// The simple bar at the top of a page: its name, and at most a few signs to tap.
///
/// The [line] under it is left out when the page starts with something else, such as the photo of the farm.
class FarmHeader extends StatelessWidget implements PreferredSizeWidget {
  const FarmHeader(this.title, {super.key, this.actions = const [], this.line = true});

  final String title;
  final List<Widget> actions;
  final bool line;

  @override
  Size get preferredSize => Size.fromHeight(line ? 63 : 60);

  @override
  Widget build(BuildContext context) => _bar(
    // A long title gets smaller with large letters. It is never cut off.
    title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(title)),
    actions: [const SignalSign(), ...actions, const SizedBox(width: 6)],
    line: line,
  );
}

/// The header while someone looks for a tag. The page shows what is found, and closes the search.
class FindHeader extends StatelessWidget implements PreferredSizeWidget {
  const FindHeader({super.key, required this.typed, required this.onClose});

  final TextEditingController typed;
  final VoidCallback onClose;

  @override
  Size get preferredSize => const Size.fromHeight(63);

  @override
  Widget build(BuildContext context) => _bar(
    title: TextField(
      controller: typed,
      autofocus: true,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: TextInputAction.search,
      style: Look.plain.copyWith(fontSize: 20),
      decoration: InputDecoration(
        hintText: tr('Tag number'),
        filled: false,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(vertical: 10),
        border: UnderlineInputBorder(),
        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Look.main, width: 2)),
        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Look.main, width: 2)),
      ),
    ),
    actions: [
      IconButton(tooltip: tr('Close search'), icon: const Icon(Icons.close), onPressed: onClose),
      const SizedBox(width: 6),
    ],
    back: false,
  );
}

AppBar _bar({required Widget title, required List<Widget> actions, bool line = true, bool back = true}) =>
    AppBar(
      toolbarHeight: 60,
      titleSpacing: 0,
      leadingWidth: 58,
      automaticallyImplyLeading: back,
      backgroundColor: Look.background,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      foregroundColor: Look.main,
      iconTheme: const IconThemeData(color: Look.main, size: 25),
      titleTextStyle: Look.pageTitle,
      // A page with a back arrow has no space of its own before the title.
      title: Builder(
        builder: (context) => Padding(
          // Asks the page itself, because a page that lies on top now says nothing about this one.
          padding: EdgeInsets.only(
            left: back && (ModalRoute.of(context)?.impliesAppBarDismissal ?? false) ? 0 : Look.side,
          ),
          child: title,
        ),
      ),
      actions: actions,
      bottom: line ? const PreferredSize(preferredSize: Size.fromHeight(3), child: DoubleLine()) : null,
    );

/// A person as a circle with the first letter of the name.
class PersonSign extends StatelessWidget {
  const PersonSign(this.name, {super.key, this.photo, this.size = 34, this.colour = Look.main});

  final String name;

  /// Their own photo, which takes the place of the letter.
  final Uint8List? photo;
  final double size;
  final Color colour;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: colour, shape: BoxShape.circle),
    child: switch (photo) {
      final photo? => ClipOval(
        child: Image.memory(
          photo,
          width: size,
          height: size,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => _letter,
        ),
      ),
      null => _letter,
    },
  );

  Widget get _letter => Center(
    child: Text(
      name.trim().isEmpty ? '?' : name.trim().characters.first.toUpperCase(),
      textScaler: TextScaler.noScaling,
      style: TextStyle(fontSize: size * 0.47, height: 1, fontWeight: FontWeight.w700, color: Colors.white),
    ),
  );
}
