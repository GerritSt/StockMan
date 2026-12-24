---
title: Take over a session
summary: See how far someone else is with a session, and take it over. Never two people recording in one session.
updated: 2026-12-24
---

# Take over a session

## What it does

Anna weighs Group 2 and has to leave. Ben goes on.

**Looking.** On Ben's Work page stands "Anna is busy with Group 2", with how far that session is. He can open it and see every weight and dose, but he can't record.

**Asking.** Ben taps "Take over". His phone then says "Waiting for Anna's phone", and he can stop waiting. This also works without signal. The question then goes along with the next contact.

**Giving up.** Anna's phone gives the session up by itself. She only needs to have the app open. Ben can go on once his phone hears it, with everything Anna saved. Anna then sees "Ben records in this session".

![Ben's phone: the Work page while he waits, looking, asking, and waiting](pictures/take-over-ben.png)

**While Anna is typing** her phone keeps the session, and tells her that Ben wants to take over.

**Someone who is off the farm** can't give anything up. So their session can be taken over straight away, with signal.

**The same cattle twice.** When Ben starts a session with cattle that Anna is already weighing, the app warns him first. It can only warn about what his phone has heard. Without signal it may not know about Anna's session.

![Anna is typing, the session of someone who is off the farm, and the warning at the start](pictures/take-over-others.png)

In each pair here, the design is on the left and the app on the right.

![The Work page and the question beside the design](pictures/take-over-beside.png)

## How it is decided who records

This is the hardest rule of the app, so it stands in one place: `stockman/lib/farm/take_over.dart`. Everything that records in a session asks there first.

1. **Only the one who records can give a session away.** Ben's question changes nothing yet. It becomes Ben's session when Anna's phone writes down that it gives it up. From that moment her phone records nothing more in it, even when Ben has not heard it yet. So for a short while nobody can record, but never two people.
2. **The first one who asked gets it.** A question that arrives after Anna already gave the session to someone else does not count.
3. **When Anna is off the farm, the online service decides.** Ben and Cleo could both take her session while they have no signal. So their phones say "Waiting for signal" until the service has it. The first one it hears from has the session.
4. **A finished session ends every question.**

## How the phone knows that nothing is half typed

- **Something is typed or asked:** a weight without Save, an open question or a dose sheet. The phone keeps the session until it is saved or closed, however long that takes.
- **Something is only open,** such as an animal in the crush whose dose must still be given, or the finish page. The phone keeps the session for two minutes. After that, a phone that was put down does not let Ben wait for ever.
- **Nothing is open:** the phone gives it up at once.

## Where to look

- `stockman/lib/farm/take_over.dart`: who records, asking, and giving up.
- `stockman/lib/screens/work/take_over_bar.dart`: the bar above the session and the question.
- `stockman/lib/screens/work/others_at_work.dart`: the lines on the Work page and the warning at the start.
- `stockman/test/farm/take_over_test.dart`: the rules above as tests, which read like a story.

## How it was tested

- Three phones and a stand-in for the online service, with the messages arriving in different orders. Then 300 mornings by chance, in which everyone asks, gives up, stops, records or loses signal at any moment. After every step it was checked that no two people could record.
- The screens on Ben's phone and on Anna's phone, as farmer and as worker, with and without signal, and on small phones with large letters.
- Six faults were put in the rules on purpose. The tests found five. The sixth was about someone who gives a session up after being taken off the farm. That now has its own test, and the rule was made stricter: a phone that knows its person is off the farm records nothing more.
- It was not tried on real phones. That needs two phones and the real online service.

![Looking, asking and waiting on small phones with large letters](pictures/take-over-small.png)

## Choices

- **Looking opens the session itself.** The design shows a small sheet with a few results. The whole table was already there and shows more.
- **Asking also works without signal.** The design had the button off without signal. The task says that the phone waits, so it does.
- **Ben first finishes his own open session.** The button then says "Finish Group 1 first", as in the design.
- **Only a warning for the same cattle.** Ben can still choose "Start anyway", because he may have a good reason.

## Still open

- **Anna's phone must be reached.** If it is lost or its battery is empty, Ben keeps waiting. A farmer can then take Anna off the farm, or Ben starts a new session with the cattle that are left.
- **Anna on two phones counts as one person.** If she signs in on two phones, both can record.
- **A phone without signal does not know yet that its person was taken off the farm.** What is recorded on it after that stays on that phone.
- Several people in one session at the same time is a later stage.
