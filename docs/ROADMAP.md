# Discord Blood Roadmap

> **Current status:** `v0.14.0-preview` is the current published pre-release, adding safe command sync, shared rate limits, effectful logging, durable state, effectful handlers, background jobs and effectful event routing. The unpublished `develop/0.15.0` line contains M1-M5 offline checkpoints (acknowledgement metrics, rate-limit reservations, append-only journal state backend, non-blocking structured logging and Gateway reliability/single-process sharding supervision); no v0.15.0 publication is made.

## Current release line

| Version | Focus | Status |
| --- | --- | --- |
| `v0.15.0` (M1-M5) | Acknowledgement metrics, atomic rate-limit reservations, append-only journal state backend, non-blocking structured logging, Gateway reliability and single-process sharding supervision | Unpublished offline development checkpoint |
| `v0.14.0-preview` | Effectful runtime, durable state and background jobs | Published pre-release |
| `v0.13.2-preview` | Blood 0.0.25 toolchain compatibility | Published pre-release |
| `v0.13.1-preview` | Security and repository quality hotfix | Published pre-release |
| `v0.13.0-preview` | Developer experience and reliability | Published pre-release |
| `v0.12.1-preview` | Gateway reliability hotfix | Published pre-release |
| `v0.12.0-preview` | Platform and scale | Published pre-release |
| `v0.11.0-preview` | Management, events and attachments | Published pre-release |
| `v0.10.0-preview` | Developer experience and API expansion | Published pre-release |

## What is next

The unpublished `develop/0.15.0` line has completed M1-M5 offline checkpoints: acknowledgement latency/pool metrics and deadline-aware acknowledgements, atomic rate-limit reservations with bounded pacing, an opt-in append-only journal state backend with checksums, snapshots, backups, recovery and advisory locking, non-blocking structured logging with bounded append and an opt-in asynchronous file logger, and Gateway reliability with single-process shard supervision, bounded restarts, cooperative shutdown, presence pacing, shared in-process rate limits and shard-zero-only scheduled work. Cross-process coordination is not provided. No authenticated live verification or v0.15.0 publication has been performed. The 0.14.0-preview release adds the effectful runtime, durable `StateBackend`, effectful logging, background jobs and effectful event routing while preserving the 507 v0.13.2 baseline tests and adding 71 tests (578 total). Focused offline and guided live verification completed on Windows x86-64 with Blood 0.0.25; Linux and GitHub Actions remain unverified because the existing GitHub Actions billing restriction is unresolved. The 0.13.2-preview and 0.13.1-preview live verification records remain in [LIVE-VERIFICATION.md](LIVE-VERIFICATION.md).

## Historical records

The full v0.10 roadmap proposal, competitive comparison, milestone progress records and older verification reports are preserved in [docs/history/](history/README.md). Current release notes and verification results are in [CHANGELOG.md](../CHANGELOG.md), [TESTING.md](TESTING.md), [PERFORMANCE.md](PERFORMANCE.md), the [0.14.0-preview release notes](release-notes-0.14.0-preview.md), the [0.13.2-preview release notes](release-notes-0.13.2-preview.md) and the [0.13.1-preview release notes](release-notes-0.13.1-preview.md).
