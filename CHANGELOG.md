# Changelog

## 0.14.0-preview release candidate - Effectful Runtime, Durable State and Background Jobs

- **M1-M6:** see the milestone entries below for safe command sync/typed context menus, shared rate limits, effectful logging, durable `StateBackend`, effectful `AppHandlers`/`HandlerRuntime`, and `BackgroundScheduler`/background jobs.
- **M7 effectful event routing:** added additive `ClientConfig.effectful_events` and `Client.effectful_events` (default `false`). When enabled in an effectful run, non-interaction Gateway events are routed to `AppHandlers.event` on the bounded effect workers; `READY`/`RESUMED` are ingested but not dispatched. Event replies with a valid channel and message data are delivered to `/channels/<channel>/messages`; event jobs are counted in `RunReport.effect` without acknowledgement counters. Pure runs and effectful runs with the flag false keep the existing pure event dispatch path.
- **M7 immediate-ack mutation guard:** added additive default `HandlerRuntime` ops `begin_immediate`, `end_immediate` and `immediate_active`. While an `AckStrategy.Immediate` handler runs before its callback is confirmed, `HandlerRuntime.Live` refuses mutating REST methods (`POST`, `PATCH`, `PUT`, `DELETE`) with `RestOutcome.NotSent` and `error: "ack_pending"`; read-only methods remain allowed. Durable `StateBackend` writes and direct `http.Client` calls are not gated; use deferred acknowledgement for mutations.
- **Version bump:** package versions updated to `0.14.0` (`bdiscord`, `bdiscord_bench`, `bdiscord_cli`, `hello`) and `VERSION_TRIPLE` to `0.14.0`.
- **Standalone bot migration:** the separate `blood-guild-bot` project migrated to the 0.14.0-preview candidate and verifies durable guild config/runtime welcome, warnings/audit history, permission/hierarchy-checked moderation with confirmed REST results, dynamic tickets with duplicate prevention/ownership/close/restart recovery, conditional background jobs with cooperative cancellation, persistent redacted file logging and shared rate limits. The bot preserves its 49 original tests and adds 14 M7 tests (63 total).
- **Verification (M7):** `blood check` ok; `blood lint` 0 findings; **578/578** native SDK tests (576 M6 tests preserved + 2 new M7 tests; full suite run 3 times); CLI/showcase builds ok; 44 benchmarks preserved (35 original + 6 effectful + 3 scheduler); standalone bot `blood check` ok, `blood lint` 0 findings, **63/63** native tests (49 original preserved + 14 new; run 3 times), build ok; independent consumer from local tagged repo passed 6 verified dependencies, check, lint 0, 7/7 tests, build and run; source and Windows archives fresh-extraction verified with SHA-256 checksums. Details in `docs/release-notes-0.14.0-preview.md` and `docs/TESTING.md`.
- **Status:** offline release candidate. Not published, not merged, no authenticated Discord operations, no live verification and no v0.15.0 work.

## Unreleased Ã¢â‚¬â€ v0.14.0 M1 checkpoint

- **Safe command synchronization:** added `SyncMode` (`Replace`, `CreateOnly`, `PlanOnly`), `CommandCollision`, `SyncReport`, `Client.sync_guild_mode`, `Client.sync_global_mode`, `Client.plan_guild` and `Client.plan_global`. `Replace` preserves existing sync behaviour; `CreateOnly` creates only missing commands, reports `schema_diff`/`type_mismatch` collisions, distinguishes HTTP 201 (`created`) from HTTP 200 (`upserted`) and stops after a `concurrent_upsert` collision; `PlanOnly` is read-only. Existing `sync_guild`/`sync_global` and `CommandChanges` are unchanged.
- **Interaction-scope diagnostics:** added `RunReport.scope_filtered`, `DispatchState.scope_filtered` and `DeliveryCount` scope counters; included in `RunReport.diagnostics_json()` and preserved by `merge_worker_failure`.
- **Typed context menus:** added `ContextMenuContext`, `Client.context_menu_typed`, `CommandModule.context_menu_typed` and `CommandModule.context_menu_policy`. Checks, middleware and cooldowns run before typed context-menu handlers; legacy `context_menu` remains policy-free.
- **Effectful-router spike:** isolated Blood 0.0.25 workspace proved a single `AppHandlers` service router across independent packages, bounded workers with independent heartbeat/ack workers, policy-before-effect ordering, fail-closed atomic storage, redacted JSON Lines logging, and bounded job concurrency/cancellation/safe retry.
- **Verification (M1):** `blood check` ok; `blood lint` 0 findings; **520/520** native tests (507 baseline preserved + 13 new); 35 benchmarks with median delta -2.425% vs 0.13.2 baseline and unchanged allocations; CLI/showcase builds ok. No publication, no authenticated Discord operations, no upstream compiler changes.
- **M2 shared rate limits:** added public `RateLimits` service (`wait`, `observe`, `global_waiting`, `snapshot`, `adopt`), `RateLimitState` with separate `bot`/`interactions`/`webhooks` books, `RateLimits.Local` and injectable `RateLimits.Shared` layers, identifier-free `RateLimitState.diagnostics_json`, shared REST variants (`Rest.request_shared` and reason/multipart variants), shared sync/plan variants and `Client.run_report_controlled_shared`/`run_controlled_shared`. Existing `WorkerLimits`/`RunLimits`, `Rest.book`/`Rest.adopt` and all existing REST APIs keep their signatures and behaviour. Locks are never held across HTTP; keys are sanitized by `RateBook` and diagnostics contain counts only.
- **Verification (M2):** `blood check` ok; `blood lint` 0 findings; **528/528** native tests (520 preserved + 8 new); 35 benchmarks, median delta -0.21% vs 0.13.2 baseline (18 faster, 17 slower), allocations unchanged; CLI/showcase builds ok.
- **M3 structured logging:** added Blood-native effectful logging layers `Log.File(LogFileConfig)` and `Log.Stdio(min_level)` implementing `std.Log` plus `LogControl` (`flush`, `written`, `dropped`, `rotated`, `last_error`). `Log.File` writes bounded JSON Lines with configurable `max_bytes`/`max_files` rotation, credential-field redaction, synchronous serialized writes and fail-closed handling of invalid config, oversized records, malformed existing files and filesystem failures. `Log.Stdio` writes redacted JSON Lines to stderr. Added `LogRecord.emit()` and `Client.log_effectful(...)`; existing pure `Logger`/`LogRecord`/`Client.log`/`Client.on_log` APIs and default silent behaviour are preserved. Caller-provided message text remains unsanitized by contract; credential-like field keys are redacted.
- **Verification (M3):** `blood check` ok; `blood lint` 0 findings; **539/539** native tests (528 preserved + 11 new); 35 benchmarks, median delta -0.765% vs 0.13.2 baseline (22 faster, 13 slower), allocations unchanged; CLI/showcase builds ok. `bench_log_redacted_json` measured +9.28% (within the documented 10% tolerance); no improvement is claimed.
- **M4 durable state backend:** added `StateBackend` service (`hydrate`, `get`, `put`, `put_if_absent`, `take`, `increment`, `remove`, `prune`, `clear`, `len`, `bytes`, `flush`), `StateBackendConfig` with configurable entry/key/value/total serialized-size bounds and a 4 MiB default file target, `StateError`, `HydrationReport`, `StateBackend.Memory(config)` and `StateBackend.File(config)` layers. File storage is a versioned JSON document written with `std.sys.Fs.write_atomic`; explicit `hydrate(now_ms)` loads it at startup. Corrupt files, incompatible versions, oversized files and invalid config fail closed and are never overwritten; failed writes leave in-memory state unchanged. TTLs persist across restarts, `increment` saturates at `u64.MAX`, and `put_if_absent` is atomic. Existing `StateStore` and public APIs are unchanged. The file backend is single-file, single-owner with no cross-process lock; no SQL backend is implemented or claimed.
- **M5 integration concern recorded:** M3 `Log.File` writes synchronously and holds its layer mutex during file I/O; M5 must not call filesystem logging from Gateway heartbeat or acknowledgement paths. Route logs through a bounded worker or non-blocking sink.
- **Verification (M4):** `blood check` ok; `blood lint` 0 findings; **548/548** native tests (539 preserved + 9 new); 35 benchmarks, median delta -1.84% vs 0.13.2 baseline (23 faster, 12 slower), allocations unchanged; CLI/showcase builds ok.
- **M5 effectful router and runtime:** added `AppHandlers` service router (default ops for slash, context menu, component, modal, autocomplete and event), `HandlerRuntime` service with `HandlerRuntime.Live(token, config)`, validated `RuntimeConfig`, `RestOutcome`/`RestResult` with redacted `Show`, `HandlerMetrics`, `AckStrategy`/`effect_ack_strategy`, `EffectMetrics` on `RunReport.effect`, `RunReport.unfinished_effect_jobs`, and effectful run entry points including `run_report_controlled_effectful_with_transport` for injected `RateLimits`/`GatewayTransport`. Policy preparation runs permission, checks, guards, middleware, ownership and cooldown before protected operations; cooldowns are released on failure/timeout/cancel/saturation. Effectful workers are bounded (queue 1Ã¢â‚¬â€œ1024, workers 1Ã¢â‚¬â€œ4), duplicate interactions are rejected, autocomplete is never deferred, modal/component updates use type 6 only with a source message, and REST calls are single-attempt with confirmed success/failure/ambiguous/not-sent outcomes and no automatic retry of unsafe mutations. Existing pure handler APIs, `StateStore`, `Rest` and all prior public APIs are unchanged.
- **Verification (M5):** `blood check` ok; `blood lint` 0 findings; **562/562** native tests (548 preserved + 14 new M5 tests; full suite run 3 times); CLI/showcase builds ok. Existing 35 benchmarks: final 3-run set median +5.3% vs 0.13.2 baseline (6 faster, 28 slower), allocations unchanged; host load produced high run-to-run variance (an M4 worktree run on the same host gave median -6.6% vs M5), so no improvement is claimed. Separate effectful benchmarks: `bench_effect_ack_strategy` 2.72 ns, `bench_effect_prepare_allow` 57.50 ns, `bench_effect_prepare_deny` 156.28 ns, `bench_rest_result_show` 114.89 ns, `bench_state_backend_memory_get` 38.78 ns, `bench_state_backend_memory_put` 339.22 ns (median of 3 runs). Independent Blood consumer package passed 1/1 test, verifying config read, state persistence, deterministic stub REST, actual result inspection and restart recovery.
- **M5 edge hardening:** deferred effectful callbacks now gate handler execution on confirmed acknowledgement (`ack_failed`; failed/expired acks never run protected operations). Cooldowns are released on handler failure/timeout/cancel only when no REST attempt occurred, so ambiguous or partially successful REST outcomes keep the cooldown against repeated destructive work. Added `AckStrategy.Immediate` via `CommandPolicy { ack: AckStrategy.Immediate }` as the fast-response path for opening modals; documented that modals cannot be opened after a deferred acknowledgement. Autocomplete uses a dedicated bounded queue/worker so it stays responsive under interaction-worker saturation.
- **M6 effectful background jobs and scheduling:** added `BackgroundJobSpec`, `BackgroundJobInvocation`, `BackgroundJobOutcome`, `BackgroundJobResult`, `BackgroundJobInfo`, `BackgroundJobMetrics`, `BackgroundScheduler` service with `Local`, `Persistent` and `Noop` layers, and `AppHandlers.job`. Scheduler capacity is 32 jobs/32 results; ticks coalesce missed intervals (no catch-up bursts), enforce `max_runs` and deadlines, and never retry ambiguous/failed/timed-out outcomes automatically. Background jobs use a dedicated bounded queue and workers, separate from Gateway heartbeats, acknowledgements and interaction workers. `BackgroundScheduler.cancel` and `RunControl` stop cancel scheduled/running jobs cooperatively. Optional `BackgroundScheduler.Persistent` stores bounded job specs/schedule state through `StateBackend`; crash recovery may skip or repeat an occurrence and exactly-once is not claimed. Added `RunReport.background`/`unfinished_background_jobs` diagnostics and M6 run entry points; M5 entry points remain unchanged with `BackgroundScheduler.Noop`.
- **Verification (M6):** `blood check` ok; `blood lint` 0 findings; **576/576** native tests (566 preserved + 10 new M6 tests; full suite run 3 times); CLI/showcase builds ok. Alternating baseline/candidate benchmark investigation (3 pairs, baseline `5042f3a` vs candidate `693c517`): median delta **-0.60%** (18 faster, 17 slower), allocations unchanged; the earlier +5.3% M5 reading was not reproduced under comparable alternating host load. Separate 6 effectful benchmarks and 3 M6 scheduler benchmarks recorded below. Independent Blood consumer package passed 2/2 tests (M5 effectful handler + M6 background job).

## v0.13.2-preview Ã¢â‚¬â€ Blood 0.0.25 toolchain compatibility

- **Toolchain:** upgraded the workspace dependency lock to Blood 0.0.25 (`#02fef4fd`, store vintage `#e480e909`). `blood pkg update` updated six commits and two refs to the v0.0.25 release commit `427981f4d5a53da52eaa1f70b75170bd23c2de46`; all official package content hashes are unchanged. Blood 0.0.24 remains available for comparison.
- **Compatibility:** Blood 0.0.25 rejects the old v0.0.24 workspace lock before compilation; the lock update is required. The unchanged SDK source passes all 507 tests under Blood 0.0.25. No public API changes.
- **Unchanged limitations:** stored handlers still cannot carry `needs`/`fails`, function pointers remain non-`Portable`/non-`Shareable`, `StateStore` remains in-memory and no new concurrency primitives were added.
- **Verification:** `blood check` ok; `blood lint` 0 findings; **507/507** native tests passed; CLI and showcase builds ok (`bdiscord 0.13.2`); 12 offline CLI demonstrations matched Blood 0.0.24; fresh consumer from the published tag passed with 6 verified dependencies, 5/5 tests, build ok and run without token exiting 2; published source and Windows archives and SHA-256 checksums verified.
- **Performance:** 35 benchmarks recorded in `docs/PERFORMANCE.md` with raw results in `docs/performance-baseline-0.13.2-0.0.25.json`. Median delta vs Blood 0.0.24 was +0.02% (17 faster, 18 slower); allocations were unchanged and executable sizes were identical. The migration is treated as performance-neutral; no improvement is claimed.
- **Live verification:** focused live verification passed on Windows x86-64 with Blood 0.0.25: 5-minute Gateway stability PASS (`connections=1 ready=1 acks=7 interrupted=false resume_sent=0 resumed=0 close=close_requested completion=stopped`; delivery failures 0; `rate_limited=0`; unfinished 0/0); controlled RESUME PASS (`connections=2 ready=1 interrupted=true resume_sent=1 resumed=1 recovery_acks=2 close=close_requested completion=completed`); representative slash command, button, select menu and modal interactions each ran once with protected REST actions and no duplicates; cleanup complete; token hits 0. Unauthorized/permission-denial, autocomplete and module authorization checks were last live-verified for 0.13.1-preview.
- **Publication:** published as the `v0.13.2-preview` GitHub pre-release with source and Windows archives and SHA-256 checksums.
- **Not included:** no history rewrite, branch/release deletion, billing change, standalone bot change or v0.14.0 work.

## v0.13.1-preview Ã¢â‚¬â€ Security and repository quality hotfix

- **Component authorization:** module guards, module middleware and module failure handlers now apply to parameterized `ComponentRoute` handlers. `ComponentRoute` gained additive `guards`, `middleware` and `failure_handler` fields with defaults; direct routes keep their existing behavior.
- **Autocomplete authorization:** autocomplete now evaluates the parent slash command's `Check`s and middleware in addition to its permission and guards.
- **Multipart and audit reasons:** `Rest.create_sticker` rejects CR/LF and multipart-boundary injection in sticker name, description and tags, and sends `StickerCreate.reason` through the new additive `Rest.request_multipart_reason`.
- **Log redaction:** `LogRecord.redacted()` now also redacts credential-like keys containing `key`, `session`, `bearer`, `signature`, `webhook`, `oauth`, `passwd`, `pwd`, `auth` (exact/underscore forms) and `authentication`; caller-provided message text remains unsanitized by design.
- **Response safety:** `RestReply` keeps `std.Show` but redacts its response body (`body: <redacted>`) and sanitizes the bucket; read `reply.body` explicitly when needed.
- **Terminal safety:** `sanitize_terminal` now strips C0/C1 controls, DEL, bidi controls, zero-width/format controls and line/paragraph separators, and normalizes invalid UTF-8 while preserving printable Unicode; CLI output paths sanitize API-derived text and successful response bodies.
- **Gateway transport:** `GatewayTransport.Live` removes closed connection slots instead of growing its slot vector, and rejects non-Discord or non-`wss://` gateway URLs before dialing.
- **Rate limits and boundaries:** `Rest.perform` observes every rate-limit attempt; REST path validation rejects traversal, C0/C1 control characters and backslashes; webhook tokens reject path/query characters; `Rest.get_cached` does not cache `/webhooks/` or `/interactions/` paths; cleared `StateStore` rows are zeroed; `Client.collect` is capped at `MAX_COLLECTORS` (256).
- **Repository quality:** repaired mixed UTF-8/CP1252 encoding in six documentation files, redacted a private test category identifier from current documentation, corrected version/install/architecture/security/contributing documentation, redesigned the README for GitHub presentation after reviewing mature SDK repository organization (logo, badges, concise introduction, features, installation, practical Blood example, examples, CLI, documentation navigation and concise security limitations), organized lengthy historical reports under `docs/history/`, improved `SECURITY.md`, `CONTRIBUTING.md`, `SUPPORT.md` and community templates, prepared a repository description and topics in `docs/GITHUB-PRESENTATION.md`, added `.gitignore` coverage, and updated the CI workflow to Blood 0.0.24 (no billing settings changed).
- **Compatibility and verification:** all 492 v0.13.0-preview tests remain present; 15 new Blood-native security regression tests bring the suite to **507/507** passing. `blood check` ok, `blood lint` 0 findings, CLI and showcase builds ok. Public API changes are additive; Blood 0.0.24 remains required; no dependency changes.
- **Live verification:** 15-minute Gateway stability PASS (`connections=1 ready=1 acks=22 interrupted=false resume_sent=0 resumed=0 close=close_requested completion=stopped`; delivery failures 0; `rate_limited=0`; unfinished 0/0; RSS stable 12.70 to 12.71 MiB from 10 min to final); controlled RESUME PASS (`connections=2 ready=1 interrupted=true resume_sent=1 resumed=1 recovery_acks=3 completion=completed`); authorized/unauthorized component interactions, module permission checks, ownership, middleware and autocomplete verified; rejected interactions did not run handlers or REST actions; cleanup complete; token hits 0; no existing member roles changed.
- **Publication:** published as the `v0.13.1-preview` GitHub pre-release with source and Windows archives and SHA-256 checksums.
- **Not included:** no history rewrite, branch/release deletion, billing change, standalone bot changes and no v0.14.0 work.

## 0.13.0 preview candidate Ã¢â‚¬â€ Developer Experience & Reliability

- **Lifecycle/config:** `ConfigIssue`, `ConfigReport`, `ClientConfig.check`, `Client.check`, `Client.try_new`, `RunControl`, `LifecycleEvent`, `Client.on_lifecycle`, `Client.run_controlled`/`run_report_controlled`/`start_controlled`, `RUN_STOPPED`, `RunReport.stopped`, `RunReport.unfinished_jobs`/`unfinished_acks`.
- **Typed contexts/state:** `CommandContext`, `EventContext`, `CommandOptions`, `CommandError`, `CommandErrorKind`, `StateStore` (32 entries, 32-byte keys, 128-byte values; in-memory only), `Client.on_event`, `Client.command_typed`/`slash_typed`, `CommandModule.command_typed`.
- **Modules/middleware:** `Check`, `Middleware`, `CommandPolicy`, `CommandModule.middleware`/`policy`/`on_load`/`on_unload`, `ModuleEvent`, `ModulePhase`, `ModuleHooks`, `CooldownKey`, `DispatchState.cooldown_remaining`/`reset_cooldown`/`clear_cooldowns`.
- **Components/deferred plans:** `ComponentRoute`, `ComponentContext`, `CommandModule.component_route`, `Client.component_route`, `DeferredPlan`, `Reply.defer_plan`/`defer_update_plan`; server-side ownership/permission/check enforcement; bounded acknowledgement-first plans.
- **Scheduled tasks:** `TaskSpec`, `TaskScheduler`, `TaskTick`, `TaskMetrics`, `TaskInfo`, `Client.task`/`cancel_task`/`tasks`; bounded declarative REST actions, non-blocking tick, drift/catch-up/timeout/saturation/cancellation metrics.
- **Logging/diagnostics:** `LogLevel`, `LogRecord`, `Logger`, `Client.on_log`/`log`/`describe`/`diagnostics`, `Diagnostics`; credential-like field redaction; caller-provided message text is not auto-sanitized.
- **Docs/examples:** installation, quickstart, API, migration, compatibility, performance, testing, live verification checklist, release notes and `examples/dx-tour`.
- **Verification:** 492/492 native tests (441 v0.12.1 baseline preserved + 51 new), 35 benchmarks, check ok, lint 0 findings, CLI/showcase builds, fresh consumer and examples verified.
- **Live verification (Windows x86-64, Blood 0.0.24):** 60-minute soak `connections=1 ready=1 acks=87 interrupted=false resume_sent=0 resumed=0 close=close_requested completion=stopped`; delivery `ack_ok=10 ack_fail=0 delivery_ok=64 delivery_fail=0 rate_limited=0 queue_saturated=0 expired=0 duplicates=0 unfinished_jobs=0 unfinished_acks=0`; tasks `due=60 enqueued=60 skipped=0 saturated=0 cancelled=1 finished=0 timed_out=0`; RSS 120 samples, first 11.80 MiB, max 12.27 MiB, final 11.00 MiB, 10Ã¢â‚¬â€œ60 min -1.25 MiB; controlled RESUME `connections=2 ready=1 acks=6 interrupted=true resume_sent=1 resumed=1 recovery_acks=4 close=close_requested completion=completed` PASS. **Latency shortfall:** callback request-start p95 was 718 ms versus the original 500 ms target (218 ms over); this is interaction snowflake Ã¢â€ â€™ `http.Client.open` start, not Discord-confirmed acknowledgement latency. `http.Client.open` duration was 399Ã¢â‚¬â€œ532 ms, a separate post-start phase. No production code change or optimization rewrite was made.
- **Known limitations:** no arbitrary background callbacks or forced termination; no live mid-run per-task cancellation; component `owner_param` binding not live-tested; structured log sink not live-tested; no live Linux networking; GitHub Actions blocked by billing; no voice/DAVE, OAuth2 command permissions, HTTP interaction signature verification or TLS/crypto audit; no reference bot or v0.14.0 work.
## 0.12.1 preview candidate Ã¢â‚¬â€ Gateway reliability hotfix

- **Confirmed v0.12.0 defect.** The published `v0.12.0-preview` redacted `GatewayTransport.Live` read timeouts to `"gateway transport error"`, while the production Gateway loop recognized timeouts by checking for `"timed out"`. Ordinary 500 ms read timeouts were therefore treated as transport failures, causing reconnect/resume loops or startup failure on live Gateway sessions.
- **Structured timeout classification.** Added `GatewayTransportErrorKind` (`Timeout`, `Closed`, `Transport`, `Protocol`, `Fatal`) and a `kind` field on `GatewayTransportError` with a default of `Transport` so existing `GatewayTransportError { detail: ... }` literals remain source-compatible. Added `GatewayTransportError.is_timeout/is_closed/is_transport/is_protocol/is_fatal` helpers.
- **Production loop correction.** `GatewayTransport.Live.next_event` now classifies read timeouts as `Timeout` with redacted detail `"gateway read timeout"`; write/connect timeouts remain `Transport`; cancelled connections are `Closed`; protocol failures are `Protocol`; fatal transport errors stop the loop without reconnecting. The production loop continues on `Timeout` without reconnecting and stops on `Fatal`; fatal Gateway close codes remain `GatewayEvent.Closed` + `GatewaySession.on_close`.
- **Redaction preserved.** Error details remain redacted labels with no token, URL, frame or raw socket detail.
- **Regression tests.** Added 6 deterministic Blood-native tests covering repeated healthy read timeouts, timeout followed by READY, timeout followed by heartbeat acknowledgement, transport failure reconnect + RESUME, controlled probe-resume recovery acknowledgements, startup deadline exhaustion, fatal transport errors and sensitive error-detail redaction. All 435 v0.12.0 tests remain present (0 missing); total **441/441**.
- **Live verification (Windows x86-64, Blood 0.0.24).** Uninterrupted 5-minute production Gateway session: `connections=1 ready=1 acks=7 interrupted=false resume_sent=0 resumed=0 close=close_requested completion=completed`. Controlled RESUME diagnostic: `connections=2 ready=1 acks=4 interrupted=true resume_sent=1 resumed=1 recovery_acks=2 close=close_requested completion=completed`. Guided live button click, select menu interaction, modal open and modal submission all passed; temporary channel cleaned up. Live Linux networking remains unverified (independent review DNS failure); GitHub Actions remains blocked by billing; live voice/DAVE remains unsupported/unverified.
- **Verification (Windows x86-64, Blood 0.0.24).** `blood check` passed; `blood lint` 0 findings; **441/441 native tests passed**; Gateway benchmarks re-run (`bench_gateway_backoff` 0.42 ns, `bench_gateway_due` 0.41 ns, 0 allocations); CLI and showcase builds succeeded; independent consumer verification passed.

## 0.12.0 preview candidate Ã¢â‚¬â€ Platform & Scale

- **Blood 0.0.24 compatibility.** Migrated the toolchain and dependencies to Blood 0.0.24; `package.lock` pins `http`, `schedule`, `tls`, `tls.io` and the test-only `verify` package at the v0.0.24 release commit. The Blood 0.0.22 toolchain was preserved for rollback.
- **Injectable Gateway transport.** Added `GatewayTransport`, `GatewayEvent`, `GatewayTransportError` and the production `GatewayTransport.Live` layer backed by `http.WsConn`. The production Gateway loop now runs on the injectable service; deterministic tests drive graceful close and RESUME without network or TLS. Added `verify` property-style tests for backoff, session-start planning, strict decimal parsing, percent encoding and character truncation.
- **Concurrency and lifetime reliability.** `GatewayTransport.Live` holds its mutex only around the in-memory connection slot, never across blocking socket operations, and aborts remaining connections on shutdown. Added `RunReport.diagnostics_json()` with structured, identifier-free counters and classifications.
- **AutoModeration.** Added `AutoModerationRule`, `AutoModerationAction`, `AutoModerationTriggerMetadata`, `AutoModerationActionExecution`, `AutoModerationRuleBuilder`, `AutoModerationRuleEdit`, trigger/event/action/preset constants, REST endpoints and gateway events with typed accessors and cache invalidation.
- **Advanced guild management.** Added welcome screen, widget settings/widget/image URL, vanity URL, guild templates, onboarding, integrations and incident actions models, builders and REST endpoints.
- **Stage instances, soundboard and application expressions.** Added stage instance and soundboard models/builders/endpoints, application emoji endpoints, sticker pack endpoints, forum `available_tags` on `ChannelEdit`, and gateway events with typed accessors.
- **Entitlements, SKUs and subscriptions.** Added `Entitlement`, `EntitlementListOptions`, `EntitlementTestCreate`, `SKU`, `Subscription`, `SubscriptionListOptions`, constants, REST endpoints and monetization gateway events.
- **Message and channel API coverage.** Added message forwards (`MessageBuilder.forward`/`forward_in_guild`), stickers (`MessageBuilder.sticker`), shared client themes (`SharedClientTheme`, `MessageBuilder.shared_client_theme`), attachment spoilers (`FileUpload.spoiler`, `MessageBuilder.keep_attachment_spoiler`), expanded `Message` parsing (`message_reference`, `message_snapshots`, `sticker_items`, `shared_client_theme`, flags/type/webhook/edited/pinned/referenced message), File Upload modal components (`ModalBuilder.file_upload`), channel member/role permissions, voice status, channel following, Group DM recipients (`GroupDmRecipient`) and `VOICE_CHANNEL_STATUS_UPDATE`.
- **Performance.** `AuditLog.parse` now reads borrowed JSON views instead of cloning values: `bench_audit_parse` dropped from ~1.49 Ã‚Âµs / 48 allocations to ~0.26 Ã‚Âµs / 7 allocations. Large 0.12 `Event` snapshots are stored as raw JSON and parsed lazily by the existing accessors, keeping dispatch overhead within the recorded tolerance. All 23 benchmarks were re-run on Blood 0.0.24 and compared with the 0.11.0 baseline.
- **Final engineering review fixes.** `GroupDmRecipient` Show redacts `access_token`; `FileUpload` Show reports metadata only and excludes uploaded bytes; AutoModeration keyword-preset parsing reads numeric presets and rule edits validate action metadata; raw modal validation enforces File Upload required/min-values and `file_types` rules; `GatewayTransport.Live` rejects id `0` without underflow and redacts WebSocket error details; `MessageSnapshot.parse` rejects non-object payloads and null `referenced_message` stays empty. Discord's File Upload `file_types` filters by file extension only and does not establish file-content safety. Added 6 focused regression tests.
- **Verification (Windows x86-64, Blood 0.0.24).** `blood check` passed; `blood lint` reported 0 findings; **435/435 native tests passed** (393 baseline + 42 new); 23 benchmarks ran; CLI and showcase builds succeeded; independent consumer verification passed. Linux and GitHub Actions remain unverified because the GitHub Actions billing restriction is unresolved.

## 0.11.0 preview candidate Ã¢â‚¬â€ Management, Events & Attachments

- **Permissions and hierarchy.** Added the complete Discord `PERM_*` constant set, `permission_name`, `permission_bit_label`, `Channel.effective_permissions`, `Channel.effective_permissions_in_thread`, `Member.timed_out`, `Guild.highest_role`, `Guild.can_manage_role`, `Guild.can_manage_member`, typed `Overwrite` helpers and channel overwrite endpoints. Unknown permission bits are preserved; equal role positions do not outrank; managed roles cannot be edited or deleted.
- **Guild, channel, member and role management.** Added `GuildEdit`, `ChannelEdit`, `MemberEdit`, `RoleEdit`, `RolePosition`, `GuildPreview`, `Rest.guild`/`modify_guild`/`guild_preview`, `Guild.channels`/`create_channel`, `Channel.edit`/`delete`, `Guild.member`/`members`/`search_members`, `Member.edit`/`add_role`/`remove_role`/`kick`, `Guild.roles`/`create_role`, `Role.edit`/`delete`, `Guild.set_role_positions`, and extended `Guild`/`Channel`/`Member`/`Role` fields.
- **Moderation and audit logs.** Added `Ban`, `BanOptions`, `BulkBanResult`, `PruneOptions`, `PruneResult`, `Guild.ban`/`unban`/`bans`/`ban_info`/`bulk_ban`/`prune_members`/`prune_count`, `Member.timeout`/`remove_timeout`, `Message.delete`, `Rest.bulk_delete_messages` (preserving 2Ã¢â‚¬â€œ100 and 14-day rules), `AuditLog`, `AuditEntry`, `AuditChange`, `AuditOptions` and `Rest.audit_log`. Added `X-Audit-Log-Reason` support through `Rest.request_reason`/`checked_reason`.
- **Scheduled events and expanded events.** Added `ScheduledEvent`, `ScheduledEventBuilder`, `ScheduledEventEdit`, `ScheduledEventUser`, `Guild.scheduled_events`/`scheduled_event`/`create_event`, `ScheduledEvent.edit`/`delete`/`users`/`start`/`end`/`cancel`, `VoiceState`, `Presence`, and `Event` snapshots/accessors for guild, channel, ban, scheduled event, voice state, presence and resolved attachments. Expanded `event_from` and REST-cache invalidation.
- **Collectors.** Added `Collector.messages`, `Collector.reaction`, reaction `include_remove` and dedup state that allows legitimate remove-and-readd sequences while suppressing duplicates. Existing message/button/select/modal collectors are unchanged.
- **Attachments and files.** Added `Attachment`, `Message.attachments`, `Event.attachments`, `FileUpload`, `MessageBuilder.attach`, `build_multipart`, `Rest.send_message`, `Rest.request_multipart`, `MessageBuilder.keep_attachment`/`keep_attachment_description`, `Rest.edit_message`, `Message.edit_builder`, and multipart support in `Webhook.execute`/`edit_message`; `Webhook` Show output redacts the token. Upload limits follow current Discord defaults: 20 MiB default per file (higher limits may apply for Nitro/boosted servers), 25 MiB per request, up to 10 files. `Rest.upload` remains available.
- **Additional coverage.** Added `Invite`/`InviteFetchOptions`/`InviteOptions` and invite endpoints; `Emoji`/`EmojiEdit` and emoji endpoints; `Sticker`/`StickerCreate`/`StickerEdit` and sticker endpoints; `Rest.channel`/`message`/`messages`/`pin_message`/`unpin_message`/`channel_pins`/`typing`/`crosspost_message`; `ThreadMember`, `Thread.members`/`member`, and optional `ThreadEdit.rate_limit_per_user`/`applied_tags`.
- **Examples, benchmarks and docs.** Added `examples/management-tour/`, 7 new native benchmarks (23 total) with `black_box` guards, and updated API, migration, performance, testing, roadmap, README and release notes.
- **Verification (Windows x86-64, Blood 0.0.22).** `blood check` passed; `blood lint` reported 0 findings; **393/393 native tests passed** (344 baseline + 49 new); 23 benchmarks ran; CLI and showcase builds succeeded; independent consumer verification passed. Linux and GitHub Actions remain unverified because the GitHub Actions billing restriction is unresolved.

## 0.10.0 preview candidate Ã¢â‚¬â€ Developer Experience & API Expansion

- **Milestone 2 Ã¢â‚¬â€ Developer experience.** Added `INTENT_*` constants, `ClientConfig` (`default`, `guild_bot`, `validate`) and `Client.new`; `Reply.defer`/`defer_update`/`followup`/`followup_ephemeral`/`followup_data`/`edit_original`/`edit_original_data`/`delete_original` with worker delivery (callback Ã¢â€ â€™ edit/delete original Ã¢â€ â€™ ordered follow-ups, bounded queues, run rate book, existing delivery counters); `MessageBuilder` and `AllowedMentions`; typed `Event.values_for`/`member`/`message`/`role` accessors; `SlashBuilder` user/channel/role/mentionable/number/signed-integer options, string/integer/number choices and `min_length`; `Client.register_global`/`sync_global`; `ApiError` predicates; `CommandModule.on_failure`; builder `.update()` helpers. Added 26 native tests (303 total). Verified on Windows x86-64: check ok, lint 0 findings, 303/303 native tests, CLI and example builds, `bdiscord --version` 0.10.0, `showcase --demo` JSON. Linux and GitHub Actions not run yet.
- **Milestone 4 Ã¢â‚¬â€ Performance and reliability.** Added 16 native Blood benchmarks in the separate `apps/bdiscord-bench` package (`apps/bdiscord-bench/bench.blood`) for dispatch, cache, rate book, JSON, percent encoding and Gateway helpers; recorded the raw baseline in `docs/performance-baseline.json` and methodology/results in `docs/PERFORMANCE.md`; added 4 `@budget` tests (`apps/bdiscord/bench_budget_tests.blood`) for dispatch, cache hit, rate wait, Gateway helpers and `json_string`. The benchmarks live outside the library package because `std.perf.Bencher.step` requires the root machine capability and would otherwise make independent consumer `blood check` fail. Total **344 native tests**. Verified on Windows x86-64: check ok, lint 0 findings, 344/344 tests, 16 benchmarks (`blood bench apps/bdiscord-bench`), CLI and example builds, independent Git-package consumer check/build/run (exit 2 without token), feature-tour example check/build/run (exit 0). Linux and GitHub Actions not run yet.
- **Milestone 3 Ã¢â‚¬â€ Discord API expansion.** Added USER/MESSAGE context menu commands (`ContextMenuBuilder`, `Client.context_menu`, `CommandModule.context_menu`, target decoding, 15+15 limits, sync); modern modal controls (`ModalBuilder.select`/`user_select`/`role_select`/`mentionable_select`/`channel_select`/`radio`/`checkbox_group`/`checkbox`/`color`, `SelectOption`, nested Label parsing, validation) and modal collectors (`Collector.new`, `Client.collect`); extended selects/buttons (`RowBuilder.select_options`/`role_select`/`mentionable_select`/`channel_select`/`button_emoji`/`link_emoji`, `emoji_json`); advanced Components V2 (`PanelBuilder.spoiler`/`action_row`/`section_thumbnail`/`section_link`, 40-component limit, `build_checked` aggregate 4000-character limit); webhooks (`Webhook`, `WebhookOptions`, execute/edit/delete/get, `Rest` management, empty-token webhook token execution with management endpoints requiring bot auth); threads/forums (`Thread`, `ForumTag`, `Channel.start_thread*`, `Thread.*`, active/archived listings, `Event.thread()`); polls (`PollBuilder`, `Poll`, `MessageBuilder.poll`, `Event.poll()`, end/voters endpoints); reactions (`Reaction`, remove/clear/list endpoints, `Message.reactions`, remove-all/emoji events); application-command metadata/localization (`contexts`, `integration_types`, `nsfw`, command/option localizations, sync comparison). Added 37 native tests (340 total). Verified on Windows x86-64: check ok, lint 0 findings, 340/340 native tests, CLI and example builds, `bdiscord --version` 0.10.0, `showcase --demo` JSON. Guild/member/role management and scheduled events deferred to 0.11.0. Linux and GitHub Actions not run yet.
- **Independent package installation.** `apps/bdiscord` is now a library package with no `entry` and no `ffi`; the `bdiscord` executable is built from the separate `apps/bdiscord-cli` package. The public `bdiscord` namespace, CLI commands and executable name are unchanged.
- **Official `.Blood` dependencies.** `http` resolves from Blood's official package at the compiler release tag instead of the repository's vendored `pkg/http` snapshot. `workspace.blood` now lists `apps/*` and pins the dependency graph in `package.lock`.
- **Preserved historical snapshot.** The vendored `std/` and `pkg/` source from Blood commit `6e78ffe` is preserved under `vendor/blood-6e78ffe/` and is not part of the workspace build. It was moved out of the workspace root because Blood 0.0.22 auto-detects a root `std/` directory and then rejects the official `.Blood` packages.
- **Minimal bot and installation guide.** Added [docs/INSTALL.md](docs/INSTALL.md) and [examples/minimal-bot/](examples/minimal-bot/) with the exact `blood pkg add` workflow, grants, dependency `caps` and a verified `/ping` bot.
- **CI updated** for the library/CLI split, the new build command (`blood build --dev apps/bdiscord-cli -o bdiscord`), and an independent Git-package consumer smoke test.
- **Verification (Windows x86-64, Blood 0.0.22):** `blood check` passed; `blood lint` reported 0 findings; **277/277 native tests passed**; `bdiscord.exe` and `showcase.exe` built; `bdiscord --version` printed `bdiscord 0.10.0`; `showcase --demo` produced the Components V2 panel. An independent project installed `bdiscord` from a tagged local Git repository with `blood pkg add`, locked 5 dependencies, passed `blood check`, built, and exited 2 with `Set DISCORD_BOT_TOKEN` when run without a token. No `allow_ffi`, `ffi` declaration or `std.os.Libc` was needed in the consumer. Linux and GitHub Actions verification for 0.10.0 have not been run yet.

## 0.9.0 preview candidate Ã¢â‚¬â€ Framework evolution

- Build a [session guide](docs/STUDIO.md) with scoped page controls and typed modal submissions.
- Swap command modules and owned reminders atomically before starting the bot.
- Restrict interactions to an explicit guild and channel, and reclaim expired cache entries.
- Share observed rate limits across workers within a run. Keep bot and interaction cooldowns separate.
- Measure Gateway recovery in the shipped socket loop with an opt-in diagnostic.
- Restore the public `slash_answer(token, call)` with its 0.8.0 signature as a standalone wrapper; the Gateway workers keep the shared run rate book through a private worker-aware entry, and `bdiscord slash <name>` prints a built-in answer as a dry run.
- Add bounded, thread-safe delivery counters on `RunReport.delivery`: acknowledgements and deliveries succeeded or failed, local rate-limit suppression, queue saturation, expired jobs and duplicate interactions. Counters hold no ids, tokens or payloads, never hold a lock across HTTP, and are preserved through worker failure. A local suppression is distinguished from a real HTTP 429 response.
- Define pager observer behaviour: `db:p:` clicks are handled before module routes and observers are not notified; panels live in the dispatch state and outlive module removal and RESUMED, and expired slots are recycled.
- Limit `bdiscord slash` to eight local commands. Reject unknown and network-capable names before dispatch.
- Count the outcome of queue-full fallback edits, retain active route cooldowns when late responses reveal a bucket, and avoid overflow when checking deferred deadlines.
- **F-001/F-002 audit fixes:** raw type 9 modal replies are structurally validated before a cooldown slot is committed; Discord text limits count Unicode characters via `std.text.char_count` (`Card.button`, `Card.select`, `Card.build`, `modal()`, builders including the 6,000-character embed aggregate, autocomplete choices, component route keys, command descriptions, message text, reminders and pagers). Intentional byte budgets remain bytes: `Event.required_text` / `TextForm` input, upload filenames, URLs and `truncate_chars`. 17 new Unicode regression tests cover boundaries and preserved byte budgets.
- All 277 native tests passed on Windows x86-64 after the F-001/F-002 fixes (260 after F-001, 250 in the reviewed tree at `3d391c6`, up from 206 in 0.8.0). The earlier Windows run at `5f4f94e` passed 245. Live recovery passed at `a5824e4`. See [verification and limitations](docs/TESTING.md).

## 0.8.0 preview Ã¢â‚¬â€ Developer experience

- Mount command modules atomically, guard related handlers and detach observers by handle.
- Apply scoped cooldowns and turn command errors into safe private replies.
- Add linked embed titles and authors, a stable button route and a community notice example.
- Preview guild command changes and optionally upsert differences without pruning unrelated commands.
- Schedule bounded, mention-safe reminders on shard zero.
- Validate interaction replies per interaction context (slash, component, modal, autocomplete) before a cooldown is written; invalid replies get one safe ephemeral fallback.
- Report how the Gateway socket was released (`RunReport.close`) separately from run completion.
- Add 21 native tests and [offline examples](docs/WORKSHOP.md).
- Verified on Windows x86-64 (Blood 0.0.22): check passed, 0 lint findings, 206 native tests passed, both development builds, all CLI demos and `--probe` HTTP 200. Automated live run against Discord: 16 PASS, 0 FAIL, 1 UNVERIFIED (WebSocket close handshake), 3 production heartbeat acknowledgements, RESUME/RESUMED through a separate test loop. Interactive workshop run: 12 PASS, 0 FAIL (preflight, single-command `/notice` registration, publication, embed, button, private acknowledgement, cooldown and expiry, listener restart, button after restart, mention suppression, cleanup). Production-loop reconnection was not verified live. See the [release notes](docs/release-notes-0.8.0-preview.md) and [Testing](docs/TESTING.md).

## 0.7.0 Ã¢â‚¬â€ Gateway & SDK Evolution

- Add grouped slash commands, scoped component collectors and startup upserts.
- Add automatic shard discovery to the example and coordinate IDENTIFY permits inside a process.
- Require valid HELLO and dispatch envelopes, track requested heartbeat acknowledgements and restrict resume hosts.
- Remember observed REST cooldowns, support channel-specific invalidation, upload one binary attachment and read audit pages.
- Exercise WebSocket fragmentation, control frames, grouped dispatch and HTTP requests offline. See the [developer guide](docs/index.md).
- Extract `GatewaySession` (session.blood) from the socket loop so the protocol state machine is
  driven deterministically by tests (HELLO timeout, duplicate/invalid HELLO, missing ACK,
  server-requested heartbeat, sequence/duplicate dispatch, invalid session, 4007/4009/fatal,
  backoff, RESUME without a permit).
- Normalize `max_concurrency` 0 to one bucket in `SessionStartLimit.parse` (consistent with
  `StartGate.new`, `session_start_plan`, `Discovery.parse`); add safe budget refresh and bounded
  failed-shard recovery (`StartGate.refresh`, `may_retry`, `MAX_SHARD_ATTEMPTS`).
- Shared rate-limit coordination by snapshot merge (`Rest.book`, `RateBook.absorb`,
  `Rest.adopt`, `RateBook.global_waiting`); `Rest` keeps its value semantics.
- Stability tests for bounded caches, collector sweep, interaction window cap, queue saturation
  and rest epoch under load. 131 native tests on Windows x86-64, 0 lint findings.
- Review fixes: `closes_normally(reason)` and `GatewaySession.close_reason` Ã¢â‚¬â€ only a graceful
  shutdown sends a 1000 Close frame; other disconnects abort the socket to keep the session
  resumable; 1000/1001 invalidation handled. `RunReport`/`Client.run_report`/`should_retry`
  classify fatal Gateway closes (4004, 4010-4014) as non-retryable without parsing logs.
  `StartGate.generation` + `refresh(..., expected_generation)` + `gate_generation` make budget
  refresh race-safe. `RateBook.absorb(a, b, now_ms)` and merging `Rest.adopt` never shorten a
  cooldown or overwrite a live route mapping. 140 native tests on Windows x86-64.
- Second review fixes: explicit run completion semantics (`RUN_COMPLETED`, `RUN_STARTUP_FAILED`,
  `RUN_TRANSPORT_EXHAUSTED`, `RUN_CANCELLED`, `RUN_FATAL`, `RUN_WORKER_FAILED`,
  `RunSignals`, `run_completion`, `outcome_report`, `RunReport.cancelled`); a run that never
  establishes a session (READY/RESUMED) can no longer report success; `GatewaySession.established`
  tracks that. `merge_worker_failure` keeps fatal/invalid classification and diagnostics when a
  delivery worker fails to join. `RateBook.absorb` rejects expired route mappings at the exact TTL
  boundary, skips elapsed deadlines and never evicts active cooldowns from a full cache. 146
  native tests on Windows x86-64.
- Final stabilization fixes: `exit_disconnect(cause)` gives every abnormal socket exit a
  disconnect reason (heartbeat send failure and IDENTIFY budget exhaustion abort the socket
  instead of closing 1000); the IDENTIFY cooldown running past the deadline sets
  `transport_exhausted` so an established session is classified correctly; `RateBook.absorb`
  prunes elapsed local deadlines (value-based expiry, `ttl_ms: 0`) and counts active deadlines by
  value before capacity checks, so expired cooldowns free capacity and stop blocking valid route
  mappings while active ones are preserved. 150 native tests on Windows x86-64.
- Verified on Windows x86-64 (Blood 0.0.22): check passed, 0 lint findings, 150 native tests passed, both builds, `--help`, JSON `--demo`, `--plan 4 2 2` (2 rows), `--plan 4 2 4` (4 rows), `--plan 2 1 1` (1 row) and `--probe` HTTP 200. Authenticated live verification with a dedicated test bot passed: bot authentication, read-only guild access, Gateway HELLO, IDENTIFY, READY, session establishment, two heartbeat acknowledgements in 120 seconds, graceful shutdown and `RunReport` completion=completed. Reconnection, RESUME, live multi-sharding, uploads and moderation remain unverified. See the [release notes](docs/release-notes-0.7.0.md).
- Fix: `StartGate.new` treats `max_concurrency` 0 as one bucket (it previously built zero slots, so no shard could acquire an IDENTIFY permit).

## 0.6.1 preview candidate

- Validate guild context in permission and hierarchy helpers.
- Preserve component types and reject malformed interaction routes before dispatch.
- Keep malformed deliveries out of the deduplication window and clear collectors on shutdown.
- Refresh REST cache epochs on READY, message creation, reactions and member joins. Enforce expiration at the exact TTL boundary.
- Add nine focused tests. The cache expectations for READY and new messages changed.
- Verified on Windows x86-64 (Blood 0.0.22): check passed, 0 lint findings, 98 native tests passed, both builds, `--demo`, `--probe` HTTP 200 and `--plan 4 2 2`.

## 0.6.0 preview

- Native transport: stage-specific redacted failures (`transport_stage`) and read-only `--probe`
  (unauthenticated GET of the public Gateway endpoint, certificate validation on).
- Typed permissions: @everyone + roles + owner, `Guild.outranks`/`highest_position` and
  `Channel.permissions_for` with channel overwrites.
- Session-start coordination: `SessionStartLimit`, `session_start_plan` (max_concurrency buckets,
  5 s per-bucket IDENTIFY cooldown, remaining session budget) and `--plan`.
- Pagination: `Page.full`, `Page.next_before`, duplicate skipping and `stalled_cursor` detection.
- Collectors: `Collector.cancel`, `ended`, `complete`, `StreamState.sweep` and `cancel_all`.
- Cache bridge: `invalidates_rest_cache`, `StreamState.rest_epoch` and `Rest.sync_epoch`.
- Gateway: `heartbeat_lost` guard, `late_deferral`, nowait 429 path and retry-cap tests.
- Docs reorganised under docs/ (API, ARCHITECTURE, MIGRATION, TESTING); 89 native tests, 0 lint.
- Permissions: `Channel.permissions_for` aggregates all matching role overwrites (denies, then
  allows) so the result no longer depends on role order; member overwrites apply last, owner and
  Administrator bypass overwrites, and mismatched guild contexts fail closed.
- Gateway: the initial READY keeps collectors registered before startup; a replacement session
  (second READY) cancels them; RESUMED keeps them; the idle loop sweeps expired collectors so
  retained text is released without another event.

## 0.5.0 preview

- Fix source message IDs for components. Make prefix intent selection explicit.
- Add model snapshots, structured REST errors, cursor pagination, scoped collectors and Gateway name snapshots.
- Add subcommands, string autocomplete, manual Gateway sharding and isolated live checks.


## 0.4.0 preview maintenance pass

- SlashBuilder rejects a required option placed after an optional one (Discord orders required options first); `Client.slash` therefore refuses it too.
- Added typed references: `Event.guild_ref()`, `Event.channel_ref()`, `Event.message_ref()` returning `Option<GuildRef|ChannelRef|MessageRef>` with `valid_id` snowflake checks (invalid ids give `.None`).
- Example: `/verify` reports the guild or channel ref, new prefix command `!quote` uses `MessageRef` + `ChannelRef`.
- Tests: 55 native (was 51) - option ordering, multiple/malformed/empty user selections through wire JSON, typed refs, per-instance cache and TTL expiry.
- See [TESTING.md](docs/TESTING.md) for the verification record.


## 0.4.0 preview (local candidate)

- Added typed slash registration with permission checks, bounded nonnegative integer options, boolean parsing, observers and user references.
- Fixed Verify, member selection, thread permissions, purge count and version metadata.
- REST writes clear the client cache. See MIGRATION.md for mutable receivers.
- Pinned the Linux CI archive to Blood 0.0.22 with SHA-256 verification.

## 0.3.0 (unreleased candidate)

### Added
- `builders.blood`: validated, reusable builders with clear errors Ã¢â‚¬â€
  `EmbedBuilder` (title, description, colour, footer, image, thumbnail, fields, 6000-char total),
  `RowBuilder` (buttons, link buttons, string/user select menus, 5-per-row and one-select rules),
  `ModalBuilder` (title/id/input limits, paragraph or single line),
  `PanelBuilder` (Components V2: container 17, text display 10, section 9, separator 14,
  media gallery 12, message flag 32768), `SlashBuilder` (name/description rules, text option,
  `default_member_permissions`).
- `*.reply()` helpers returning a `Reply` for each builder (embed, row, modal kind 9, panel).
- `cache.blood`: bounded TTL `Cache` (cap, ttl, oldest-first eviction, disabled at cap 0).
- `Rest.get_cached(path, now_ms)`: GET served from the in-process cache while fresh (60 s, 128 entries).
- `slash_commands_json()` now built through `SlashBuilder` (same 14 commands; `channel`, `role`
  and `purge` carry `default_member_permissions`).
- Example app (`apps/hello`) uses every builder: Components V2 `/panel`, embed `/status`,
  `/verify` row, `/who` user select, `/language` select, `/feedback` modal, plus the v0.2.0
  `Card` (`/classic`) and single-input `modal()` (`/legacy`) kept for compatibility.

### Changed
- `Rest` owns a `Cache`; the CLI `channel`, `channels` and `messages` reads go through
  `Rest.get_cached`.
- 42 native tests (36 from 0.2.0 + 6 builder/cache tests), `blood check` ok, 0 lint findings.

### Not done in this candidate
- Gateway sharding, voice, presence, autocomplete, subcommand groups, per-bucket REST
  scheduler, event-driven cache invalidation, benchmarks, extra example apps and docs site.
  See `ARCHITECTURE.md` for the remaining boundaries.
