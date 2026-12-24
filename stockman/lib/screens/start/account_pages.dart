import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../farm_scope.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../words/problem_words.dart';

/// Creating an account and signing in. The start page shows it when nobody is signed in.
class AccountPages extends StatelessWidget {
  const AccountPages({super.key});

  void _open(BuildContext context, {required bool isNew}) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => _AccountForm(isNew: isNew)));

  @override
  Widget build(BuildContext context) => WelcomePhoto(
    children: [
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Look.text),
        onPressed: () => _open(context, isNew: true),
        child: const Text('Create an account'),
      ),
      const SizedBox(height: 8),
      TextButton(
        style: TextButton.styleFrom(foregroundColor: Colors.white),
        onPressed: () => _open(context, isNew: false),
        child: const Text('Sign in'),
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
                      style: Look.heading.merge(white).copyWith(fontSize: 46, height: 1.05, letterSpacing: -0.9),
                    ),
                    const SizedBox(height: 4),
                    Text('Your herd, on your phone.', style: Look.plain.merge(white).copyWith(fontSize: 18)),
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
  final _name = TextEditingController(), _email = TextEditingController(), _password = TextEditingController();
  bool _showPassword = false;

  static const _shortest = 8;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// The first thing that is still missing, or null.
  String? get _missing {
    final email = _email.text.trim(), short = _shortest - _password.text.length;
    if (_isNew && _name.text.trim().isEmpty) return 'Enter your name';
    if (email.isEmpty) return 'Enter your email';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) return 'Check the email';
    if (_password.text.isEmpty) return 'Enter a password';
    if (_isNew && short > 0) return short == 1 ? '1 more character' : '$short more characters';
    return null;
  }

  Future<void> _send() async {
    final account = AppScope.of(context).phone.account;
    if (_isNew) {
      await account.register(name: _name.text, email: _email.text, password: _password.text);
    } else {
      await account.signIn(email: _email.text, password: _password.text);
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
      title: _isNew ? 'Create an account' : 'Sign in',
      button: _isNew ? 'Create account' : 'Sign in',
      missing: _missing,
      onDone: _send,
      below: TextButton(
        onPressed: () => setState(() => _isNew = !_isNew),
        child: Text(_isNew ? 'I already have an account' : 'Create an account'),
      ),
      fields: [
        if (_isNew)
          TypeField(
            'Your name',
            typed: _name,
            longest: 30,
            capitals: TextCapitalization.words,
            fillIn: AutofillHints.name,
          ),
        TypeField(
          'Email',
          typed: _email,
          longest: 100,
          keyboard: TextInputType.emailAddress,
          fillIn: AutofillHints.email,
        ),
        TypeField(
          'Password',
          typed: _password,
          longest: 60,
          hidden: !_showPassword,
          fillIn: _isNew ? AutofillHints.newPassword : AutofillHints.password,
          beside: OutlinedButton(
            onPressed: () => setState(() => _showPassword = !_showPassword),
            child: Text(_showPassword ? 'Hide' : 'Show'),
          ),
        ),
      ],
    ),
  );
}

/// A page that asks for something, with one button at the bottom. The button says what is still [missing],
/// and waits while [onDone] is busy. When that fails the page says why, and what was typed stays.
class FormPage extends StatefulWidget {
  const FormPage({
    super.key,
    required this.title,
    required this.fields,
    required this.button,
    required this.missing,
    required this.onDone,
    this.below,
  });

  final String title, button;
  final List<Widget> fields;
  final String? missing;
  final Future<void> Function() onDone;

  /// Another way to go on, below the fields.
  final Widget? below;

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  bool _busy = false;
  String? _problem;

  Future<void> _done() async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await widget.onDone();
    } catch (problem) {
      _problem = problemWords(problem);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: FarmHeader(widget.title),
    body: AutofillGroup(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Look.side, 14, Look.side, 14),
        children: [
          ...widget.fields,
          if (_problem != null)
            Semantics(
              liveRegion: true,
              child: Text(_problem!, style: Look.strong.copyWith(color: Look.warning)),
            ),
          if (widget.below != null)
            Transform.translate(
              // The words of the button stand below the fields, not its edge.
              offset: const Offset(-12, 0),
              child: Align(alignment: Alignment.centerLeft, child: widget.below),
            ),
        ],
      ),
    ),
    bottomNavigationBar: Padding(
      // The button stays above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const DoubleLine(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Look.boxSide, vertical: 9),
              child: FilledButton(
                onPressed: _busy || widget.missing != null ? null : _done,
                child: Text(_busy ? 'One moment' : widget.missing ?? widget.button),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A field with its name above it, and sometimes a button [beside] it.
class TypeField extends StatelessWidget {
  const TypeField(
    this.name, {
    super.key,
    required this.typed,
    required this.longest,
    this.keyboard = TextInputType.text,
    this.capitals = TextCapitalization.none,
    this.hidden = false,
    this.fillIn,
    this.beside,
  });

  final String name;
  final TextEditingController typed;

  /// How many characters it takes.
  final int longest;
  final TextInputType keyboard;
  final TextCapitalization capitals;

  /// Shows dots, for a password.
  final bool hidden;

  /// What the phone may fill in by itself, one of the [AutofillHints].
  final String? fillIn;
  final Widget? beside;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: Text(name, style: Look.strong.copyWith(fontSize: 15))),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: Semantics(
                label: name,
                child: TextField(
                  controller: typed,
                  keyboardType: keyboard,
                  textCapitalization: capitals,
                  obscureText: hidden,
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.next,
                  autofillHints: fillIn == null ? null : [fillIn!],
                  inputFormatters: [LengthLimitingTextInputFormatter(longest)],
                  style: Look.plain.copyWith(fontSize: 18),
                ),
              ),
            ),
            if (beside != null) ...[
              const SizedBox(width: 6),
              // As high as the field.
              SizedBox(height: 52, child: beside),
            ],
          ],
        ),
      ],
    ),
  );
}
