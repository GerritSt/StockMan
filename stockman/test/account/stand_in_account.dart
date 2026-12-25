import 'dart:async';

import 'package:stockman/account/account.dart';

/// Signing in without the internet. It knows who registered, and can be told what goes wrong.
class StandInAccount implements Account {
  StandInAccount();

  /// Someone who signed in earlier, as most tests of pages need.
  StandInAccount.signedIn() {
    _user = const User(
      id: '00000000-0000-4000-8000-000000000001',
      name: 'Sample farmer',
      email: 'farmer@example.com',
    );
  }

  /// What the next registering or signing in gives instead of working.
  AccountProblem? problem;

  /// Makes registering and signing in wait, as with a weak signal.
  Completer<void>? answer;

  final _known = <String, (String password, User user)>{};

  @override
  User? get user => _user;
  User? _user;

  @override
  Stream<User?> get changes => _changes.stream;
  final _changes = StreamController<User?>.broadcast();

  @override
  Future<void> register({required String name, required String email, required String password}) async {
    await _reach();
    if (_known.containsKey(email)) throw AccountProblem.emailInUse;
    final user = User(id: 'account-${_known.length + 1}', name: name, email: email);
    _known[email] = (password, user);
    _tell(user);
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    await _reach();
    final known = _known[email];
    if (known == null || known.$1 != password) throw AccountProblem.wrongPassword;
    _tell(known.$2);
  }

  /// Whether the service has Google switched on.
  bool google = false;

  /// Who chooses an account on the page of Google. Null when they come back without choosing.
  User? chosen = const User(
    id: 'google-1',
    name: 'Dora',
    email: 'dora@example.com',
    signsInWith: {SignInWay.google},
  );

  @override
  Future<bool> get offersGoogle async => google;

  @override
  Future<void> signInWithGoogle() async {
    await _reach();
    _tell(chosen ?? (throw AccountProblem.nobodyChosen));
  }

  /// Saves the next new password, and then loses the answer.
  bool losesAnswer = false;

  @override
  Future<void> changePassword({required String old, required String fresh}) async {
    await _reach();
    final email = _user!.email;
    final (password, user) = _known[email]!;
    if (password == fresh) return;
    if (password != old) throw AccountProblem.wrongOldPassword;
    _known[email] = (fresh, user);
    if (losesAnswer) throw AccountProblem.passwordNotSure;
  }

  @override
  Future<void> signOut() async => _tell(null);

  Future<void> _reach() async {
    await answer?.future;
    if (problem case final problem?) throw problem;
  }

  void _tell(User? user) {
    _user = user;
    _changes.add(user);
  }
}
