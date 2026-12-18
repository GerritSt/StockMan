# 0001 · Field client and sync

**Proposed · 17 December 2026 · decision owner Gerrit**

Commercial beef farmers need phone access where work happens. Flutter already supports cattle records. Supabase provides the current remote API. Neither proves reliable offline delivery.

| Option | Advantage | Cost or risk |
| --- | --- | --- |
| Flutter + Supabase + local transactional store and outbox | Reuse mobile code and control retries and event identity | Own migrations, reconciliation, permissions and replay tests |
| Flutter + managed sync | May reduce custom replication work | Check pricing, schema restrictions, access revocation and export before adoption |
| Web client using the hub pattern | Familiar web tooling and distribution | Rebuild mobile flows and prove durable storage on target phones. The hub replaces pending drafts by key, which would lose observations keyed by animal. |

**Recommendation.** Keep Flutter and Supabase for the first comparison. After agreement on scope, test one event type on two phones using [the offline scenarios](../architecture/sync.md). Compare support effort, data isolation, field reliability and operating cost. If it fails, record the failure and revisit alternatives before choosing a vendor. The [18 December experiment](../architecture/sync.md) tested PowerSync in isolation. Adoption in the product and any production change remain open.
