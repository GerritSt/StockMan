import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/tester_file.dart';

void main() {
  test('the number of a file grows with time, also into a new year', () {
    final moments = [
      DateTime.utc(2026, 12, 24, 16, 3),
      DateTime.utc(2026, 12, 24, 16, 13),
      DateTime.utc(2026, 12, 24, 17),
      DateTime.utc(2026, 12, 31, 23, 59),
      DateTime.utc(2027, 1, 1),
      DateTime.utc(2027, 10, 1),
    ];
    final numbers = moments.map(fileNumber).toList();
    expect(numbers.first, 261224160);
    expect(numbers.toSet(), hasLength(numbers.length));
    expect(numbers, [...numbers]..sort());
    // The highest number that Google Play takes.
    expect(fileNumber(DateTime.utc(2099, 12, 31, 23, 59)), lessThan(2100000000));
  });

  test('South Africa and GitHub count the same', () {
    final here = DateTime.parse('2026-12-24T18:03:00+02:00');
    expect(fileNumber(here), fileNumber(DateTime.utc(2026, 12, 24, 16, 3)));
  });

  String settings(String address, String key) =>
      '# Settings\nSUPABASE_URL=$address\r\nSUPABASE_ANON_KEY=$key\n';
  String oldKey(String role) =>
      'e30.${base64Url.encode(utf8.encode('{"role":"$role"}')).replaceAll('=', '')}.sign';

  test('settings that work', () {
    expect(settingsProblem(settings('https://stockman.example', 'sb_publishable_made_up')), isNull);
    expect(settingsProblem(settings('https://stockman.example', oldKey('anon'))), isNull);
  });

  test('no file is made when nobody could sign in with it', () {
    expect(settingsProblem(''), contains('needs SUPABASE_URL'));
    expect(settingsProblem(settings('https://stockman.example', '')), contains('needs SUPABASE_URL'));
    expect(settingsProblem(settings('https://example.invalid', 'key')), contains('not the address'));
    expect(settingsProblem(settings('stockman.example', 'key')), contains('not the address'));
  });

  test('the secret key never goes into an app, and is not repeated', () {
    for (final key in ['sb_secret_made_up', oldKey('service_role')]) {
      final problem = settingsProblem(settings('https://stockman.example', key));
      expect(problem, contains('publishable key'));
      expect(problem, isNot(contains(key)));
    }
  });
}
