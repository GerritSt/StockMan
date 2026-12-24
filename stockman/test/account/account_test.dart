import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/account/account.dart';
import 'package:stockman/account/supabase_account.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthFlowType, GoTrueClient;

/// Plays the online service on this computer. Its answers were copied from a real Supabase sign-in service.
class _Service {
  _Service._(this._server) : _port = _server.port {
    _server.listen((request) async {
      final body = await utf8.decoder.bind(request).join();
      asked.add((request.uri.toString(), body.isEmpty ? null : jsonDecode(body)));
      if (silent) return;
      request.response
        ..statusCode = status
        ..headers.contentType = ContentType.json
        ..headers.set('X-Supabase-Api-Version', '2024-01-01')
        ..write(answer);
      await request.response.close();
    });
  }

  static Future<_Service> start() async =>
      _Service._(await HttpServer.bind(InternetAddress.loopbackIPv4, 0)).._welcome();

  final HttpServer _server;
  final int _port;
  final asked = <(String, Object?)>[];
  int status = 200;
  String answer = '';

  /// Takes the question and never answers, as with a very weak signal.
  bool silent = false;

  void say(int status, String answer) {
    this.status = status;
    this.answer = answer;
  }

  void _welcome() => say(200, jsonEncode(_session()));

  Future<void> stop() => _server.close(force: true);

  GoTrueClient get client =>
      GoTrueClient(url: 'http://localhost:$_port', autoRefreshToken: false, flowType: AuthFlowType.implicit);
}

Map<String, Object?> _session({Map<String, Object?> about = const {'name': 'Anna'}}) => {
  // A key that ran out long ago.
  'access_token': 'x.${base64Url.encode(utf8.encode('{"exp":1000000000}'))}.x',
  'token_type': 'bearer',
  'expires_in': 3600,
  'refresh_token': 'sample',
  'user': _person(about),
};

Map<String, Object?> _person(Map<String, Object?> about) => {
  'id': '8b0e958a-7319-487d-ae40-0490b6947df1',
  'aud': 'authenticated',
  'email': 'anna@example.com',
  'app_metadata': <String, Object?>{},
  'user_metadata': about,
  'created_at': '2026-12-24T12:06:15Z',
};

void main() {
  late Directory folder;
  late File file;
  late _Service service;

  setUp(() async {
    folder = Directory.systemTemp.createTempSync('stockman');
    file = File('${folder.path}/stockman/signed-in.json');
    service = await _Service.start();
  });
  tearDown(() async {
    await service.stop();
    folder.deleteSync(recursive: true);
  });

  Future<SupabaseAccount> open({bool online = true, GoTrueClient? client}) => SupabaseAccount.open(
    service: online ? client ?? service.client : null,
    file: file,
    patience: const Duration(milliseconds: 300),
  );

  Future<void> register(Account account) =>
      account.register(name: ' Anna ', email: ' anna@example.com ', password: 'sample-pass');
  Future<void> signIn(Account account) => account.signIn(email: 'anna@example.com ', password: 'sample-pass');

  test('someone who registers is signed in, also after closing the app without signal', () async {
    final account = await open();
    expect(account.user, isNull);
    final changes = account.changes.first;
    await register(account);
    expect((await changes)!.name, 'Anna');

    final (address, sent) = service.asked.single;
    expect(address, startsWith('/signup'));
    expect(sent, containsPair('email', 'anna@example.com'));
    expect(sent, containsPair('data', {'name': 'Anna'}));

    await service.stop();
    for (final online in [true, false]) {
      final user = (await open(online: online)).user!;
      expect(
        (user.id, user.name, user.email),
        ('8b0e958a-7319-487d-ae40-0490b6947df1', 'Anna', 'anna@example.com'),
      );
    }
  });

  test('a sign-in that ran out and is refused does not sign anyone out', () async {
    final client = service.client, account = await open(client: client);
    await signIn(account);
    service.say(400, '{"code":"refresh_token_not_found","message":"Invalid Refresh Token"}');
    await expectLater(client.refreshSession(), throwsA(anything));
    expect(client.currentSession, isNull);

    expect(account.user!.name, 'Anna');
    expect((await open()).user!.name, 'Anna');
  });

  for (final (status, answer, problem) in [
    (400, '{"code":"invalid_credentials","message":"Invalid login"}', AccountProblem.wrongPassword),
    (422, '{"code":"user_already_exists","message":"Registered"}', AccountProblem.emailInUse),
    (400, '{"code":"validation_failed","message":"Invalid format"}', AccountProblem.emailRefused),
    (400, '{"code":"email_address_invalid","message":"Invalid"}', AccountProblem.emailRefused),
    (429, '{"code":"over_request_rate_limit","message":"Rate limit"}', AccountProblem.tooManyTries),
    (401, '{"message":"Invalid API key"}', AccountProblem.notReady),
    (400, '{"code":"email_not_confirmed","message":"Not confirmed"}', AccountProblem.notReady),
    (540, 'Project paused', AccountProblem.serviceDown),
    (503, '', AccountProblem.serviceDown),
    (418, '{"code":"something_new","message":"New"}', AccountProblem.unknown),
    (404, '', AccountProblem.unknown),
  ]) {
    test('$status $answer gives ${problem.name}', () async {
      service.say(status, answer);
      final account = await open();
      await expectLater(signIn(account), throwsA(problem));
      await expectLater(register(account), throwsA(problem));
      expect(account.user, isNull);
      expect(file.existsSync(), isFalse);
    });
  }

  test('without signal, or when no answer comes, it says so', () async {
    service.silent = true;
    await expectLater(signIn(await open()), throwsA(AccountProblem.noSignal));
    await service.stop();
    await expectLater(signIn(await open()), throwsA(AccountProblem.noSignal));
  });

  test('an app without the address of the service says so', () async {
    await expectLater(register(await open(online: false)), throwsA(AccountProblem.notReady));
  });

  test('a service that first wants to see the email is not set up for this app', () async {
    service.say(200, jsonEncode(_person({'name': 'Anna'})));
    final account = await open();
    await expectLater(register(account), throwsA(AccountProblem.notReady));
    expect(account.user, isNull);
  });

  test('an account without a name is called after its email', () async {
    service.say(200, jsonEncode(_session(about: const {})));
    final account = await open();
    await signIn(account);
    expect(account.user!.name, 'anna');
  });

  test('signing out works without signal and lasts', () async {
    final account = await open();
    await signIn(account);
    service.silent = true;
    final changes = account.changes.first;
    await account.signOut().timeout(const Duration(milliseconds: 200));
    expect(await changes, isNull);
    expect(account.user, isNull);
    expect((await open()).user, isNull);
  });

  test('a file that can not be read asks to sign in again', () async {
    await file.create(recursive: true);
    await file.writeAsString('{"id":"8b0');
    final account = await open();
    expect(account.user, isNull);
    await signIn(account);
    expect((await open()).user!.name, 'Anna');
  });
}
