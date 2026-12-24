---
title: Design and verify the farming business boundary
status: done
done: 2026-12-17
phase: Vision
who: Codex, for Gerrit to review
estimate: 8
actual: 1.5
review: 0.4
order: 1
created: 2026-12-17
from: Phased foundation review
---
One scope across four checkpoints. Record account ownership. Test proposed database permissions and replay in isolation. Rehearse interrupted capture with synthetic records. Isolate current Flutter herd reads and verify failure handling. Keep the legacy data source working without migrating a tenant.

Prepared for review in draft PR 5. The access exercise, 50-event replay and client tests run independently of live projects. Full mobile sync, production policies and a pilot remain separate work.

The app still reads existing online farms. Design-lab evidence does not mean membership policies or offline operation have been shipped.
