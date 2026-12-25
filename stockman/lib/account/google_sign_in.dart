import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart' show GoTrueClient, OAuthProvider;

import 'account.dart';

/// Lets someone choose their Google account.
///
/// Google only allows that in the browser of the phone, never inside an app. So the person leaves StockMan,
/// chooses, and the browser brings them back with an answer. Supabase then changes it for a sign-in.
class GoogleSignIn {
  GoogleSignIn({
    required this.service,
    required this.address,
    required this.browser,
    this.patience = const Duration(seconds: 20),
  }) {
    browser.comingBack.listen(_cameBack);
  }

  final GoTrueClient service;

  /// Where the online service is.
  final String address;
  final Browser browser;

  /// How long to wait for an answer of the service.
  final Duration patience;

  /// Waits for the person who is on the page of Google now.
  Completer<Uri?>? _choosing;

  /// Answers that nobody waits for, because the phone closed the app while its browser was open.
  Stream<Uri> get lateAnswers => _late.stream;
  final _late = StreamController<Uri>();

  /// Whether Google is switched on in the service. Without signal nobody knows, and then it says yes.
  Future<bool> get isOn async {
    try {
      return await _ask(Uri.parse('$address/auth/v1/settings'), (reply) async {
        final settings = jsonDecode(await utf8.decodeStream(reply)) as Map;
        return (settings['external'] as Map)['google'] == true;
      }).timeout(const Duration(seconds: 4));
    } catch (_) {
      return true;
    }
  }

  /// Gives the answer of Google's page.
  Future<Uri> choose() async {
    final page = await _page();
    final choosing = _choosing = Completer<Uri?>();
    if (!await browser.open(page)) {
      _choosing = null;
      throw AccountProblem.unknown;
    }
    return await choosing.future ?? (throw AccountProblem.nobodyChosen);
  }

  void _cameBack(Uri? answer) {
    final choosing = _choosing;
    _choosing = null;
    if (choosing != null) {
      choosing.complete(answer);
    } else if (answer != null) {
      _late.add(answer);
    }
  }

  /// Asks the service for the address of Google's page. The browser could do that too, but then the person
  /// would read there that there is no signal, or that Google is not switched on.
  Future<Uri> _page() async {
    final question = await service.getOAuthSignInUrl(
      provider: OAuthProvider.google,
      redirectTo: '${browser.wayBack}',
      // Google asks which account each time, because a phone can have more than one.
      queryParams: {'prompt': 'select_account'},
    );
    try {
      return await _ask(Uri.parse(question.url), (reply) async {
        final page = reply.headers.value(HttpHeaders.locationHeader);
        if (reply.isRedirect && page != null) return Uri.parse(page);
        throw _problemOf(reply.statusCode);
      }).timeout(patience);
    } on TimeoutException {
      throw AccountProblem.noSignal;
    } on IOException {
      throw AccountProblem.noSignal;
    }
  }

  static AccountProblem _problemOf(int status) => switch (status) {
    429 => AccountProblem.tooManyTries,
    >= 500 => AccountProblem.serviceDown,
    _ => AccountProblem.googleNotReady,
  };

  /// Asks the service itself, and does not go on to another page by itself.
  Future<T> _ask<T>(Uri page, Future<T> Function(HttpClientResponse reply) read) async {
    final client = HttpClient()..connectionTimeout = patience;
    try {
      final question = await client.getUrl(page)
        ..followRedirects = false;
      service.headers.forEach(question.headers.set);
      return await read(await question.close());
    } finally {
      client.close(force: true);
    }
  }
}

/// The browser of the phone. The real one is in `phone_browser.dart`.
abstract interface class Browser {
  /// The address that brings someone back to this app. The service must know it, see `supabase/README.md`.
  Uri get wayBack;

  /// Leaves the app and shows this page. False when the phone can't.
  Future<bool> open(Uri page);

  /// Each time the person comes back to the app: the [wayBack] with the answer behind it, or null when they
  /// came back by themselves.
  Stream<Uri?> get comingBack;
}
