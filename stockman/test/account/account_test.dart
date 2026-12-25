import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/account/account.dart';
import 'package:stockman/account/supabase_account.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show GoTrueClient;

import 'sign_in_service.dart';

void main() {
  late Directory folder;
  late File file;
  late SignInService service;

  setUp(() async {
    folder = Directory.systemTemp.createTempSync('stockman');
    file = File('${folder.path}/stockman/signed-in.json');
    service = await SignInService.start();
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
    service.say(200, jsonEncode(person({'name': 'Anna'})));
    final account = await open();
    await expectLater(register(account), throwsA(AccountProblem.notReady));
    expect(account.user, isNull);
  });

  test('an account without a name is called after its email', () async {
    service.say(200, jsonEncode(session(about: const {})));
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
