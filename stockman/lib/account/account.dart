/// Who uses this phone. The farm itself never needs it, only the front door does.
abstract interface class Account {
  /// Who is signed in, also without signal. Null when nobody is.
  User? get user;

  /// Gives the user each time someone signs in or out.
  Stream<User?> get changes;

  /// Registering and signing in need signal. When it doesn't work they give an [AccountProblem].
  Future<void> register({required String name, required String email, required String password});
  Future<void> signIn({required String email, required String password});

  /// Opens Google's own page to choose an account. The first time this makes a StockMan account.
  Future<void> signInWithGoogle();

  /// Whether to show the button for it. Only no when the service says that Google is not switched on.
  Future<bool> get offersGoogle;

  /// Asks the service whether [old] is right before it saves [fresh], and needs signal for both. The person
  /// stays signed in, whatever happens.
  Future<void> changePassword({required String old, required String fresh});

  /// Works without signal. The farms of this person stay on the phone.
  Future<void> signOut();
}

/// Someone with an account. On each farm they get a person ID of their own, so the [id] and the [email]
/// of an account never stand in a farm's records.
class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    this.signsInWith = const {SignInWay.password},
  });

  final String id, name, email;

  /// One account can have both, when the same email was used.
  final Set<SignInWay> signsInWith;
}

enum SignInWay { password, google }

/// Why registering or signing in did not work. The sentence for the farmer is in `screens/words/`.
enum AccountProblem implements Exception {
  noSignal,
  wrongPassword,

  /// The same, while this person may have made the account with Google. Such an account has no password.
  wrongPasswordOrGoogle,
  emailInUse,

  /// This and the next two are about changing the password.
  wrongOldPassword,

  /// The service wants a longer or less common one, or another than now.
  passwordRefused,

  /// The answer got lost, so the old or the new password may be the right one now.
  passwordNotSure,

  /// The service doesn't accept this address, for example because it does not exist.
  emailRefused,
  tooManyTries,

  /// There is signal, but the service is paused or broken.
  serviceDown,

  /// The app was built without the address of the service, or the service is not set up for this app.
  notReady,

  /// Google is not switched on in the service. Email and password still work.
  googleNotReady,

  /// The person came back from the page of Google without choosing an account.
  nobodyChosen,
  unknown,
}
