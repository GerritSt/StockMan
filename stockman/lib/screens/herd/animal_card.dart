import 'package:flutter/widgets.dart';

import '../look/plain_page.dart';

/// One animal with its history, as a popup over the page.
Future<void> openAnimal(BuildContext context, String animalId) => openPlainPage(context, 'Animal');
