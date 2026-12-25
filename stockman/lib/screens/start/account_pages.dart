import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../account/account.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/word_button.dart';
import 'form_page.dart';
import 'google_button.dart';
import 'pick_language.dart';

/// Creating an account and signing in. The start page shows it when nobody is signed in.
class AccountPages extends StatelessWidget {
  const AccountPages({super.key});

  void _open(BuildContext context, {required bool isNew}) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => _AccountForm(isNew: isNew)));

  @override
  Widget build(BuildContext context) => WelcomePhoto(
    children: [
      const PickLanguage(),
      const SizedBox(height: 12),
      const GoogleButton(),
      OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          foregroundColor: Colors.white,
          side: const BorderSide(color: Colors.white),
          textStyle: Look.button,
        ),
        onPressed: () => _open(context, isNew: true),
        child: Text(tr('Create an account')),
      ),
      const SizedBox(height: 8),
      TextButton(
        style: TextButton.styleFrom(foregroundColor: Colors.white),
        onPressed: () => _open(context, isNew: false),
        child: Text(tr('Sign in')),
      ),
    ],
  );
}

/// The photo with the name of the app, and [children] below it. It fills the screen.
class WelcomePhoto extends StatelessWidget {
  const WelcomePhoto({super.key, this.children = const []});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    const white = TextStyle(color: Colors.white);
    return Scaffold(
      body: AnnotatedRegion(
        // Dark signs of the phone itself, because the sky in the photo is light.
        value: SystemUiOverlayStyle.dark,
        child: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/sample_farm.jpg'),
              fit: BoxFit.cover,
              alignment: Alignment(0.24, 0),
            ),
          ),
          child: Container(
            // Darker at the bottom, so that the words can be read.
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(0, -0.3),
                end: Alignment.bottomCenter,
                colors: [Color(0x00141A0D), Color(0xE6141A0D)],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Look.side, 0, Look.side, 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'StockMan',
                      style: Look.heading
                          .merge(white)
                          .copyWith(fontSize: 46, height: 1.05, letterSpacing: -0.9),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tr('Your herd, on your phone.'),
                      style: Look.plain.merge(white).copyWith(fontSize: 18),
                    ),
                    const SizedBox(height: 24),
                    ...children,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks for an account. Creating one and signing in are one page, so what was typed stays when someone
/// changes between the two.
class _AccountForm extends StatefulWidget {
  const _AccountForm({required this.isNew});

  final bool isNew;

  @override
  State<_AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends State<_AccountForm> {
  late bool _isNew = widget.isNew;
  final _name = TextEditingController(),
      _email = TextEditingController(),
      _password = TextEditingController();
  bool _showPassword = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// The first thing that is still missing, or null.
  String? get _missing {
    final email = _email.text.trim();
    if (_isNew && _name.text.trim().isEmpty) return tr('Enter your name');
    if (email.isEmpty) return tr('Enter your email');
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) return tr('Check the email');
    if (_password.text.isEmpty) return tr('Enter a password');
    return _isNew ? tooShort(_password.text) : null;
  }

  Future<void> _send() async {
    final account = AppScope.of(context).phone.account;
    if (_isNew) {
      await account.register(name: _name.text, email: _email.text, password: _password.text);
    } else {
      try {
        await account.signIn(email: _email.text, password: _password.text);
      } on AccountProblem catch (problem) {
        if (problem != AccountProblem.wrongPassword || !await account.offersGoogle) rethrow;
        throw AccountProblem.wrongPasswordOrGoogle;
      }
    }
    // The phone may offer to keep the password.
    TextInput.finishAutofillContext();
    // The start page below goes on from here.
    if (mounted) Navigator.of(context).popUntil((page) => page.isFirst);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_name, _email, _password]),
    builder: (context, _) => FormPage(
      title: _isNew ? tr('Create an account') : tr('Sign in'),
      button: _isNew ? tr('Create account') : tr('Sign in'),
      missing: _missing,
      onDone: _send,
      below: WordButton(
        _isNew ? tr('I already have an account') : tr('Create an account'),
        onPressed: () => setState(() => _isNew = !_isNew),
      ),
      fields: [
        if (_isNew)
          TypeField(
            tr('Your name'),
            typed: _name,
            longest: 30,
            capitals: TextCapitalization.words,
            fillIn: AutofillHints.name,
          ),
        TypeField(
          tr('Email'),
          typed: _email,
          longest: 100,
          keyboard: TextInputType.emailAddress,
          fillIn: AutofillHints.email,
        ),
        TypeField(
          tr('Password'),
          typed: _password,
          longest: 60,
          hidden: !_showPassword,
          fillIn: _isNew ? AutofillHints.newPassword : AutofillHints.password,
          beside: WordButton(
            _showPassword ? tr('Hide') : tr('Show'),
            onPressed: () => setState(() => _showPassword = !_showPassword),
          ),
        ),
      ],
    ),
  );
}
