import '../../account/account.dart';
import '../../farm/problems.dart';
import '../../sharing/farm_service.dart';

/// What the farmer reads when something did not work.
String problemWords(Object problem) => switch (problem) {
  FarmProblem.notAllowed => 'You can\'t do this on this farm.',
  FarmProblem.notSaved => 'Not saved. Try again.',
  FarmProblem.tagInUse => 'This tag is already in the herd.',
  FarmProblem.tagHasLeft => 'This tag was on an animal that left the herd. Use another.',
  FarmProblem.nameInUse => 'This name is already used.',
  FarmProblem.empty => 'Something is still missing.',
  FarmProblem.gone => 'This is not on the farm any more.',
  FarmProblem.alreadyDone => 'This was already recorded.',
  FarmProblem.notYours => 'Someone else records in this session, or it is finished.',
  FarmProblem.notEmpty => 'There are still cattle or groups in it.',
  FarmProblem.inUse => 'Something was already recorded for it.',
  FarmProblem.breedKnown => 'The breed is already known.',
  FarmProblem.photoTooLarge => 'This photo is too large. Take it again.',
  FarmProblem.photoNotRead => 'This photo can\'t be used. Choose another one.',
  FarmProblem.lastFarmer => 'A farm needs a farmer.',
  AccountProblem.noSignal || ServiceProblem.noSignal => 'This needs signal. Try again.',
  AccountProblem.wrongPassword => 'The email or password is wrong.',
  AccountProblem.wrongPasswordOrGoogle =>
    'The email or password is wrong. If you used Google before, go back and choose Continue with Google.',
  AccountProblem.emailInUse => 'This email already has an account.',
  AccountProblem.wrongOldPassword => 'The old password is wrong.',
  AccountProblem.passwordRefused => 'This password can\'t be used. Choose another one.',
  AccountProblem.passwordNotSure =>
    'No answer came, so we don\'t know if the new password was saved. Try again when you have signal.',
  AccountProblem.emailRefused => 'This email can\'t be used. Check it.',
  AccountProblem.tooManyTries => 'Too many tries. Wait a few minutes.',
  AccountProblem.serviceDown => 'Signing in does not work right now. Try again later.',
  AccountProblem.notReady => 'Signing in is not set up in this app.',
  AccountProblem.googleNotReady => 'Google does not work here yet. Use your email.',
  AccountProblem.nobodyChosen => 'You did not choose a Google account.',
  ServiceProblem.notOnFarm => 'You are not on this farm any more.',
  ServiceProblem.wrongCode => 'This code does not work. Ask for a new one.',
  ServiceProblem.tooManyCodes => 'Too many wrong codes. Wait an hour, then ask for a new code.',
  ServiceProblem.lastFarmer => 'A farm needs a farmer.',
  ServiceProblem.notSignedIn => 'Sign out and sign in again first.',
  _ => 'Something went wrong. Try again.',
};
