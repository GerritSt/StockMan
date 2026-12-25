import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import 'google_sign_in.dart';

/// The real browser of the phone.
class PhoneBrowser implements Browser {
  PhoneBrowser() {
    AppLinks().uriLinkStream.listen(_answered, onError: (_) {});
    AppLifecycleListener(
      onResume: () {
        _byThemselves?.cancel();
        _byThemselves = Timer(_aMoment, () => _back.add(null));
      },
    );
  }

  /// The answer can reach the app a little later than the person.
  static const _aMoment = Duration(seconds: 1);

  Timer? _byThemselves;

  @override
  Stream<Uri?> get comingBack => _back.stream;
  final _back = StreamController<Uri?>();

  /// Starts with the ID of the app, as in AndroidManifest.xml. So two StockMan apps can stand on one phone.
  @override
  final wayBack = Uri.parse(
    '${appFlavor == 'demo' ? 'com.svd.stockman.demo' : 'com.svd.stockman'}://signed-in',
  );

  @override
  Future<bool> open(Uri page) async {
    try {
      return await launchUrl(page, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false;
    }
  }

  void _answered(Uri answer) {
    if (answer.scheme != wayBack.scheme) return;
    _byThemselves?.cancel();
    _back.add(answer);
  }
}
