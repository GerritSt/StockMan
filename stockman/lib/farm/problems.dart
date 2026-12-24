/// Why the farm book did not save something. The sentence for the farmer is in `screens/words/`.
enum FarmProblem implements Exception {
  /// This person may not do this on this farm.
  notAllowed,

  /// The phone could not write it down. Nothing changed, so it can be tried again.
  notSaved,

  /// This tag is already on an animal in the herd.
  tagInUse,

  /// Something has no name or tag yet.
  empty,

  /// This group, animal or session is not there any more.
  gone,

  /// This job was already recorded for this animal. Correct it instead.
  alreadyDone,

  /// The session is finished, or someone else records in it.
  notYours,
}
