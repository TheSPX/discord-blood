# Discord Blood v0.14.0-preview — Effectful Runtime, Durable State and Background Jobs

> **Status:** published as the `v0.14.0-preview` GitHub pre-release on top of `v0.13.2-preview`. Focused offline and guided live verification completed on Windows x86-64 with Blood 0.0.25. Linux and GitHub Actions remain unverified because the existing GitHub Actions billing restriction is unresolved. See [Verification](#verification), [Final guided live verification](#final-guided-live-verification) and [Known limitations](#known-limitations).

Discord Blood is a Discord SDK and bot CLI written entirely in Blood. Version 0.14.0-preview is an additive release on top of `v0.13.2-preview` that adds safe command synchronization, shared rate limits, effectful logging, durable state, effectful handlers, background jobs and effectful event routing. Existing pure handler APIs, `StateStore`, `Rest` and all prior public APIs remain available. Blood 0.0.25 is required.

## Highlights

- **M1 — Safe command sync and typed context menus:** `SyncMode` (`Replace`, `CreateOnly`, `PlanOnly`), collision reports, `Client.sync_guild_mode`/`sync_global_mode`/`plan_guild`/`plan_global`, interaction-scope diagnostics and typed context menus with policy/cooldown support.
- **M2 — Shared rate limits:** `RateLimits` service with separate bot/interaction/webhook books, `RateLimits.Local`/`RateLimits.Shared`, shared REST/sync/plan/run variants and identifier-free diagnostics. Locks are never held across HTTP.
- **M3 — Effectful structured logging:** `Log.File(LogFileConfig)` and `Log.Stdio(min_level)` with bounded JSON Lines rotation, credential-field redaction and `LogControl`. `Log.File` is synchronous and must not be called from Gateway heartbeat/acknowledgement paths.
- **M4 — Durable state:** `StateBackend` service with `StateBackend.Memory` and `StateBackend.File`, explicit startup `hydrate(now_ms)`, configurable bounds, versioned atomic file writes and fail-closed corruption/version/size handling. The file backend is single-file, single-owner; no SQL backend or cross-process lock is claimed.
- **M5 — Effectful handlers:** `AppHandlers` router, `HandlerRuntime`/`HandlerRuntime.Live(token, config)`, `RuntimeConfig`, confirmed `RestResult` outcomes, `AckStrategy`, `EffectMetrics`, bounded effect workers, deferred acknowledgement gating, cooldown safety on ambiguous REST outcomes and effectful run entry points including `*_with_transport` variants.
- **M6 — Background jobs:** `BackgroundJobSpec`, `BackgroundJobInvocation`, `BackgroundJobOutcome`, `BackgroundJobResult`, `BackgroundJobInfo`, `BackgroundJobMetrics`, `BackgroundScheduler` (`Local`, `Persistent`, `Noop`) and `AppHandlers.job`. Jobs use dedicated bounded workers, coalesce missed intervals, enforce `max_runs`/deadlines, cancel cooperatively and never retry ambiguous/failed/timed-out outcomes automatically. Optional persistence is bounded and not exactly-once.
- **M7 — Effectful events and immediate-ack safety:** `ClientConfig.effectful_events`/`Client.effectful_events` (default `false`) opt into routing non-interaction events to `AppHandlers.event` in effectful runs; `READY`/`RESUMED` are not dispatched. `HandlerRuntime` gained additive default ops `begin_immediate`/`end_immediate`/`immediate_active`; `HandlerRuntime.Live` blocks mutating REST methods during `AckStrategy.Immediate` handler execution before callback confirmation with `RestOutcome.NotSent` and `error: "ack_pending"`.

## Standalone bot migration

The separate `blood-guild-bot` project (kept outside the SDK repository) migrated to the 0.14.0-preview candidate and verifies these representative workflows offline with deterministic stub transports and native Blood tests:

1. **Persistent guild configuration and runtime-configurable welcome messages** through `StateBackend` and effectful `GUILD_MEMBER_ADD` handling; changing the welcome channel/template takes effect without recompilation and survives restart.
2. **Durable moderation warnings and audit history** stored in bounded JSON documents and verified across restart.
3. **Permission- and hierarchy-checked moderation** (`/warn`, `/kick`, `/ban`) with actor/bot role hierarchy checks, confirmed REST results, partial-failure handling and ambiguous-outcome recording without automatic retry.
4. **Dynamic support tickets** (`/ticket-open`, `/ticket-close`, `/ticket-recover`) with atomic duplicate prevention, ownership checks, confirmed channel creation/deletion, ambiguous-creation recovery and restart recovery.
5. **Conditional background tasks** (`announcement`, `ticket_reconcile`, `maintenance`) with cooperative cancellation and no automatic retry of ambiguous outcomes.
6. **Persistent structured logging and shared rate limits** using `Log.File` and `RateLimits.Shared` across preflight and runtime.

The bot preserves its 49 original tests and adds 14 M7 tests (63 total). See the bot repository's `docs/VERIFICATION.md` and `docs/LIMITATIONS.md`.

## Verification

| Check | Result |
| --- | --- |
| `blood check apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: check` |
| `blood lint apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: 0 lint findings` |
| `blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello` | `picked=578 executed=578 passed=578 failed=0 skipped=0 refused=0` (576 M6 tests preserved + 2 new M7 tests; full suite run 3 times) |
| CLI and showcase builds | ok (`bdiscord 0.14.0`, `showcase`) |
| Benchmarks | 44 preserved: 35 original + 6 effectful + 3 scheduler; raw results in `docs/performance-baseline-0.14.0-m7*.json` |
| Standalone bot | `blood check` ok; `blood lint` 0 findings; `63/63` native tests (49 original preserved + 14 new; run 3 times); build ok |
| Independent consumer | `blood pkg add` from local tagged repo: 6 verified dependencies; `blood check` ok; `blood lint` 0 findings; `7/7` tests (4 dependency + 3 consumer: effectful handler/state/REST/restart, background job, effectful event + immediate guard); build ok; run exit 0 |
| Source and Windows archives | fresh extraction verified; source archive check ok, lint 0 findings, `578/578` tests, both builds; Windows archive `bdiscord 0.14.0` and `showcase --demo` exit 0; SHA-256 checksums verified |

### M7 SDK tests

- Effectful event routing handles `GUILD_MEMBER_ADD` through `AppHandlers.event` and delivers the returned message to the configured channel.
- Immediate acknowledgement blocks mutating REST requests before callback confirmation (`NotSent`/`ack_pending`) while the callback still completes.

### M7 standalone bot tests

- Runtime config accepts a non-compiled welcome target and validates runtime paths.
- Runtime welcome configuration persists across restart and renders without recompilation.
- Durable warnings and audit history survive restart.
- Moderation checks permission, hierarchy, confirmed success, partial failure and ambiguous REST outcomes.
- Tickets prevent duplicates, enforce ownership, close, recover across restart, handle partial failure and ambiguous creation, and release unfound reservations.
- Ticket reconcile background job recovers pending tickets and skips when none.
- Conditional background jobs skip disabled, send confirmed, record ambiguous without retry, and cancel cooperatively before and during execution.
- Persistent structured logging redacts credentials and survives restart.
- Shared rate limits suppress runtime REST after a preflight 429.
- Effectful runtime welcome event uses persisted config and structured logging.
- Effectful immediate acknowledgement opens a modal without protected mutations.
- Effectful failed deferred acknowledgement blocks moderation mutation.
- Effectful concurrent ticket requests create one channel and reject the duplicate.
- Effectful background announcement job runs conditionally through `AppHandlers.job`.

## Final guided live verification

A final 10-15 minute guided Gateway and real-user interaction session was run on Windows x86-64 with Blood 0.0.25 against the dedicated test application and the previously authorized test category. The standalone `blood-guild-bot` repository remains private and separate from the SDK repository. No production credentials, roles, permissions, existing channels or existing commands were modified.

- **Interactions verified:** `/runtime-status` using the effectful handler, `/panel`, Refresh button, Welcome topic select, Feedback button, feedback modal open/submit, Close button, `/ticket-open`, duplicate `/ticket-open` rejection, and `/ticket-close` with the optional `channel` option.
- **Deferred response with confirmed REST:** `/ticket-open` deferred acknowledgement, created the ticket channel through confirmed REST, and edited the original response with the created channel; duplicate open was rejected; `/ticket-close` deleted the ticket channel.
- **Ticket channel scope finding:** invoking `/ticket-close` inside the ticket channel was filtered by `ClientConfig.interaction_scope` (configured interaction channel only), so no interaction reached the bot. The intended flow is to run `/ticket-close` in the configured interaction channel and select the ticket channel in the `channel` option; that flow passed.
- **Initial modal follow-up failure and fix:** the first feedback modal submission was acknowledged (deferred type 5), but the follow-up edit failed because a modal submit's webhook `@original` points at the panel message and the ephemeral edit was rejected (HTTP 400). The standalone bot fixed this in commit `7451f06` by sending the feedback acknowledgement as an ephemeral follow-up instead of editing the panel message. The retest passed and the user confirmed the "Feedback received locally..." ephemeral message appeared.
- **Acknowledgement latency:** 18 interactions across the guided sessions were received and acknowledged with `ack_failed=0` and `ack_expired=0`. **Measured bot-side receipt-to-callback latency** (Gateway receipt to callback accepted): min 305 ms, median 420 ms, p95 941 ms, max 941 ms. **Estimated end-to-end latency** (interaction snowflake creation to callback accepted, using a measured monotonic-to-wall-clock offset): min 154 ms, median 298 ms, p95 804 ms, max 804 ms. The measured and estimated figures are distinct; the end-to-end figure is an estimate, not a direct client-side measurement.
- **No expired interactions:** `expired_jobs=0`, `ack_expired=0`, `ack_failed=0`; no interaction was dropped or expired. Final guided session diagnostics: `acknowledgements_succeeded=4`, `acknowledgements_failed=0`, `deliveries_succeeded=3`, `deliveries_failed=0`, `expired_jobs=0`, `ack_deferred=3`, `ack_immediate=1`, `ack_failed=0`, `unfinished_jobs=0`, `unfinished_acks=0`, `unfinished_effect_jobs=0`, `unfinished_background_jobs=0`; Gateway `connections=1 ready=1 acks=14 interrupted=false resume_sent=0 resumed=0 close=close_requested completion=stopped`.
- **Cleanup:** temporary test messages, channels and 18 test commands were deleted; the pre-existing channel and 14 pre-existing commands remained; no test processes remained; token hits in evidence were 0 and interaction tokens were redacted from evidence logs.
- **Verification preservation:** all 578 SDK tests, 63 standalone bot tests and 44 benchmarks remain preserved.

## Performance

The 44 benchmarks are preserved. Raw M7 runs: [`docs/performance-baseline-0.14.0-m7.json`](performance-baseline-0.14.0-m7.json), [`docs/performance-baseline-0.14.0-m7-effect.json`](performance-baseline-0.14.0-m7-effect.json), [`docs/performance-baseline-0.14.0-m7-scheduler.json`](performance-baseline-0.14.0-m7-scheduler.json). M7 changes are additive branches in the effect runtime and do not claim a performance improvement; run-to-run variance remains visible.

## Known limitations

- **Immediate acknowledgement:** a modal cannot be opened after a deferred acknowledgement; use `AckStrategy.Immediate` only for fast reply/modal handlers. `HandlerRuntime.Live` blocks mutating REST methods during immediate handler execution before callback confirmation, but durable `StateBackend` writes and direct `http.Client` calls made outside `HandlerRuntime` are not gated. Use deferred acknowledgement for mutations.
- **Modal follow-up behavior:** a modal submit's webhook `@original` points at the message that opened the modal; the standalone bot sends feedback as an ephemeral follow-up rather than editing the panel message. This is a standalone-bot behavior, not an SDK API change.
- **Interaction scope:** `ClientConfig.interaction_scope` limits commands/components to the configured interaction channel. Commands invoked in other channels (including ticket channels) are filtered before dispatch; use the configured interaction channel and the `channel` option for `/ticket-close`.
- **Effectful event routing:** opt-in; when enabled, all non-interaction events are routed to `AppHandlers.event` and pure event routes are bypassed. `READY`/`RESUMED` are not dispatched. Handlers that need confirmed REST results should call `HandlerRuntime.request` directly.
- **Durable state:** `StateBackend.File` is single-file, single-owner with no cross-process lock; concurrent processes can overwrite each other's updates even though each write is atomic. No SQL backend is implemented or claimed. Bounds apply to entries, keys, values and total serialized size.
- **Background jobs:** optional persistence stores job specs/schedule state only; crash recovery may skip or repeat an occurrence and **exactly-once execution is not claimed**. Cancellation is cooperative; forced termination is not supported. No automatic retry of ambiguous/failed/timed-out outcomes.
- **Logging:** `Log.File` writes synchronously and must not be called from Gateway heartbeat/acknowledgement paths. Caller-provided message text is not automatically sanitized; credential-like field keys are redacted.
- **Live verification scope:** the final guided session verified Gateway stability, real-user interactions, deferred responses, tickets, panels, buttons, selects and modals on Windows x86-64. Destructive moderation (kick/ban) was not performed live; stub tests cover it. A successful live warning against a real member was not performed; warning persistence/audit used test data and restart, and permission/hierarchy denials were verified live without mutation.
- **CI and platform limitations:** GitHub Actions jobs fail immediately with no steps because the existing billing restriction is unresolved; local Windows verification passed. Live Linux networking remains unverified. TLS/crypto remain unaudited. No HTTP interaction signature verification, OAuth2 command permissions or voice/DAVE support is claimed.
- **Not included:** no SQL backend, cross-process state lock or v0.15.0 work.
