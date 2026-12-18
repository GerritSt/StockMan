import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/src/herd/registration.dart';

void main() {
  test('a child failure preserves the animal ID and tries remaining documents',
      () async {
    final calls = <String>[];
    final result = await registerAnimal(
      create: () async {
        calls.add('create');
        return 'cow1';
      },
      saveWeight: (id) async {
        calls.add('weight-$id');
        throw StateError('lost reply');
      },
      documents: [
        (id) async {
          calls.add('first-$id');
          throw StateError('upload interrupted');
        },
        (id) async {
          calls.add('second-$id');
        },
      ],
    );
    expect(calls, ['create', 'weight-cow1', 'first-cow1', 'second-cow1']);
    expect(result.cattleId, 'cow1');
    expect(result.weightUnconfirmed, isTrue);
    expect(result.documentsUnconfirmed, 1);
  });

  test('an unconfirmed parent never triggers child writes or automatic retry',
      () async {
    var attempts = 0;
    var writes = 0;
    await expectLater(
        registerAnimal(
          create: () async {
            attempts++;
            throw StateError('lost reply');
          },
          saveWeight: (_) async {
            writes++;
          },
          documents: [
            (_) async {
              writes++;
            }
          ],
        ),
        throwsStateError);
    expect(attempts, 1);
    expect(writes, 0);
  });
}
