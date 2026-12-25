import 'dart:convert';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart' show AuthFlowType, GoTrueClient, GotrueAsyncStorage;

/// Plays the online service on this computer. Its answers were copied from a real Supabase sign-in service.
class SignInService {
  SignInService._(this._server) : _port = _server.port {
    _server.listen((request) async {
      final body = await utf8.decoder.bind(request).join();
      asked.add((request.uri.toString(), body.isEmpty ? null : jsonDecode(body)));
      final page = request.uri.path;
      final reply = next.isNotEmpty
          ? next.removeAt(0)
          : answers.containsKey(page)
          ? answers[page]
          : (status, answer);
      if (silent || reply == null) return;
      request.response
        ..statusCode = reply.$1
        ..headers.set('Location', reply.$1 == 302 ? reply.$2 : '')
        ..headers.contentType = ContentType.json
        ..headers.set('X-Supabase-Api-Version', '2024-01-01')
        ..write(reply.$2);
      await request.response.close();
    });
  }

  static Future<SignInService> start() async =>
      SignInService._(await HttpServer.bind(InternetAddress.loopbackIPv4, 0)).._welcome();

  final HttpServer _server;
  final int _port;
  final asked = <(String, Object?)>[];
  int status = 200;
  String answer = '';

  /// What one page answers instead, by its path. Null when it never answers. With 302 it is the address of
  /// another page.
  final answers = <String, (int, String)?>{};

  /// What it answers first, one after another. Null for an answer that never comes.
  final next = <(int, String)?>[];

  /// Takes the question and never answers, as with a very weak signal.
  bool silent = false;

  void say(int status, String answer) {
    this.status = status;
    this.answer = answer;
  }

  void _welcome() => say(200, jsonEncode(session()));

  Future<void> stop() => _server.close(force: true);

  String get address => 'http://localhost:$_port';

  GoTrueClient get client =>
      GoTrueClient(url: address, autoRefreshToken: false, flowType: AuthFlowType.implicit);

  /// As in the real app: what comes back from the browser only works together with what this phone [kept].
  GoTrueClient clientOfPhone(GotrueAsyncStorage kept) => GoTrueClient(
    url: '$address/auth/v1',
    headers: {'apikey': 'made-up'},
    autoRefreshToken: false,
    asyncStorage: kept,
  );
}

Map<String, Object?> session({
  Map<String, Object?> about = const {'name': 'Anna'},
  List<String> ways = const ['email'],
}) => {
  // A key that ran out long ago.
  'access_token': 'x.${base64Url.encode(utf8.encode('{"exp":1000000000}'))}.x',
  'token_type': 'bearer',
  'expires_in': 3600,
  'refresh_token': 'sample',
  'user': person(about, ways: ways),
};

Map<String, Object?> person(Map<String, Object?> about, {List<String> ways = const ['email']}) => {
  'id': '8b0e958a-7319-487d-ae40-0490b6947df1',
  'aud': 'authenticated',
  'email': 'anna@example.com',
  'app_metadata': {'provider': ways.first, 'providers': ways},
  'user_metadata': about,
  'created_at': '2026-12-24T12:06:15Z',
};
