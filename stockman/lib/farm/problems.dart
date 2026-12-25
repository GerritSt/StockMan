/// Why the farm book did not save something. The sentence for the farmer is in `screens/words/`.
enum FarmProblem implements Exception {
  /// This person may not do this on this farm.
  notAllowed,

  /// The phone could not write it down. Nothing changed, so it can be tried again.
  notSaved,

  /// This tag is already on an animal in the herd.
  tagInUse,

  /// This tag belonged to an animal that was sold or died.
  tagHasLeft,

  /// There is already a group, camp or product with this name.
  nameInUse,

  /// Something is not filled in yet.
  empty,

  /// This group, animal or session is not there any more.
  gone,

  /// This job was already recorded for this animal. Correct it instead.
  alreadyDone,

  /// The session is finished, or someone else records in it.
  notYours,

  /// There are still cattle in this group, or groups in this camp.
  notEmpty,

  /// Something was recorded for this animal, so it can't be undone any more.
  inUse,

  /// This animal already has a breed.
  breedKnown,

  /// This photo is too large to send to another phone.
  photoTooLarge,

  /// This file is not a photo that every phone can show.
  photoNotRead,

  /// A farm needs a farmer.
  lastFarmer,
}
