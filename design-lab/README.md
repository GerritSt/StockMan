# Disposable design exercises

These examples are outside the app, production migrations and Cloudflare hub. Use only invented data. Automated tests use disposable services. The [private field build](field/README.md) is a separate opt-in for the isolated development project.

## Supabase and PowerSync

The [weighing experiment](sync/README.md) uses a temporary local Supabase CLI stack, a self-hosted PowerSync service and the Flutter SDK. It tests real service boundaries separately from the simpler exercises below.

Two additional users share the West animal. The [Linux pair test](sync/test/pair_test.dart) stages separate and simultaneous reconnects. The [Android driver](phones/pair.py) uses two emulators with separate app data. The shared [weighing screen](phones/main.dart) and [field procedure](field/README.md) are isolated from the app under review.

## Weight estimates

Run `python3 design-lab/weight-estimates/trial.py` from the root. It needs numpy. It compares [ways to estimate a weight](../docs/research/weight-estimates.md) on invented herds and plants typing mistakes. [combined.py](weight-estimates/combined.py) does the same for type, age, own growth and the group together. Each takes about 20 seconds and writes no files.

## The farm record

Run `node design-lab/farm-record/model.mjs` from the root. It checks the idea behind [the farm record](../docs/architecture/farm-record.md). Two pretend phones record without contact and must end the same. It also times opening a large farm. It takes a few seconds and writes no files.

## Farm access

Run `bash design-lab/postgres/run.sh` from the repo root with Python 3.10+ and Docker on Linux. It starts an isolated PostgreSQL 16 container with no published ports, runs [the test script](postgres/verify.sql) as a transaction and discards the container. No host database URL is read. The job fails if any expected denial unexpectedly succeeds.

The [model](postgres/model.sql) tests [these assignments](../docs/architecture/access.md). The actor setting is an intentionally replaceable test double. A signed-in production client must never supply the authenticated subject. Read and write policies run as a restricted role. The fixture does not cover storage, invitations, transferring animals, concurrent role changes or offline expiry. Do not copy it into a deployable migration.

## Offline capture

Run `python -m unittest discover -s design-lab/offline -v` from the root. The [device exercise](offline/device.py) uses SQLite and the Python standard library. It models an immutable observation, a durable outbox, scoped recovery and acknowledgements. It stores synthetic data in a temporary file and tests transaction rollback, reopening, receipt collisions, rejected events and scope changes. A scope filter is not encryption.

The Docker command above then creates a fresh synthetic schema in the same disposable container for [reconciliation](offline/reconcile.py). Fifty generated observations are saved in two sessions, sent twice across separate database transactions and checked from a second authorised identity. Compare IDs and values rather than totals alone. SQL identity is fixed by the harness. No live device, real network or automatic change feed participates.

Discard the folder after testing. No external Python dependencies or database credentials are required.

## A shared herd

Run `bash design-lab/shared-herd/run.sh` from the root. It needs the PostgreSQL 16 programs, and makes a throwaway database without a network port. It checks [the functions](shared-herd/service.sql) behind [sharing a farm](../docs/architecture/sharing.md): who is refused, what happens after a lost reply, and two phones sending at once. The sign-in is a stand-in. It takes about 10 seconds and leaves nothing behind.
