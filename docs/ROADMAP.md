# Discord Blood Roadmap

> **Current status:** `v0.15.0-preview` is the current published pre-release, adding acknowledgement metrics, rate-limit reservations, append-only journal state backend, non-blocking structured logging, Gateway reliability/single-process sharding supervision, application permissions, credential redaction, private storage file permissions and standalone bot composition. Focused live verification completed; the measured live REST median latency reduction was 29.7% (v0.14.0 median 276.5 ms vs v0.15.0 median 194.5 ms, n=40 each), while the 500 ms p95 target is not claimed achieved.

## Current release line

| Version | Focus | Status |
| --- | --- | --- |
| `develop/0.16.0` (M0-M1) | Compatibility guardrails, bounded structured API errors, reusable cursor pagination and additive model expansion | Unpublished offline checkpoint; M2 not started |
| `v0.15.0-preview` (M1-M6) | Acknowledgement metrics, atomic rate-limit reservations, append-only journal state backend, non-blocking structured logging, Gateway reliability and single-process sharding supervision, application permissions, credential redaction and private storage file permissions | Published pre-release; focused live verification completed |
| `v0.14.0-preview` | Effectful runtime, durable state and background jobs | Published pre-release |
| `v0.13.2-preview` | Blood 0.0.25 toolchain compatibility | Published pre-release |
| `v0.13.1-preview` | Security and repository quality hotfix | Published pre-release |
| `v0.13.0-preview` | Developer experience and reliability | Published pre-release |
| `v0.12.1-preview` | Gateway reliability hotfix | Published pre-release |
| `v0.12.0-preview` | Platform and scale | Published pre-release |
| `v0.11.0-preview` | Management, events and attachments | Published pre-release |
| `v0.10.0-preview` | Developer experience and API expansion | Published pre-release |

## What is next

The unpublished `develop/0.16.0` M0-M1 checkpoint adds compatibility regression guardrails (commit `e3450d2`), bounded credential-safe `ApiError`/`FieldError` parsing, typed JSON helpers, reusable cursor pagination for existing endpoints, and additive model expansion. It preserves all 642 v0.15.0-preview baseline tests (664 total with 6 M0 and 16 M1 tests) and all 51 benchmarks. M1 is an offline checkpoint: no M2 endpoints (users/DM/search/new pins/webhooks/invites), authenticated Discord operations or publication were performed. **Recorded correction:** future command deployment APIs must default to read-only planning; destructive pruning/replacement require explicit opt-in. `SyncMode` is unchanged and no command deployment API was added in M1.

The published `v0.15.0-preview` release (M1-M6) includes: acknowledgement latency/pool metrics and deadline-aware acknowledgements, atomic rate-limit reservations with bounded pacing, an opt-in append-only journal state backend with checksums, snapshots, backups, recovery and advisory locking, non-blocking structured logging with bounded append and an opt-in asynchronous file logger, Gateway reliability with single-process shard supervision, bounded restarts, cooperative shutdown, presence pacing, shared in-process rate limits and shard-zero-only scheduled work, application-permission parsing and checks separate from member permissions, broader credential-key redaction, owner-only POSIX permissions for private state/journal/log files, and the standalone bot's combined pooled transport, journal state, async logging and shared rate-limit composition. The 64-shard bound, shard-zero-only scheduling and single-process-only coordination limitations remain; cross-process coordination is not provided. Focused live verification completed for the release (v0.15.0 guided interaction sample n=12; v0.14.0 guided interaction sequence skipped; controlled RESUME PASS for both; cleanup verified); the measured live REST median latency reduction was 29.7% (v0.14.0 median 276.5 ms vs v0.15.0 median 194.5 ms, n=40 each), while the 500 ms p95 target is not claimed achieved. The 0.14.0-preview release adds the effectful runtime, durable `StateBackend`, effectful logging, background jobs and effectful event routing while preserving the 507 v0.13.2 baseline tests and adding 71 tests (578 total). Focused offline and guided live verification completed on Windows x86-64 with Blood 0.0.25; Linux and GitHub Actions remain unverified because the existing GitHub Actions billing restriction is unresolved. The 0.13.2-preview and 0.13.1-preview live verification records remain in [LIVE-VERIFICATION.md](LIVE-VERIFICATION.md).

## Historical records

The full v0.10 roadmap proposal, competitive comparison, milestone progress records and older verification reports are preserved in [docs/history/](history/README.md). Current release notes and verification results are in [CHANGELOG.md](../CHANGELOG.md), [TESTING.md](TESTING.md), [PERFORMANCE.md](PERFORMANCE.md), the [0.15.0-preview release notes](release-notes-0.15.0-preview.md), the [0.14.0-preview release notes](release-notes-0.14.0-preview.md), the [0.13.2-preview release notes](release-notes-0.13.2-preview.md) and the [0.13.1-preview release notes](release-notes-0.13.1-preview.md).
