import 'package:flutter/material.dart';

import '../../farm/people.dart';
import '../farm/count.dart';
import '../farm/dip.dart';
import '../farm/move_group.dart';
import '../farm/wean.dart';
import '../farm_scope.dart';
import '../herd/in_and_out/birth.dart';
import '../herd/in_and_out/buy.dart';
import '../herd/in_and_out/sell.dart';
import '../look/sign_button.dart';
import 'vet/vet_visit_page.dart';
import 'vet/visit_sheet.dart';

/// The jobs that are not done in a session: whole groups, and cattle that come in or go out, and the vet. Everyone sees
/// only what they may do.
class WorkTiles extends StatelessWidget {
  const WorkTiles({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context);
    final work = scope.can(Act.recordWork), herd = scope.can(Act.changeHerd);
    return SignButtons([
      if (herd) SignButton('Move a group', Icons.arrow_forward, () => openMoveGroup(context)),
      if (work) ...[
        SignButton('Dip', dipSign, () => openDip(context)),
        SignButton('Count', countSign, () => openCount(context)),
        SignButton('Birth', Icons.add_circle_outline, () => openBirth(context)),
      ],
      if (herd) ...[
        SignButton('Wean', weanSign, () => openWean(context)),
        SignButton('Buy cattle', Icons.file_download_outlined, () => openBuy(context)),
        SignButton('Sell cattle', Icons.file_upload_outlined, () => openSell(context)),
        SignButton('Vet\'s visit', vetSign, () => openVetVisit(context)),
      ],
    ]);
  }
}
