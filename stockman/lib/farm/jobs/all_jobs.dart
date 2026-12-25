import 'brand.dart';
import 'castrate.dart';
import 'condition.dart';
import 'dehorn.dart';
import 'deworm.dart';
import 'ear_tag.dart';
import 'inspect.dart';
import 'job.dart';
import 'pregnancy.dart';
import 'vaccinate.dart';
import 'weigh.dart';

/// Every job this app knows, in the order they are done at the crush. The doses come last.
const allJobs = <Job>[
  Weigh(), CheckEarTag(), Condition(), Pregnancy(), Inspect(), Brand(), Castrate(), Dehorn(), Deworm(), //
  Vaccinate(),
];

/// Null when the record comes from a newer app.
Job? jobOf(String id) => allJobs.where((job) => job.id == id).firstOrNull;
