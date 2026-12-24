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
    required this.sendText,
  });

  final Account account;
  final FarmFiles files;
  final FarmService service;
  final Clock clock;
  final NewId newId;
  final SaveFile saveFile;
  final SendText sendText;
}

/// Asks the person where to save a file. False when they changed their mind.
typedef SaveFile = Future<bool> Function(String name, Uint8List bytes);

/// Asks the person how to send a text, such as with WhatsApp or email. False when they changed their mind.
typedef SendText = Future<bool> Function(String text);

/// Every screen reaches the phone through this, and can open or leave a farm.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.phone,
    required this.openFarm,
    required this.leaveFarm,
    required super.child,
  });

  final Phone phone;
  final Future<void> Function(FarmOnPhone farm) openFarm;
  final VoidCallback leaveFarm;

  static AppScope of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!;

  @override
  bool updateShouldNotify(AppScope old) => phone != old.phone;
}

/// Every screen inside a farm reaches it through this, and is drawn again when something changes.
class FarmScope extends InheritedWidget {
  const FarmScope._({required this.book, required this.sharing, required int change, required super.child})
    : _change = change;

  final FarmBook book;
  final FarmSharing sharing;
  final int _change;

  Farm get farm => book.farm;

  /// Whether to show this person a button for this.
  bool can(Act act) => may(book.profile, act);

  static FarmScope of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<FarmScope>()!;

  @override
  bool updateShouldNotify(FarmScope old) => book != old.book || _change != old._change;
}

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
  int _change = 0;

  @override
  void initState() {
    super.initState();
    _listening = widget.book.changes.listen((_) => setState(() => _change++));
  }

  @override
  void dispose() {
    _listening.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FarmScope._(book: widget.book, sharing: widget.sharing, change: _change, child: widget.child);
}
