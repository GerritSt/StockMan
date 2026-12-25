import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/account/account.dart';
import 'package:stockman/account/google_sign_in.dart';
import 'package:stockman/account/supabase_account.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show GotrueAsyncStorage;

import 'sign_in_service.dart';

/// Plays the browser. The test says what comes back.
class _Browser implements Browser {
  final opened = <Uri>[];
  final back = StreamController<Uri?>();
  bool works = true;

  @override
  Uri get wayBack => Uri.parse('com.svd.stockman.demo://signed-in');

  @override
  Stream<Uri?> get comingBack => back.stream;

  @override
  Future<bool> open(Uri page) async {
    if (works) opened.add(page);
    return works;
  }

  /// Waits until the app opened the page, and comes back with this answer.
  Future<void> comeBack(String? answer) async {
    while (opened.isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    back.add(answer == null ? null : Uri.parse('$wayBack$answer'));
  }
}

/// What the phone keeps, also when it closes the app.
class _Kept extends GotrueAsyncStorage {
  final _all = <String, String>{};

  @override
  Future<String?> getItem({required String key}) async => _all[key];

  @override
  Future<void> setItem({required String key, required String value}) async => _all[key] = value;

  @override
  Future<void> removeItem({required String key}) async => _all.remove(key);
}

void main() {
  late Directory folder;
  late File file;
  late SignInService service;
  late _Kept kept;

  const google = 'https://accounts.google.example/choose', page = '/auth/v1/authorize';

  setUp(() async {
    folder = Directory.systemTemp.createTempSync('stockman');
    file = File('${folder.path}/signed-in.json');
    kept = _Kept();
    service = await SignInService.start();
    service.answers[page] = (302, google);
  });
  tearDown(() async {
    await service.stop();
    folder.deleteSync(recursive: true);
  });

  /// Opens the app, also again on the same phone.
  Future<SupabaseAccount> open(_Browser browser) {
    final client = service.clientOfPhone(kept);
    const patience = Duration(milliseconds: 300);
    return SupabaseAccount.open(
      service: client,
      google: GoogleSignIn(service: client, address: service.address, browser: browser, patience: patience),
      file: file,
      patience: patience,
    );
  }

  test('who chooses an account is signed in, also after closing the app without signal', () async {
    final browser = _Browser(), account = await open(browser);
    unawaited(browser.comeBack('?code=sample-code'));
    await account.signInWithGoogle();

    expect(browser.opened.single, Uri.parse(google));
    final asked = Uri.parse(service.asked.first.$1).queryParameters;
    expect(asked, containsPair('provider', 'google'));
    expect(asked, containsPair('redirect_to', 'com.svd.stockman.demo://signed-in'));
    expect(asked, containsPair('prompt', 'select_account'));
    // Without this someone else who sees the answer could use it.
    expect(asked['code_challenge'], isNotEmpty);
    final (address, sent) = service.asked.last;
    expect(address, '/auth/v1/token?grant_type=pkce');
    expect(sent, containsPair('auth_code', 'sample-code'));

    expect(account.user!.name, 'Anna');
    await service.stop();
    expect((await open(_Browser())).user!.id, account.user!.id);
  });

  test('coming back without choosing signs nobody in, and can be tried again', () async {
    final browser = _Browser(), account = await open(browser);
    for (final answer in [null, '?error=access_denied&error_description=Cancelled#error=access_denied']) {
      browser.opened.clear();
      unawaited(browser.comeBack(answer));
      await expectLater(account.signInWithGoogle(), throwsA(AccountProblem.nobodyChosen));
      expect(account.user, isNull);
    }
    browser.opened.clear();
    unawaited(browser.comeBack('?code=sample-code'));
    await account.signInWithGoogle();
    expect(account.user!.name, 'Anna');
  });

  test('when the phone closed the app meanwhile, it still signs in', () async {
    final before = _Browser(), first = await open(before);
    unawaited(first.signInWithGoogle().then((_) {}, onError: (_) {}));
    while (before.opened.isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }

    // The browser opens the app again with the answer.
    final browser = _Browser()..back.add(Uri.parse('com.svd.stockman.demo://signed-in?code=sample-code'));
    final account = await open(browser);
    expect((await account.changes.first)!.name, 'Anna');
  });

  test('an old or made-up answer changes nothing', () async {
    service.answers['/auth/v1/token'] = (400, '{"code":"flow_state_not_found","message":"Not found"}');
    final account = await open(
      _Browser()..back.add(Uri.parse('com.svd.stockman.demo://signed-in?code=made-up')),
    );
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(account.user, isNull);
    expect(file.existsSync(), isFalse);
  });

  for (final (status, problem) in [
    (400, AccountProblem.googleNotReady),
    (429, AccountProblem.tooManyTries),
    (540, AccountProblem.serviceDown),
  ]) {
    test('$status gives ${problem.name}, before the browser opens', () async {
      service.answers[page] = (status, 'No');
      final browser = _Browser();
      await expectLater((await open(browser)).signInWithGoogle(), throwsA(problem));
      expect(browser.opened, isEmpty);
    });
  }

  test('without signal it says so, before the browser opens and after', () async {
    final browser = _Browser(), account = await open(browser);
    service.answers['/auth/v1/token'] = null;
    unawaited(browser.comeBack('?code=sample-code'));
    await expectLater(account.signInWithGoogle(), throwsA(AccountProblem.noSignal));

    browser.opened.clear();
    service.silent = true;
    await expectLater(account.signInWithGoogle(), throwsA(AccountProblem.noSignal));
    await service.stop();
    await expectLater(account.signInWithGoogle(), throwsA(AccountProblem.noSignal));
    expect(browser.opened, isEmpty);
    expect(account.user, isNull);
  });

  test('a phone without a browser says that it did not work', () async {
    final account = await open(_Browser()..works = false);
    await expectLater(account.signInWithGoogle(), throwsA(AccountProblem.unknown));
  });

  test('the button only shows when Google is switched on, and in doubt', () async {
    final account = await open(_Browser());
    for (final on in [true, false]) {
      service.answers['/auth/v1/settings'] = (200, '{"external":{"email":true,"google":$on}}');
      expect(await account.offersGoogle, on);
    }
    await service.stop();
    expect(await account.offersGoogle, isTrue);

    final without = await SupabaseAccount.open(service: null, file: file);
    expect(await without.offersGoogle, isFalse);
    await expectLater(without.signInWithGoogle(), throwsA(AccountProblem.googleNotReady));
  });
}
