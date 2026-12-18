// Synthetic data only. One test identity per installation.
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'lab.dart';
import 'scale.dart' show ScalePage, Weighing;

const labOrigin = String.fromEnvironment('LAB_SUPABASE');
const publishable = String.fromEnvironment('LAB_PUBLISHABLE');
const sync = String.fromEnvironment('LAB_POWERSYNC');

bool validOrigin(String value, List<String> suffixes) {
  final uri = Uri.tryParse(value);
  return uri != null && uri.scheme == 'https' && uri.userInfo.isEmpty &&
      !uri.hasPort && !uri.hasQuery && !uri.hasFragment && uri.path.isEmpty &&
      suffixes.any((suffix) => uri.host.endsWith(suffix));
}

class SessionStore extends sb.LocalStorage {
  final storage = const FlutterSecureStorage();
  String get name => 'weighlab-${Uri.parse(labOrigin).host}';
  @override
  Future<void> initialize() async {}
  @override
  Future<String?> accessToken() => storage.read(key: name);
  @override
  Future<bool> hasAccessToken() => storage.containsKey(key: name);
  @override
  Future<void> persistSession(String value) => storage.write(key: name, value: value);
  @override
  Future<void> removePersistedSession() => storage.delete(key: name);
}

final auth = sb.Supabase.instance.client.auth;

class FieldClient extends Client {
  FieldClient(String id) : super(id, '', publishable, labOrigin, sync);
  @override
  String get token {
    final session = auth.currentSession;
    if (session == null || session.user.id != userId || session.isExpired) {
      throw StateError('Sign in again with the original test identity');
    }
    return session.accessToken;
  }

  Future<void> verify() async {
    final session = auth.currentSession;
    if (session == null || session.user.id != userId) {
      throw StateError('Original identity required');
    }
    if (session.isExpired) await auth.refreshSession();
  }

  @override
  Future<PowerSyncCredentials> fetchCredentials() async {
    await verify();
    return super.fetchCredentials();
  }

  @override
  Future<void> uploadData(PowerSyncDatabase database) async {
    await verify();
    await super.uploadData(database);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!validOrigin(labOrigin, ['.supabase.co']) ||
      !validOrigin(sync, ['.journeyapps.com', '.powersync.com']) ||
      !publishable.startsWith('sb_publishable_')) {
    runApp(const MaterialApp(home: Scaffold(body: Center(
        child: Text('Missing or invalid test project settings.')))));
    return;
  }
  await sb.Supabase.initialize(url: labOrigin, publishableKey: publishable,
      authOptions: sb.FlutterAuthClientOptions(
          detectSessionInUri: false, localStorage: SessionStore()));
  runApp(MaterialApp(debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xff21594b)),
      home: const SignIn()));
}

class SignIn extends StatefulWidget {
  const SignIn({super.key});
  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final email = TextEditingController(), password = TextEditingController();
  bool busy = false;
  String error = '';
  Weighing? weighing;

  @override
  void initState() {
    super.initState();
    if (auth.currentSession != null) open(resume: true);
  }

  Future<void> open({bool resume = false}) async {
    if (busy) return;
    setState(() { busy = true; error = ''; });
    try {
      if (!resume) {
        await auth.signInWithPassword(email: email.text.trim(), password: password.text);
      }
      final id = auth.currentSession!.user.id;
      final dir = await getApplicationSupportDirectory();
      final path = '${dir.path}/${Uri.parse(labOrigin).host}-$id.sqlite';
      final db = PowerSyncDatabase(schema: schema, path: path);
      await prepare(db);
      weighing = Weighing(db, FieldClient(id));
    } catch (_) {
      error = 'Could not open the lab. Check the connection and test login.';
    } finally {
      if (mounted) {
        password.clear();
        setState(() => busy = false);
      }
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (weighing != null) return ScalePage(weighing!);
    return Scaffold(appBar: AppBar(title: const Text('StockMan  /  Field test')),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        const Text('One test user per device. Use synthetic records only.'),
        Text(Uri.parse(labOrigin).host),
        TextField(controller: email, keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Test account')),
        TextField(controller: password, obscureText: true, autocorrect: false,
            enableSuggestions: false, decoration: const InputDecoration(labelText: 'Password')),
        FilledButton(onPressed: busy ? null : () => open(), child: const Text('Sign in')),
        Text(error),
      ]));
  }
}
