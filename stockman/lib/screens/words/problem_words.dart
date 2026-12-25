import '../../account/account.dart';
import '../../farm/problems.dart';
import '../../sharing/farm_service.dart';
import '../../words/words.dart';

/// What the farmer reads when something did not work.
String problemWords(Object problem) => switch (problem) {
  FarmProblem.notAllowed => tr('You can\'t do this on this farm.'),
  FarmProblem.notSaved => tr('Not saved. Try again.'),
  FarmProblem.tagInUse => tr('This tag is already in the herd.'),
  FarmProblem.tagHasLeft => tr('This tag was on an animal that left the herd. Use another.'),
  FarmProblem.nameInUse => tr('This name is already used.'),
  FarmProblem.empty => tr('Something is still missing.'),
  FarmProblem.gone => tr('This is not on the farm any more.'),
  FarmProblem.alreadyDone => tr('This was already recorded.'),
  FarmProblem.notYours => tr('Someone else records in this session, or it is finished.'),
  FarmProblem.notEmpty => tr('There are still cattle or groups in it.'),
  FarmProblem.inUse => tr('Something was already recorded for it.'),
  FarmProblem.breedKnown => tr('The breed is already known.'),
  FarmProblem.photoTooLarge => tr('This photo is too large. Take it again.'),
  FarmProblem.photoNotRead => tr('This photo can\'t be used. Choose another one.'),
  FarmProblem.lastFarmer => tr('A farm needs a farmer.'),
  AccountProblem.noSignal || ServiceProblem.noSignal => tr('This needs signal. Try again.'),
  AccountProblem.wrongPassword => tr('The email or password is wrong.'),
  AccountProblem.wrongPasswordOrGoogle => tr(
    'The email or password is wrong. If you used Google before, go back and choose Continue with Google.',
  ),
  AccountProblem.emailInUse => tr('This email already has an account.'),
  AccountProblem.wrongOldPassword => tr('The old password is wrong.'),
  AccountProblem.passwordRefused => tr('This password can\'t be used. Choose another one.'),
  AccountProblem.passwordNotSure => tr(
    'No answer came, so we don\'t know if the new password was saved. Try again when you have signal.',
  ),
  AccountProblem.emailRefused => tr('This email can\'t be used. Check it.'),
  AccountProblem.tooManyTries => tr('Too many tries. Wait a few minutes.'),
  AccountProblem.serviceDown => tr('Signing in does not work right now. Try again later.'),
  AccountProblem.notReady => tr('Signing in is not set up in this app.'),
  AccountProblem.googleNotReady => tr('Google does not work here yet. Use your email.'),
  AccountProblem.nobodyChosen => tr('You did not choose a Google account.'),
  ServiceProblem.notOnFarm => tr('You are not on this farm any more.'),
  ServiceProblem.wrongCode => tr('This code does not work. Ask for a new one.'),
  ServiceProblem.tooManyCodes => tr('Too many wrong codes. Wait an hour, then ask for a new code.'),
  ServiceProblem.lastFarmer => tr('A farm needs a farmer.'),
  ServiceProblem.notSignedIn => tr('Sign out and sign in again first.'),
  _ => tr('Something went wrong. Try again.'),
};
