import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// A sign-up can return a user without a session. Only a signed-in user
/// reaches this gate, whether immediately or after email confirmation.
class ProfileGate extends StatefulWidget {
  const ProfileGate({
    super.key,
    required this.user,
    required this.client,
    required this.child,
  });

  final User user;
  final SupabaseClient client;
  final Widget child;

  @override
  State<ProfileGate> createState() => _ProfileGateState();
}

class _ProfileGateState extends State<ProfileGate> {
  late Future<void> _ready = _prepare();

  Future<void> _prepare() async {
    final user = widget.user;
    final farmers = widget.client.from('farmers');
    final existing = await farmers.select('id').eq('id', user.id).maybeSingle();
    if (!mounted) return;
    if (existing == null) {
      final metadata = user.userMetadata;
      final name = (metadata?['name'] ?? metadata?['full_name'] ?? '')
          .toString()
          .trim();
      // A second phone may have created the row since our read.
      await farmers.upsert(
        {
          'id': user.id,
          'name': name.isEmpty ? 'New User' : name,
          'surname': '',
          'email': user.email!,
          'phone': '',
          'last_signin': DateTime.now().toUtc().toIso8601String(),
        },
        onConflict: 'id',
        ignoreDuplicates: true,
      );
    } else {
      try {
        await farmers
            .update({'last_signin': DateTime.now().toUtc().toIso8601String()})
            .eq('id', user.id);
      } on Exception {
        // Last sign-in is optional and should never block an existing user.
      }
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _ready,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'You are signed in, but StockMan could not load your profile. Check your connection and try again.',
                  ),
                  FilledButton(
                    onPressed: () => setState(() => _ready = _prepare()),
                    child: const Text('Retry'),
                  ),
                  TextButton(
                    onPressed: () =>
                        widget.client.auth.signOut(scope: SignOutScope.local),
                    child: const Text('Sign out'),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return widget.child;
    },
  );
}
