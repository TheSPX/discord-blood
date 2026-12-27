# Discord Blood v0.14.0-preview — Effectful Runtime, Durable State and Background Jobs

> **Status:** offline release candidate. Not published, not merged, no authenticated Discord operations and no live verification. See [Verification](#verification) and [Known limitations](#known-limitations).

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

## Performance

The 44 benchmarks are preserved. Raw M7 runs: [`docs/performance-baseline-0.14.0-m7.json`](performance-baseline-0.14.0-m7.json), [`docs/performance-baseline-0.14.0-m7-effect.json`](performance-baseline-0.14.0-m7-effect.json), [`docs/performance-baseline-0.14.0-m7-scheduler.json`](performance-baseline-0.14.0-m7-scheduler.json). M7 changes are additive branches in the effect runtime and do not claim a performance improvement; run-to-run variance remains visible.

## Known limitations

- **Immediate acknowledgement:** a modal cannot be opened after a deferred acknowledgement; use `AckStrategy.Immediate` only for fast reply/modal handlers. `HandlerRuntime.Live` blocks mutating REST methods during immediate handler execution before callback confirmation, but durable `StateBackend` writes and direct `http.Client` calls made outside `HandlerRuntime` are not gated. Use deferred acknowledgement for mutations.
- **Effectful event routing:** opt-in; when enabled, all non-interaction events are routed to `AppHandlers.event` and pure event routes are bypassed. `READY`/`RESUMED` are not dispatched. Handlers that need confirmed REST results should call `HandlerRuntime.request` directly.
- **Durable state:** `StateBackend.File` is single-file, single-owner with no cross-process lock; concurrent processes can overwrite each other's updates even though each write is atomic. No SQL backend is implemented or claimed. Bounds apply to entries, keys, values and total serialized size.
- **Background jobs:** optional persistence stores job specs/schedule state only; crash recovery may skip or repeat an occurrence and **exactly-once execution is not claimed**. Cancellation is cooperative; forced termination is not supported. No automatic retry of ambiguous/failed/timed-out outcomes.
- **Logging:** `Log.File` writes synchronously and must not be called from Gateway heartbeat/acknowledgement paths. Caller-provided message text is not automatically sanitized; credential-like field keys are redacted.
- **No live verification:** authenticated Discord operations, live Gateway sessions, live permission/hierarchy checks and live ticket channel creation were not exercised. TLS/crypto remain unaudited. Linux networking and GitHub Actions were not verified.
- **Not included:** no publication, merge, authenticated Discord operations, SQL backend, cross-process state lock or v0.15.0 work.
