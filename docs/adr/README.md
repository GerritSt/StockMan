# Architecture decisions

[0001 · Field client and sync](0001-field-client.md) is proposed. Flutter first is the working direction. Managed sync adoption in the product remains open. Compare the [application proposal](../architecture/overview.md) with the [data proposal](../architecture/data-model.md) before recording a decision.

[0002 · Farming business account](0002-business-account.md) was accepted on 17 December 2026.

[0003 - Managing cattle for others](0003-managed-cattle.md) records the agreed product scope. See the [simple MVP scope](../architecture/mvp-review.md#one-camp-two-owners). Roles and schema remain proposed.

[0004 - Group movements](0004-group-movements.md) and [0005 - Cattle parentage](0005-cattle-parentage.md) record the product direction agreed on 20 December 2026. The proposed constraints and implementation remain under review.

[0006 - Shared activity sessions](0006-shared-activity-sessions.md) retains numbered groups and multiple jobs. See 0008 for the change to concurrent recording.

[0007 - Join online and keep recording offline](0007-online-joining.md) retains the four starting formats. Online joining applies only to future shared recording.

[0008 - One recorder at a time](0008-single-recorder.md) was accepted on 21 December 2026. It supersedes the MVP requirement for simultaneous recording in 0006 and defers the joining workflow in 0007.

[0009 - Farm verification settings](0009-farm-verification.md) was accepted on 21 December 2026. The owner can change the default per activity for everyone on the farm. Individual exceptions are deferred.

[0010 - Two people share one herd](0010-shared-herd-handover.md) was accepted on 23 December 2026 for the field MVP. It keeps one recorder per session and adds handing a session over.

Use the next number and include context, options, trade-offs, evidence, owner and status. Only record acceptance after Gerrit agrees. Keep accepted decisions immutable and supersede them with a linked record. Update the [overview](../architecture/overview.md) when a decision takes effect.
