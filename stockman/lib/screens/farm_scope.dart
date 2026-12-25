import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../account/account.dart';
import '../farm/farm.dart';
import '../farm/farm_book.dart';
import '../farm/people.dart';
import '../sharing/farm_service.dart';
import '../sharing/farm_sharing.dart';
import '../storage/farm_files.dart';
import '../words/words.dart';

/// What the app needs from the phone and the internet. `main.dart` gives the real ones, a test gives
/// stand-ins.
class Phone {
  const Phone({
    required this.account,
    required this.files,
    required this.service,
    required this.clock,
    required this.newId,
    required this.saveFile,
    required this.pickFile,
    required this.takePhoto,
    required this.sendText,
    required this.sendFile,
  });

  final Account account;
  final FarmFiles files;
  final FarmService service;
  final Clock clock;
  final NewId newId;
  final SaveFile saveFile;
  final PickFile pickFile;
  final TakePhoto takePhoto;
  final SendText sendText;
  final SendFile sendFile;
}

/// Asks the person where to save a file. False when they changed their mind.
typedef SaveFile = Future<bool> Function(String name, Uint8List bytes);

/// Asks the person to choose a file, and reads it. Null when they changed their mind.
typedef PickFile = Future<({String name, Uint8List bytes})?> Function();

/// Lets the person take a photo with the [camera], or choose one. It is made smaller, to [longest] dots on its
/// longest side. Null when they changed their mind.
typedef TakePhoto = Future<Uint8List?> Function({required bool camera, required int longest});

/// Asks the person how to send a text, such as with WhatsApp or email. False when they changed their mind.
typedef SendText = Future<bool> Function(String text);

/// Asks the person how to send a file, such as with WhatsApp or email. False when they changed their mind.
typedef SendFile = Future<bool> Function(String name, Uint8List bytes);

/// Every screen reaches the phone through this, and can open or leave a farm.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.phone,
    required this.openFarm,
    required this.leaveFarm,
    required this.changeLanguage,
    required super.child,
  });

  final Phone phone;
  final Future<void> Function(FarmOnPhone farm) openFarm;
  final VoidCallback leaveFarm;

  /// Draws every page again in this language, and remembers it on the phone.
  final ValueChanged<Language> changeLanguage;

  static AppScope of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!;

  @override
  bool updateShouldNotify(AppScope old) => phone != old.phone;
}

/// The pages of a farm that have a button at the bottom.
enum MainPage { farm, work, herd }

/// Every screen inside a farm reaches it through this, and is drawn again when something changes.
class FarmScope extends InheritedWidget {
  const FarmScope._({
    required this.book,
    required this.sharing,
    required this.page,
    required this.showPage,
    required this.seen,
    required int change,
    required super.child,
  }) : _change = change;

  final FarmBook book;
  final FarmSharing sharing;

  /// The page that is open, also while something lies on top of it.
  final MainPage page;
  final ValueChanged<MainPage> showPage;

  /// The cattle whose card was opened since the farm was opened.
  final ValueNotifier<Set<String>> seen;
  final int _change;

  Farm get farm => book.farm;

  /// The pages at the bottom that this person needs, the first one first.
  List<MainPage> get pages => _pagesOf(book.profile);

  /// Whether to show this person a button for this.
  bool can(Act act) => may(book.profile, act);

  static FarmScope of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<FarmScope>()!;

  @override
  bool updateShouldNotify(FarmScope old) => book != old.book || page != old.page || _change != old._change;
}

List<MainPage> _pagesOf(Profile profile) => switch (profile) {
  Profile.farmer => const [MainPage.farm, MainPage.work, MainPage.herd],
  Profile.foreman => const [MainPage.work, MainPage.herd, MainPage.farm],
  Profile.worker => const [MainPage.work, MainPage.herd],
};

/// Puts an open farm above all its screens.
class OpenFarm extends StatefulWidget {
  const OpenFarm({super.key, required this.book, required this.sharing, required this.child});

  final FarmBook book;
  final FarmSharing sharing;
  final Widget child;

  @override
  State<OpenFarm> createState() => _OpenFarmState();
}

class _OpenFarmState extends State<OpenFarm> {
  late final StreamSubscription<Farm> _listening;

  /// Null until a button at the bottom was tapped.
  MainPage? _tapped;
  final _seen = ValueNotifier(<String>{});
  int _change = 0;

  @override
  void initState() {
    super.initState();
    _listening = widget.book.changes.listen((_) => setState(() => _change++));
  }

  @override
  void dispose() {
    _listening.cancel();
    _seen.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = _pagesOf(widget.book.profile);
    return FarmScope._(
      book: widget.book,
      sharing: widget.sharing,
      // Someone who becomes a worker while the farm is open loses the Farm page.
      page: pages.contains(_tapped) ? _tapped! : pages.first,
      showPage: (page) => setState(() => _tapped = page),
      seen: _seen,
      change: _change,
      child: widget.child,
    );
  }
}
