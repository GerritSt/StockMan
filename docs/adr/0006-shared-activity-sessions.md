# 0006 - Members can join a session and record separate activities

**Product direction agreed by Gerrit on 20 December 2026.** Sharing a session and combining jobs are requirements. The interaction, permissions, input categories and sync rules below are proposals.

## Decision

Use group numbers for now, such as Group 1 and Group 2. This refines [group movements](0004-group-movements.md). The number is how the farmer recognises the group. Keep a stable internal ID when a group changes camps.

A member starts an activity session. Other authorised farm members can join that session and work at the same time, including during a loss of signal. One person can also do the whole session. Choose one or more activities for the pass. A weighing and a vaccination remain separate jobs with separate answers for each eligible animal.

## Why

A combined "weigh and vaccinate" result would hide partial work. Separate sessions for each worker would leave the manager to match lists. The existing [local app](../features/activity-mvp.md) already keeps independent results on one device. The shared design adds participants and reconciliation while preserving that distinction.

## Consequences and limits

Start with the [four common ways to enter a result](../features/activities.md#ways-to-enter-a-result). Keep specialist checks for actions that affect the register. For a first shared trial, prepare each phone online and let it record locally after disconnection. A phone cannot know what another disconnected phone just recorded. Distinguish joining for the first time without coverage from continuing an already joined session.

See the [two-phone walkthrough](../features/activities.md#one-session-on-two-phones), [reconciliation rules](../architecture/activities.md#joining-and-finishing-a-shared-session) and [review cases](../architecture/mvp-review.md#two-phones-one-list). This decision leaves first-time offline joining and final correction permissions open. It does not approve a database migration or release.
