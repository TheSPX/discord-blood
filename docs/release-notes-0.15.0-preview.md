# Discord Blood v0.15.0-preview - Reliability, Application Permissions and Private Storage

> **Status:** published as the `v0.15.0-preview` GitHub pre-release on top of `v0.14.0-preview`. Windows x86-64 offline verification and focused live verification completed with Blood 0.0.25; the measured live REST median latency reduction was 29.7% (v0.14.0 median 276.5 ms vs v0.15.0 median 194.5 ms, n=40 each), while the 500 ms p95 target is not claimed achieved. Linux offline verification was not possible in this environment (no WSL, Docker or Linux host) and live Linux networking remains unverified. No billing changes or unrelated Dependabot merges were performed. See [Verification](#verification), [Focused live verification](#focused-live-verification), [Security review](#security-review) and [Known limitations](#known-limitations).

Discord Blood is a Discord SDK and bot CLI written entirely in Blood. Version 0.15.0-preview is an additive release on top of `v0.14.0-preview` that completes the M1-M6 reliability, security and platform-compatibility work. Existing public APIs remain available. Blood 0.0.25 is required.

## Highlights

- **M1 - Acknowledgement metrics and deadline-aware acknowledgements:** `AckLatencyMetrics`, `RunReport.ack_latency`, `HttpPoolSnapshot`, `HttpPoolMetrics` (`Noop`/`Reactor`) and `Client.run_report_controlled_effectful_with_pool_metrics`. Acknowledgement callbacks wait for a known rate-limit cooldown only when it fits the remaining interaction deadline, cap the single HTTP attempt to the remaining budget, never retry ambiguous/rejected callbacks and suppress duplicate deferred acknowledgements with a claim gate.
- **M2 - Atomic rate-limit reservations:** `RateBook.reserve`/`complete`/`complete_ambiguous`/`cancel`, `RateLimits.reserve`/`complete`/`complete_ambiguous`/`cancel`, `rate_limit_acquire`, bounded per-bucket capacity and in-flight reservations, per-book global pacing (default 50 requests/second), out-of-order response reconciliation with bucket epochs, and opt-in `RuntimeConfig.ack_workers` (default 1, range 1..=4).
- **M3 - Append-only journal state backend:** `StateBackend.Journal(config)` with checksummed CRC32 snapshot/journal records, periodic compaction, bounded journal size/record count, retained backups, v0.14.0 version-1 JSON migration, interrupted-compaction/truncated-tail/backup recovery, fail-closed corruption handling, advisory per-operation locking via `std.sys.Fs.try_lock_path`, checksummed manifest (`<path>.meta`), stale-writer rejection and explicit `journal_sync` atomic-vs-durable semantics.
- **M4 - Bounded append and asynchronous logging:** `Log.File` appends instead of rewriting the whole file; `Log.AsyncFile(config)` enqueues redacted records into a bounded queue (`LogFileConfig.async_queue_capacity`, default 1024, max 65536) and a dedicated `Log.async_file_worker` performs file I/O outside the mutex. `LogControl.flush()`/`shutdown()` are explicit barriers; queue saturation drops records without blocking Gateway heartbeats.
- **M5 - Gateway reliability and single-process sharding supervision:** `ShardSupervisorConfig` (bounded `max_shards` 1..=64, `shard_count` 0 = discover, `max_restarts` 0..=10, `restart_backoff_ms` 0..=60000, `stop_on_fatal`), `Discovery.plan`/`resolve`, bounded retry helpers, `ShardClientFactory`, `Client.to_config`, single-process supervisor entry points, independent per-shard `GatewaySession` state and `RunReport`, aggregate `ShardSupervisorReport` diagnostics, presence payload validation and `GatewayPacer` outbound pacing (5 presence per 20s and 120 sends per 60s per connection), shared in-process rate limits, shard-zero-only scheduled tasks and background jobs, scheduler readiness failure handling, and `LogControl.queued()`/`capacity()` diagnostics.
- **M6 - Application permissions, credential redaction and private storage:** `parse_permission_bits`, `app_permissions`, `default_member_permissions` and `has_app_permission`; `Event.app_permissions`/`Event.app_has_permission`; `Check.app_permission_all`/`Check.app_permission_any` evaluated separately from member permissions; `SlashCall.app_permissions`; expanded credential-key redaction; `file_security.blood` with `PRIVATE_FILE_MODE` (`0600`), `private_file_mode_supported`, `secure_file_mode` and `secure_existing_file`; owner-only POSIX permissions for state/journal/manifest/backup/log files with fail-closed `permission failed` handling.

## Standalone bot migration

The separate `blood-guild-bot` project (kept outside the SDK repository) migrated to the `v0.15.0-preview` release candidate and now composes the M1-M6 services together in its live path:

1. **Pooled transport:** `http.Client.Reactor` + `HttpPoolMetrics.Reactor` with `Client.run_report_controlled_effectful_with_pool_metrics`.
2. **Journal state:** `StateBackend.Journal` with the default compaction, size, backup and sync settings.
3. **Asynchronous logging:** `Log.AsyncFile` with a forked `Log.async_file_worker`, deferred `LogControl.shutdown()` and worker join, and validated `BOT_LOG_ASYNC_QUEUE_CAPACITY` (1..=65536, default 1024).
4. **Shared rate limits:** `RateLimits.Shared` shared across preflight and runtime.
5. **Application permissions and private storage:** application-permission checks separate from member permissions, expanded credential redaction and owner-only POSIX file modes where supported.

The bot preserves its 63 tests and adds 8 M6 tests (71 total). See the bot repository's `docs/VERIFICATION.md`, `docs/LIMITATIONS.md` and `docs/SECURITY.md`.

## Verification

| Check | Result |
| --- | --- |
| `blood check apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench apps/bdiscord-bench-effect apps/bdiscord-bench-scheduler` | `ok: check` |
| `blood lint ...` (same packages) | `ok: 0 lint findings` |
| `blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello` | `picked=642 executed=642 passed=642 failed=0 skipped=0 refused=0` (635 M5 baseline preserved + 7 additive M6 tests) |
| CLI and showcase builds | `bdiscord 0.15.0`; `showcase --demo` exit 0 |
| Benchmarks | 51 preserved; raw candidate JSON in `docs/performance-baseline-0.15.0-m6-candidate.json`; final median delta +6.10% vs M5 candidate (17 faster, 34 slower), allocations unchanged |
| Standalone bot | `blood check` ok; `blood lint` 0 findings; `71/71` native tests (63 preserved + 8 M6 tests); build ok |
| Linux offline verification | Not possible in this environment (WSL not installed; no Docker or Linux host); live Linux networking remains unverified |
| Focused live verification | Completed in the authorized test category; see [Focused live verification](#focused-live-verification) and [LIVE-VERIFICATION-0.15.0.md](LIVE-VERIFICATION-0.15.0.md). v0.15.0 guided sample n=12; v0.14.0 guided sample skipped; controlled RESUME PASS for both; cleanup verified. |
| Release archives | Source and Windows archives published with `SHA256SUMS` and `PACKAGE-README.txt`; fresh extraction verified (source archive check ok, lint 0 findings, 642/642 tests, both builds; Windows archive `bdiscord 0.15.0` and `showcase --demo` exit 0); SHA-256 checksums verified |

### M6 SDK tests

- Application permissions parse and check separately from member permissions, including Administrator implication and missing/malformed/overflowing fields failing closed; `default_member_permissions` parsing.
- Expanded credential-key redaction covers the additional secret keys while preserving safe keys.
- Pooled reactor reuses one local keep-alive connection (`dials=1`, `reuses=1`).
- Private storage files use owner-only permissions where supported.
- Journal and log files are created with private permissions where supported.

### M6 standalone bot tests

- Config validates async log queue capacity and journal defaults.
- Pooled transport reuses one local keep-alive connection.
- Journal state persists and reloads across restarts.
- Async file logging drains and redacts with the configured queue capacity.
- Shared rate limits coordinate across runtime scopes.
- Credential redaction covers additional secret keys.
- Private storage files use owner-only permissions where supported.

## Focused live verification

Focused live verification was completed in the previously authorized test category `testinglive` with the dedicated test application/token. The controlled v0.14.0/v0.15.0 comparison used temporary instrumented builds outside the repositories; the repository SDK and bot source were not modified for instrumentation.

- **Gateway stability and controlled RESUME:** 120 s sessions for both versions showed `connections=1 ready=1 acks=3 interrupted=false resume_sent=0 resumed=0 close=close_requested completion=stopped` with no unexpected reconnects. Controlled RESUME passed for both: v0.14.0 `connections=2 ready=1 acks=4 interrupted=true resume_sent=1 resumed=1 recovery_acks=2 completion=completed`; v0.15.0 `connections=2 ready=1 acks=5 interrupted=true resume_sent=1 resumed=1 recovery_acks=3 completion=completed`.
- **HTTP connection pooling:** v0.15.0 REST probe (`http.Client.Reactor` + `HttpPoolMetrics.Reactor`) reported `available=true dials=1 reuses=10 idle=1 active=0` on each of 3 alternating runs; v0.14.0 (`ClientFetch`) exposes no pool counters. REST latency (10 `GET /users/@me` after one warm-up, 3 alternating pairs plus a pre-guided pair): v0.14.0 n=40 median 276.5 ms, p95 331 ms; v0.15.0 n=40 median 194.5 ms, p95 254 ms. Measured median REST latency reduction: **29.7%** (276.5 ms to 194.5 ms). The sample is small and the difference is consistent with connection reuse, not a statistically reliable p95 improvement claim; the 500 ms p95 target is not claimed achieved.
- **Actual interaction acknowledgement latency:** v0.15.0 guided session n=12 (7 slash, 3 button, 1 select, 1 modal). Receipt-to-ack: min 214.3 ms, median 323.6 ms, p95 546 ms, max 546 ms. Queue wait: min 0.02 ms, median 0.415 ms, p95 6.36 ms, max 6.36 ms. HTTP duration: min 213.5 ms, median 316.3 ms, p95 533 ms, max 533 ms. The v0.14.0 guided interaction sequence was skipped, so no v0.14.0 real-interaction latency sample was collected. The sample is small; p95 is near the sample maximum and is not statistically reliable.
- **Journal persistence and restart recovery:** v0.15.0 probe wrote config/ticket/audit state, restarted and hydrated entries=4, bytes=1666, recovered=true, journal_records=19; config and ticket workflow survived restart. After the live guided session, hydrate reported entries=5, bytes=2695, recovered=false, journal_records=22 with snapshot, journal and manifest files present. v0.14.0 `StateBackend.File` comparison hydrated entries=4, bytes=1666, version=1.
- **Asynchronous logging:** v0.15.0 probe reported `log_written=5 log_dropped=0 log_queued=1 log_capacity=64` and flush written=6. The first 1000-record/capacity-8 offline load reported `written=27 dropped=0`; investigation found a real counter-loss defect (the worker published a stale local snapshot over concurrent `emit` drops). After the fix, the same load reported `attempted=1000 filtered=0 enqueued=35 written=35 dropped=965 failed=0`, with `queued=0` and `in_flight=0` after shutdown; redaction true, secret false. Live guided logs contained ticket open/close records with token hits 0. v0.14.0 `Log.File` probe reported `log_written=6 log_dropped=0`, flush written=6.
- **Shared rate limits and unfinished work:** 120 s sessions reported `rate_limited=0 queue_saturated=0 unfinished_jobs=0 unfinished_acks=0 unfinished_effect_jobs=0 unfinished_background_jobs=0` for both versions. Offline simulated load with 8 concurrent tasks sharing `RateLimits.Shared` granted exactly 1 task and reported `wait_ms=65000`. No Discord rate limit was deliberately triggered.
- **Representative workflows and cleanup:** v0.14.0 and v0.15.0 probes produced expected replies for config commands, `/panel`, `/about`, `/runtime-status`, panel refresh/select, feedback modal open/submit, ticket open, ownership denial, ticket close, warnings and audit. The live v0.15.0 guided session verified `/runtime-status`, `/panel`, Refresh, topic select, Feedback modal open/submit, Close, `/about`, `/config-show`, `/ticket-open`, `/ticket-close` and `/audit`; the ticket channel was created and closed. All 3 temporary test channels and 18 test-created commands were deleted; the pre-existing channel and 14 pre-existing commands were preserved with unchanged IDs; token hits in evidence were 0.

## Post-verification gap resolution

- **Async logging accounting:** the 1000-record probe exposed a real defect in `Log.AsyncFile`: the worker and drain helper published a stale local metrics snapshot over shared counters, erasing concurrent `emit` drops. The fix adds `LogControl.attempted()`, `filtered()`, `enqueued()`, `in_flight()`, `rejected()` and `failed()`, separates pre-enqueue drops from post-enqueue failures, and merges per-record deltas into shared state. General identity: `attempted == filtered + written + rejected + failed + queued + in_flight`; `dropped == rejected + failed`; `enqueued == written + failed + queued + in_flight`. Queue overload increments `rejected`/`dropped` without blocking or setting `last_error`. Regression tests cover concurrent drops with a running worker, filtered records, write failures and shutdown draining. The corrected load accounts for all 1000 records (`attempted=1000`, `filtered=0`, `enqueued=35`, `written=35`, `rejected=965`, `dropped=965`, `failed=0`, `queued=0`, `in_flight=0` after shutdown).
- **Guided Ctrl-C diagnostics:** the guided build used a temporary `BOT_LIVE_STOP_AFTER_MS` timer fork that `run_live` joined unconditionally; Ctrl-C stopped the Gateway loop but the process waited for the timer/monitor before printing diagnostics, and a second Ctrl-C terminated it early. The repository bot has no such timer/monitor; a focused repository-bot Ctrl-C test printed `run:`/`run_diagnostics`. `signal_watch_loop` now keeps the watcher open until done and ignores repeated signals during graceful shutdown. Focused tests verify the watcher behavior, cooperative stop with unfinished-work reporting, and async log flushing on shutdown.

## Security review

M6 reviewed credential isolation, redaction, storage file permissions and failure handling:

- The bot token remains environment-only and is not written to files or logs by the SDK; interaction tokens remain in memory.
- `LogRecord.redacted()` now also redacts field keys containing `passphrase`, `certificate`, `private`, `mnemonic`, `recovery`, `verifier`, `assertion`, and exact keys `pin`, `otp`, `totp`, `jwt`, `nonce`, `csrf`, `xsrf`, `seed` and `pkce`. Caller-provided `message` text remains unsanitized.
- On POSIX, private state, journal, manifest, backup and log files are tightened to `0600`; permission failures fail closed (`permission failed`) instead of continuing with a world-readable file. Windows has no POSIX mode bits and the helpers are no-ops there.
- Application permissions are parsed separately from member permissions and fail closed on missing, malformed, negative or overflowing bitfields. Administrator in `app_permissions` implies every application permission.
- No audited TLS/crypto, HTTP interaction signature verification, OAuth2 command permissions or voice/DAVE support is claimed.

## Sharding and coordination boundaries

- The supervisor accepts at most **64 shards** (`ShardSupervisorConfig.max_shards` 1..=64); discovery rejects counts outside that bound and explicit counts below Discord's recommendation.
- Background scheduling and background workers run **only on shard zero**; reminders and scheduled tasks remain shard-zero-only, preventing duplicated scheduled jobs and repeated side effects inside one process.
- All coordination is **single-process only**. Separate processes have independent IDENTIFY gates, rate-limit books, presence pacing and scheduler state. There is no cross-process lock, leader election, shared IDENTIFY budget or exactly-once scheduled-job guarantee. Persistent scheduler state may duplicate jobs across processes. Manual shard processes must coordinate IDENTIFY externally.

## Performance

The 51 benchmarks are preserved. Raw final M6 candidate results: [`docs/performance-baseline-0.15.0-m6-candidate.json`](performance-baseline-0.15.0-m6-candidate.json). Final M6 candidate medians versus the M5 candidate: median delta **+6.10%** (17 faster, 34 slower), allocations unchanged on all 51 benchmarks. M6 changes are on application-permission parsing/checks, credential redaction, private file permission helpers, async logging accounting and the standalone bot composition; the existing benchmark paths were not rewritten. No performance improvement is claimed.

## Release artifacts

Prepared locally in the release-candidate directory (not published):

- `discord-blood-0.15.0-preview-source.tar.gz` - source tree (no binaries, credentials or local stores).
- `discord-blood-0.15.0-preview-source.zip` - source tree in zip form.
- `discord-blood-0.15.0-preview-windows-x86_64.zip` - Windows x86-64 binaries (`bdiscord.exe`, `showcase.exe`), source workspace, docs, examples, licenses and `PACKAGE-README.txt`.
- `SHA256SUMS` / `SHA256SUMS.txt` - SHA-256 checksums for the archives.

Verify checksums from the directory containing `SHA256SUMS`:

- PowerShell: `Get-FileHash <file> -Algorithm SHA256`
- Linux/macOS: `sha256sum -c SHA256SUMS`

## Known limitations

- **Live verification limits:** the measured median REST latency reduction is 29.7% (v0.14.0 median 276.5 ms vs v0.15.0 median 194.5 ms, n=40 each); the 500 ms p95 target is not claimed achieved. The v0.15.0 guided interaction sample is small (n=12), the v0.14.0 guided interaction sequence was skipped, and p95 is not statistically reliable. Linux offline verification was not possible in this environment; live Linux networking remains unverified. GitHub Actions remains blocked by the existing billing restriction.
- **TLS/crypto:** Blood's `pkg/tls` is unaudited. Use an isolated development application and guild; do not use production credentials or administrator grants.
- **No HTTP interaction signature verification, OAuth2 command permissions or voice/DAVE support** is claimed.
- **Private file modes:** POSIX `0600` tightening is a no-op on Windows; no cross-process state or log lock is provided.
- **Durable state:** `StateBackend.File` is single-file, single-owner; `StateBackend.Journal` uses advisory per-operation locking and does not provide a lifetime lock or cross-process ownership guarantee. No SQL backend is implemented or claimed.
- **Background jobs:** optional persistence stores job specs/schedule state only; crash recovery may skip or repeat an occurrence and **exactly-once execution is not claimed**. Cancellation is cooperative; forced termination is not supported.
- **Logging:** `Log.File` writes synchronously and must not be used on Gateway/acknowledgement paths; use `Log.AsyncFile` with a forked worker and shutdown/join. `flush()`/`shutdown()` are explicit barriers and must not be called from Gateway/acknowledgement paths. Caller-provided `message` text is not automatically sanitized.
- **Sharding:** the 64-shard bound, shard-zero-only scheduling and single-process-only coordination limitations apply; cross-process coordination is not provided.
- **Immediate acknowledgement:** a modal cannot be opened after a deferred acknowledgement; use `AckStrategy.Immediate` only for fast reply/modal handlers. `HandlerRuntime.Live` blocks mutating REST methods during immediate handler execution before callback confirmation, but durable `StateBackend` writes and direct `http.Client` calls made outside `HandlerRuntime` are not gated.
- **Not included:** no billing changes, unrelated Dependabot merges, audited TLS/crypto, HTTP signature verification, OAuth2 command permissions or voice/DAVE support; no destructive moderation or deliberate rate-limit testing was performed.
