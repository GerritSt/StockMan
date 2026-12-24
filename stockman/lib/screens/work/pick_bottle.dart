import 'package:flutter/widgets.dart';

import '../../farm/record.dart';
import '../look/plain_page.dart';

/// Picks a product that was used before or adds one, and asks the batch and expiry of the bottle. Gives
/// the copy that goes into each dose, or null.
Future<Data?> pickBottle(BuildContext context) => openPlainPage(context, 'Bottle');
