import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/main.dart' as app;
import 'package:stockman/src/config/supabase_config.dart';

void main() {
  test('validates both settings without contacting the server', () {
    bool configured(String url, String key) {
      dotenv.testLoad(fileInput: 'SUPABASE_URL=$url\nSUPABASE_ANON_KEY=$key');
      return SupabaseConfig.isConfigured;
    }

    const origin = 'https://dev.example.test';
    const key = 'sb_publishable_test_only';
    for (final url in [
      '',
      'https://example.invalid',
      'https://EXAMPLE.invalid.',
      'https://your-project.supabase.co',
      'dev.example.test',
      '$origin/auth/v1/signup',
    ]) {
      expect(configured(url, key), isFalse);
    }
    for (final value in [
      '',
      'replace-with-development-anon-key',
      'your-anon-key-here',
      'sb_secret_test_only',
    ]) {
      expect(configured(origin, value), isFalse);
    }
    expect(configured(origin, key), isTrue);
    expect(configured('http://127.0.0.1:54321', key), isTrue);
  });

  for (final (index, input) in <String?>[
    null,
    '',
    'SUPABASE_URL=https://example.invalid\nSUPABASE_ANON_KEY=test-only-value',
  ].indexed) {
    testWidgets('unconfigured startup $index blocks the login form', (
      tester,
    ) async {
      rootBundle.evict('.env');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMessageHandler('flutter/assets', (message) async {
        if (utf8.decode(message!.buffer.asUint8List()) != '.env' ||
            input == null) {
          return null;
        }
        return ByteData.sublistView(Uint8List.fromList(utf8.encode(input)));
      });
      addTearDown(
        () => messenger.setMockMessageHandler('flutter/assets', null),
      );
      await app.main();
      await tester.pumpAndSettle();
      expect(find.text('Development needs setup'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.textContaining('test-only-value'), findsNothing);
      expect(find.textContaining('StockMan - Demo'), findsOneWidget);
    });
  }
}
