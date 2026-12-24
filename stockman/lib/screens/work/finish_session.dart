import 'package:flutter/widgets.dart';

import '../look/plain_page.dart';

/// Says what is left, skips it with one reason and finishes the session.
Future<void> openFinish(BuildContext context, String sessionId) => openPlainPage(context, 'Finish session');
