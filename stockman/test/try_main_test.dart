import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/account/account.dart';
import 'package:stockman/try_main.dart';

void main() {
  test('an account on this phone only is remembered, without its password', () async {
    final folder = await Directory.systemTemp.createTemp('try');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/new/accounts.json');
    final first = await PhoneOnlyAccount.open(file);
    expect(first.user, isNull);
    await first.register(name: 'Tester', email: 'a@b.co', password: 'invented-word');
    final id = first.user!.id;
    expect(await file.readAsString(), isNot(contains('invented-word')));

    final again = await PhoneOnlyAccount.open(file);
    expect(again.user!.id, id);
    await again.signOut();
    expect((await PhoneOnlyAccount.open(file)).user, isNull);
    await expectLater(
      again.signIn(email: 'x@b.co', password: 'x'),
      throwsA(AccountProblem.wrongPassword),
    );
    await again.signIn(email: 'A@b.co', password: 'x');
    expect(again.user!.id, id);
  });

  test('there are no farms to look for online', () async {
    expect(await const PhoneOnlyService().myFarms(), isEmpty);
  });
}
