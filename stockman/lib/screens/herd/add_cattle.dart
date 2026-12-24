import 'package:flutter/widgets.dart';

import '../look/plain_page.dart';

/// Adds cattle, tag after tag. [groupId] is the group they start in.
Future<void> openAddCattle(BuildContext context, {String? groupId}) => openPlainPage(context, 'Add cattle');

/// Adds one tag that was found during a session. Gives the ID of the new animal, or null when nothing
/// was added.
Future<String?> openUnknownTag(BuildContext context, {required String tag, required String sessionId}) =>
    openPlainPage(context, 'Unknown tag');
