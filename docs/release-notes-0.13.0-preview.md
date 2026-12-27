# Discord Blood v0.13.0-preview — Developer Experience & Reliability

Discord Blood is a universal Discord SDK and bot CLI written entirely in Blood. Version 0.13.0-preview is an additive developer-experience and reliability release on top of `v0.12.1-preview`.

> **Status:** published as a GitHub pre-release (`v0.13.0-preview`). Windows x86-64 offline and live verification passed, with one documented performance shortfall: the 718 ms p95 callback request-start latency missed the original 500 ms target. Live Linux networking remains unverified; GitHub Actions remains blocked by the billing restriction. Live voice/DAVE remains unsupported/unverified. TLS/crypto remain unaudited.

## Highlights

- **Lifecycle and configuration:** structured multi-issue config validation (`ClientConfig.check`, `Client.check`, `Client.try_new`), lifecycle hooks, cooperative `RunControl`, graceful stop, and unfinished-work accounting.
- **Typed contexts and bounded state:** `CommandContext`, `EventContext`, typed option accessors, structured `CommandError`, and a fixed-size lock-protected `StateStore` (32 entries, 32-byte keys, 128-byte values; in-memory only).
- **Modules and middleware:** composable `Check`s, `Middleware`, route `CommandPolicy`, module load/unload hooks, and cooldown introspection/reset.
- **Component routing:** parameterized persistent `ComponentRoute` patterns with server-side ownership, permission and check enforcement. Custom-id parameters are routing data only.
- **Acknowledgement-first deferred plans:** bounded `DeferredPlan` (edit/delete original, follow-ups, REST actions) applied only after a successful callback. No duplicate acknowledgement; no interaction token in the plan.
- **Scheduled tasks:** bounded declarative `TaskSpec` scheduler (32 tasks/client, 8 REST actions/task), non-blocking `try_send`, drift skipping, optional bounded catch-up, timeout/saturation/cancellation metrics, and cooperative shutdown.
- **Structured logging and diagnostics:** `LogLevel`, `LogRecord`, `Logger`, `Client.on_log`, `Client.log`, `Client.describe`, `Diagnostics`, and task/unfinished counters in `RunReport.diagnostics_json`. Credential-like field keys are redacted; caller-provided message text is **not** automatically sanitized.
- **Documentation and examples:** installation, quickstart, API reference, migration guide, compatibility notes, performance baseline, live verification checklist, and a small offline `examples/dx-tour` SDK example.

## Compatibility

- All 441 v0.12.1 baseline tests remain present; the final suite is **492/492** passing.
- Public API changes are additive. New public struct fields have defaults; existing `Client.new`, `ClientConfig.validate`, `Client.start`, `CommandModule.command`, `Reply` literals, `CommandFailure` literals and `RunReport` literals remain source-compatible.
- Blood 0.0.24 is required.
- No reference bot, no voice/DAVE, no OAuth2 command permissions, no HTTP interaction signature verification, and no upstream `std`/`pkg` changes.

## Live verification (Windows x86-64, Blood 0.0.24)

Authorized 60-minute soak against the `v0.13.0-preview` candidate using the previously authorized test category. The rotated token was read from a restricted local file and was not printed.

### Gateway

- 60 uninterrupted minutes: `connections=1 ready=1 acks=87 interrupted=false resume_sent=0 resumed=0 close=close_requested completion=stopped`.
- No unexpected reconnections; 87 heartbeat acknowledgements.
- Separate controlled RESUME diagnostic: `connections=2 ready=1 acks=6 interrupted=true resume_sent=1 resumed=1 recovery_acks=4 close=close_requested completion=completed` — PASS.

### Interactions and deferred plans

- Real slash command, button, select menu, modal open and modal submission were performed manually in the temporary channel.
- Deferred plan edits and action messages were observed: `Verified note=hello mw=1 count=1`, `Deferred action: hello`, `Verified note=cooldown1 mw=2 count=2`, `Deferred action: cooldown1`.
- The second invocation within 5 seconds showed the private cooldown message; no deferred action was posted for it.
- Automated delivery counters: `acknowledgements_succeeded=10`, `acknowledgements_failed=0`, `deliveries_succeeded=64`, `deliveries_failed=0`, `rate_limited=0`, `queue_saturated=0`, `expired_jobs=0`, `duplicate_interactions=0`, `unfinished_jobs=0`, `unfinished_acks=0`.

### Scheduled tasks

- `due=60 enqueued=60 skipped=0 saturated=0 cancelled=1 finished=0 timed_out=0`.
- The cancelled task was registered and cancelled before the run; `RunControl` stopped scheduling at shutdown. Live mid-run per-task cancellation is not supported.

### Memory

- 120 RSS samples every 30 seconds: first 11.80 MiB, maximum 12.27 MiB, at 10 minutes 12.25 MiB, final 11.00 MiB; growth from 10 to 60 minutes **−1.25 MiB**. No monotonic growth observed.

### Interaction latency — target missed

- **Measured callback request-start latency:** min 666 ms, median 690 ms, **p95 718 ms**, max 718 ms across 10 callback requests.
- **The 718 ms p95 missed the original 500 ms target by 218 ms.**
- This measurement is **interaction snowflake creation → callback request start** (`http.Client.open` start), using OS boot time plus the monotonic clock. It is **not** Discord-confirmed acknowledgement latency.
- The separate `http.Client.open` duration was 399–532 ms (request start to response headers), a post-start phase; total to response headers was approximately 1065–1205 ms.
- Existing logs do not timestamp interaction receipt, so the pre-open split between Discord Gateway delivery, SDK dispatch/handler, acknowledgement queue/worker scheduling and HTTP client setup cannot be isolated without new instrumentation. No rate-limit suppression, queue saturation, expiry or duplicate interactions occurred. No production code change or broad optimization rewrite was made for this release.

### Cleanup and credential safety

- Temporary channel and `/bloodverify` command deleted; cleanup checks passed.
- Token hits in live logs: 0. Token was not printed.

## Verification summary

| Check | Result |
| --- | --- |
| `blood check apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: check` |
| `blood lint apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: 0 lint findings` |
| `blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello` | `picked=492 executed=492 passed=492 failed=0 skipped=0 refused=0` |
| `blood bench apps/bdiscord-bench --samples 10 --min-ms 200 --json` | 35 benchmarks; raw results in `docs/performance-baseline-0.13.0-m6.json` |
| CLI build | `ok`; `bdiscord 0.13.0` |
| Showcase build | `ok`; `showcase --demo` exit 0 |
| Fresh consumer from public tag | 6 verified dependencies; check ok; lint 0 findings; tests 4/4; build ok; run without token exits 2 |
| `examples/dx-tour` | check ok; lint 0 findings; build ok; offline run exit 0 |
| Existing examples | `minimal-bot`, `feature-tour`, `management-tour` check/build ok; offline exits 2/0/0 |
| Source and Windows archives | fresh extraction verified; SHA-256 checksums verified |

## Known limitations

- **Latency target missed:** p95 callback request-start latency was 718 ms versus the 500 ms target. This is documented above; no optimization rewrite was attempted.
- **No arbitrary background callbacks or forced termination.** Blood 0.0.24 function pointers are not `Shareable`/`Portable`; scheduled work is declarative `TaskSpec` REST actions and cancellation is cooperative.
- **No live mid-run per-task cancellation.** Cancellation is available before a run and via `RunControl` shutdown.
- **Component ownership binding was not live-tested.** Live component routes used `Check.guild_only()`; `owner_param`/permission/check enforcement is covered by offline tests.
- **Structured log sink output was not part of the live soak.** Redaction/logging behavior is covered by offline tests.
- **Bounded state:** `StateStore` is fixed-size in-memory (32 entries, 32-byte keys, 128-byte values); durable persistence is application-owned.
- **Deferred work is declarative:** `DeferredPlan` is bounded to 8 REST actions and 25 follow-ups; no arbitrary function-pointer callback.
- **Dispatch locking:** bounded try-lock returns a busy reply on contention; slow handlers should use `Reply.defer_plan`.
- **Logging scope:** Gateway lifecycle and command rejections use the structured sink; worker delivery diagnostics remain bounded counters/stderr. Caller-provided log messages are not auto-sanitized.
- **No live Linux networking verification.** Independent Linux review previously confirmed tests, lint, builds, benchmarks and authenticated REST HTTP 200, but native live networking failed DNS resolution.
- **GitHub Actions remains blocked by the billing restriction.** Workflows were not modified and billing settings were not changed.
- **No voice/DAVE, OAuth2 command permissions, HTTP interaction signature verification, or TLS/crypto audit.**
- **No standalone reference bot and no v0.14.0 work.**
