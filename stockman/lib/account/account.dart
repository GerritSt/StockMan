/// Who uses this phone. The farm itself never needs it, only the front door does.
abstract interface class Account {
  /// Who is signed in, also without signal. Null when nobody is.
  User? get user;

  /// Gives the user each time someone signs in or out.
  Stream<User?> get changes;

  Future<void> register({required String name, required String email, required String password});
  Future<void> signIn({required String email, required String password});
  Future<void> signOut();
}

/// Someone with an account. On each farm they get a person ID of their own, so the [id] and the email
/// address of an account never stand in a farm's records.
class User {
  const User({required this.id, required this.name});

  final String id, name;
}

/// Why registering or signing in did not work. The sentence for the farmer is in `screens/words/`.
enum AccountProblem implements Exception { noSignal, wrongPassword, emailInUse, notReady, unknown }

/// Until signing in is built, everyone who opens the app is the same person.
class OnePerson implements Account {
  const OnePerson();

  @override
  User get user => const User(id: '00000000-0000-4000-8000-000000000001', name: 'Sample farmer');

  @override
  Stream<User?> get changes => const Stream.empty();

  @override
  Future<void> register({required String name, required String email, required String password}) async {}

  @override
  Future<void> signIn({required String email, required String password}) async {}

  @override
  Future<void> signOut() async {}
}
