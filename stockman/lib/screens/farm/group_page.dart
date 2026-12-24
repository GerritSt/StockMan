import 'package:flutter/widgets.dart';

import '../look/plain_page.dart';

/// One group: its cattle, its name and its camp.
Future<void> openGroup(BuildContext context, String groupId) => openPlainPage(context, 'Group');

Future<void> openNewGroup(BuildContext context) => openPlainPage(context, 'New group');

Future<void> openNewCamp(BuildContext context) => openPlainPage(context, 'New camp');
