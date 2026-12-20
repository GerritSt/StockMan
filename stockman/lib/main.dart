import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show appFlavor;
import 'src/demo/demo_app.dart';
import 'package:stockman/src/Pages/main_page.dart';
import 'package:stockman/src/config/app_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:stockman/src/config/supabase_config.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'src/Pages/Login/login_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (appFlavor == 'demo') {
    runApp(const DemoApp());
    return;
  }

  try {
    await dotenv.load(isOptional: true);
  } on EmptyEnvFileError {
    runApp(const DevelopmentSetup());
    return;
  }
  if (!SupabaseConfig.isConfigured) {
    runApp(const DevelopmentSetup());
    return;
  }

  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    anonKey: SupabaseConfig.supabaseAnonKey,
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
    ),
  );

  runApp(const StockMan());
}

class DevelopmentSetup extends StatelessWidget {
  const DevelopmentSetup({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'StockMan Development',
    theme: AppTheme.lightTheme,
    debugShowCheckedModeBanner: false,
    home: Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 460),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.settings_outlined, size: 40, color: darkGreen),
                  SizedBox(height: 20),
                  Text(
                    'Development needs setup',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Sign-in and registration need a Supabase project. No account request was sent.',
                  ),
                  SizedBox(height: 16),
                  Text(
                    'On your computer, set SUPABASE_URL and SUPABASE_ANON_KEY in stockman/.env using the development project URL and its publishable key. Stop and rebuild the Development app.',
                  ),
                  SizedBox(height: 16),
                  Text(
                    'To test without an account, select StockMan - Demo in VS Code.',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class StockMan extends StatelessWidget {
  const StockMan({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StockMan',
      theme: AppTheme.lightTheme,
      home: StreamBuilder<AuthState>(
        stream: Supabase.instance.client.auth.onAuthStateChange,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final session = snapshot.hasData ? snapshot.data!.session : null;

          if (session != null) {
            // Verify the session is still valid by checking if user exists
            return FutureBuilder(
              future: _verifySession(session),
              builder: (context, verifySnapshot) {
                if (verifySnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (verifySnapshot.data == true) {
                  // Valid session - user exists
                  return MainPage(
                    key: ValueKey(session.user.id),
                    farmerUID: session.user.id,
                  );
                } else {
                  // Invalid session - user was deleted or session expired
                  return const LoginPage();
                }
              },
            );
          } else {
            return const LoginPage();
          }
        },
      ),
    );
  }

  // Verify if the session is still valid
  Future<bool> _verifySession(Session session) async {
    try {
      // Try to get the current user - this will fail if user was deleted
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
        await Supabase.instance.client.auth.signOut();
        return false;
      }
      // You could also make an API call here to verify the user exists in your database
      return true;
    } catch (e) {
      // If there's an error, sign out and return false
      await Supabase.instance.client.auth.signOut();
      return false;
    }
  }
}
