/// Who uses this phone. The farm itself never needs it, only the front door does.
abstract interface class Account {
  /// Who is signed in, also without signal. Null when nobody is.
  User? get user;

  /// Gives the user each time someone signs in or out.
  Stream<User?> get changes;

  /// These two need signal. When it doesn't work they give an [AccountProblem].
  Future<void> register({required String name, required String email, required String password});
  Future<void> signIn({required String email, required String password});

  /// Works without signal. The farms of this person stay on the phone.
  Future<void> signOut();
}

/// Someone with an account. On each farm they get a person ID of their own, so the [id] and the [email]
/// of an account never stand in a farm's records.
class User {
  const User({required this.id, required this.name, required this.email});

  final String id, name, email;
}

/// Why registering or signing in did not work. The sentence for the farmer is in `screens/words/`.
enum AccountProblem implements Exception {
  noSignal,
  wrongPassword,
  emailInUse,

  /// The service doesn't accept this address, for example because it does not exist.
  emailRefused,
  tooManyTries,

  /// There is signal, but the service is paused or broken.
  serviceDown,

  /// The app was built without the address of the service, or the service is not set up for this app.
  notReady,
  unknown,
}
