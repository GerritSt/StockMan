import 'package:flutter/material.dart';

import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../words/problem_words.dart';

/// Signs in with a Google account, on the photo of the first page.
///
/// It only shows when Google works in this app. The buttons below it stay where they are when it comes.
class GoogleButton extends StatefulWidget {
  const GoogleButton({super.key});

  @override
  State<GoogleButton> createState() => _GoogleButtonState();
}

class _GoogleButtonState extends State<GoogleButton> {
  Future<bool>? _shows;
  bool _busy = false;
  String? _problem;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _shows ??= AppScope.of(context).phone.account.offersGoogle;
  }

  Future<void> _signIn() async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      // The start page goes on from here by itself.
      await AppScope.of(context).phone.account.signInWithGoogle();
    } catch (problem) {
      if (mounted) setState(() => _problem = problemWords(problem));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _shows,
    builder: (context, shows) => shows.data != true
        ? const SizedBox.shrink()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_problem case final problem?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(problem, style: Look.strong.copyWith(color: Colors.white)),
                  ),
                ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Look.text),
                onPressed: _busy ? null : _signIn,
                child: _busy
                    ? Text(tr('One moment'))
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // The sign of Google in its own colours, as Google asks.
                          Image(image: AssetImage('assets/images/google_g.png'), width: 22, height: 22),
                          SizedBox(width: 12),
                          Flexible(child: Text(tr('Continue with Google'))),
                        ],
                      ),
              ),
              const SizedBox(height: 10),
            ],
          ),
  );
}
