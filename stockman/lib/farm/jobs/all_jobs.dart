import 'job.dart';
import 'vaccinate.dart';
import 'weigh.dart';

/// Every job this app knows, in the order they are done at the crush.
const allJobs = <Job>[Weigh(), Vaccinate()];

/// Null when the record comes from a newer app.
Job? jobOf(String id) => allJobs.where((job) => job.id == id).firstOrNull;
