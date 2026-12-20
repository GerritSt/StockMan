import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Supabase configuration
/// Bundled client settings are readable by anyone with the app.
/// Never commit API keys to version control!
class SupabaseConfig {
  static String get supabaseUrl =>
      dotenv.get('SUPABASE_URL', fallback: '').trim();
  static String get supabaseAnonKey =>
      dotenv.get('SUPABASE_ANON_KEY', fallback: '').trim();

  /// Catch setup mistakes before the user enters a password. This does not
  /// establish reachability, credentials or permissions on the server.
  static bool get isConfigured {
    final uri = Uri.tryParse(supabaseUrl);
    if (uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.path != '' && uri.path != '/')) {
      return false;
    }
    final host = uri.host.toLowerCase().replaceFirst(RegExp(r'\.$'), '');
    if (host == 'invalid' ||
        host.endsWith('.invalid') ||
        host == 'your-project.supabase.co') {
      return false;
    }
    final key = supabaseAnonKey;
    return key.isNotEmpty &&
        key != 'replace-with-development-anon-key' &&
        key != 'your-anon-key-here' &&
        !key.startsWith('sb_secret_');
  }

  static String get googleWebClientId =>
      dotenv.get('GOOGLE_WEB_CLIENT_ID', fallback: '');

  static String get googleAndroidClientId =>
      dotenv.get('GOOGLE_ANDROID_CLIENT_ID', fallback: '');
}
