import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/storage/phone_file.dart';

void main() {
  late Directory folder;
  late File file;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('stockman');
    file = File('${folder.path}/farm.jsonl');
  });
  tearDown(() => folder.delete(recursive: true));

  Future<PhoneFile> opened() async {
    final phoneFile = PhoneFile(file);
    await phoneFile.read();
    return phoneFile;
  }

  test('a new file is empty, and a saved line is there after closing the app', () async {
    final phoneFile = PhoneFile(file);
    expect(await phoneFile.read(), isEmpty);
    await phoneFile.add([
      {'tag': '0017', 'grams': 348500},
    ]);
    await phoneFile.add([
      {'tag': '17'},
      {'tag': 'Môrester'},
    ]);
    expect(await PhoneFile(file).read(), [
      {'tag': '0017', 'grams': 348500},
      {'tag': '17'},
      {'tag': 'Môrester'},
    ]);
  });

  test('a half line is dropped wherever the phone stopped, and the lines before it stay', () async {
    final first = utf8.encode('{"tag":"0017"}\n'), second = utf8.encode('{"tag":"Môrester"}\n');
    for (var written = 0; written < second.length; written++) {
      await file.writeAsBytes([...first, ...second.take(written)]);
      final phoneFile = PhoneFile(file);
      expect(await phoneFile.read(), [
        {'tag': '0017'},
      ]);
      await phoneFile.add([
        {'tag': '18'},
      ]);
      expect(await PhoneFile(file).read(), [
        {'tag': '0017'},
        {'tag': '18'},
      ], reason: 'stopped after $written bytes');
    }
  });

  test('a damaged complete line stops the app and the file stays as it is', () async {
    const damaged = '{"tag":"0017"}\n{"tag":\n{"tag":"18"}\n';
    await file.writeAsString(damaged);
    final phoneFile = PhoneFile(file);
    await expectLater(phoneFile.read(), throwsA(isA<DamagedFile>().having((e) => e.line, 'line', 2)));
    await expectLater(
      phoneFile.add([
        {'tag': '19'},
      ]),
      throwsStateError,
    );
    expect(await file.readAsString(), damaged);

    await file.writeAsBytes([0xff, 0xfe, 10]);
    await expectLater(PhoneFile(file).read(), throwsA(isA<DamagedFile>()));
  });

  test('a file that someone else changed is left alone until it is read again', () async {
    final one = await opened(), two = await opened();
    await one.add([
      {'by': 'one'},
    ]);
    await expectLater(
      two.add([
        {'by': 'two'},
      ]),
      throwsStateError,
    );
    await two.read();
    await two.add([
      {'by': 'two'},
    ]);
    expect(await PhoneFile(file).read(), [
      {'by': 'one'},
      {'by': 'two'},
    ]);
  });

  test('two saves at the same moment never mix', () async {
    final phoneFile = await opened();
    final saves = [
      for (var i = 0; i < 2; i++)
        phoneFile
            .add([
              {'save': i},
            ])
            .then((_) => true, onError: (_) => false),
    ];
    expect((await Future.wait(saves)).where((saved) => saved), hasLength(1));
    expect(await PhoneFile(file).read(), hasLength(1));
  });

  test('a save that fails can be tried again', () async {
    final phoneFile = await opened();
    await folder.delete(recursive: true);
    await expectLater(
      phoneFile.add([
        {'tag': '0017'},
      ]),
      throwsA(isA<FileSystemException>()),
    );
    await folder.create();
    await phoneFile.add([
      {'tag': '0017'},
    ]);
    expect(await PhoneFile(file).read(), hasLength(1));
  });
}
