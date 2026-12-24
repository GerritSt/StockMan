import 'dart:convert';
import 'dart:io';

/// Makes the app file for testers. Run it in the folder `stockman`:
///
///     dart tool/tester_file.dart
///
/// The laptop and GitHub both use this, so a file from either one updates the other. It needs the settings
/// file `.env` and the signing key. Both guides are in docs/development: phone.md and signing-key.md.
Future<void> main() async {
  final settings = File('.env');
  final problem = settingsProblem(settings.existsSync() ? settings.readAsStringSync() : '');
  if (problem != null) {
    stderr.writeln('No file was made. $problem');
    exitCode = 1;
    return;
  }

  final number = fileNumber(DateTime.now());
  final flutter = await Process.start(
    'flutter',
    [
      ...['build', 'apk', '--release', '--flavor', 'demo', '-t', 'lib/main.dart'],
      '--build-number=$number',
      '--dart-define-from-file=.env',
      // Goes along with feedback, so that Gerrit knows which file the tester has.
      '--dart-define=STOCKMAN_BUILD=$number',
    ],
    mode: ProcessStartMode.inheritStdio,
    // On Windows, flutter is a .bat file.
    runInShell: true,
  );
  exitCode = await flutter.exitCode;
  if (exitCode != 0) return;

  Directory('build/testers').createSync(recursive: true);
  final made = File(
    'build/app/outputs/flutter-apk/app-demo-release.apk',
  ).copySync('build/testers/StockMan-Demo-$number.apk');
  stdout.writeln('\nThe file for testers: stockman/${made.path}');
}

/// The number of a file, which must grow, because a phone refuses a lower one. It is the moment the file was
/// made: 261224160 is 24 December 2026 at 16:0x. So nobody has to count, on the laptop or on GitHub.
///
/// It goes by the time in London, which is the same on every computer. Two files from the same ten minutes
/// share a number, and a phone takes both.
int fileNumber(DateTime moment) {
  final m = moment.toUtc();
  final parts = [m.year % 100, m.month, m.day, m.hour, m.minute];
  return int.parse([for (final part in parts) '$part'.padLeft(2, '0')].join().substring(0, 9));
}

/// Why nobody could sign in with these settings, or null.
String? settingsProblem(String settings) {
  final values = {
    for (final line in const LineSplitter().convert(settings))
      if (line.contains('=') && !line.trimLeft().startsWith('#'))
        line.substring(0, line.indexOf('=')).trim(): line.substring(line.indexOf('=') + 1).trim(),
  };
  final address = values['SUPABASE_URL'] ?? '', key = values['SUPABASE_ANON_KEY'] ?? '';
  if (address.isEmpty || key.isEmpty) {
    return 'The settings file stockman/.env needs SUPABASE_URL and SUPABASE_ANON_KEY.';
  }
  final host = Uri.tryParse(address);
  if (host == null || host.scheme != 'https' || host.host.isEmpty || host.host.endsWith('.invalid')) {
    return 'SUPABASE_URL is not the address of your Supabase project. It starts with https://';
  }
  if (_opensEverything(key)) {
    return 'SUPABASE_ANON_KEY holds the secret key. Anyone could take it out of the app. Use the publishable key.';
  }
  return null;
}

/// Supabase has two kinds of keys, in an older and a newer form. Only the publishable one may be in an app.
bool _opensEverything(String key) {
  if (key.startsWith('sb_secret_')) return true;
  final parts = key.split('.');
  if (parts.length != 3) return false;
  try {
    final says = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
    return says is Map && says['role'] != 'anon';
  } on FormatException {
    return false;
  }
}
