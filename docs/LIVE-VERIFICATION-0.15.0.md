# Focused live verification - Discord Blood v0.15.0-preview

**Status:** focused live verification completed for the published `v0.15.0-preview` pre-release.

- Date: 2026-12-28 (UTC)
- Environment: Windows x86-64, Blood 0.0.25
- SDK: Discord Blood `v0.15.0-preview` pre-release (implementation commit `5a7cd3f`; published tag points to the final merged tree)
- Bot: `blood-guild-bot` `v0.15.0` M6 build and a `v0.14.0` comparison build, both with temporary instrumentation outside the repositories
- Scope: previously authorized test category `testinglive` in the dedicated test guild; dedicated test application/token confirmed by read-only identity and guild/category queries. No production credentials or production guilds were used.
- Safety: no real member was kicked, banned or warned; no user account was automated; no Discord rate limit was deliberately triggered; existing commands, roles, permissions and the pre-existing channel were preserved.

## Results

| Check | Result |
| --- | --- |
| Credential and scope confirmation | Dedicated bot identity/application confirmed; authorized category confirmed; 14 pre-existing guild commands and the pre-existing `discord-blood-sdk-tests` channel recorded before changes. |
| Preflight | `preflight: {"ok":true,"checks_run":4,"issues":[]}` for both v0.14.0 and v0.15.0 live bot sessions (welcome/automation disabled). |
| Gateway stability (120 s sessions) | v0.15.0: `connections=1 ready=1 acks=3 interrupted=false resume_sent=0 resumed=0 close=close_requested completion=stopped`; v0.14.0: same counters. No unexpected reconnects. |
| Controlled RESUME | v0.14.0: `connections=2 ready=1 acks=4 interrupted=true resume_sent=1 resumed=1 recovery_acks=2 close=close_requested completion=completed` - PASS. v0.15.0: `connections=2 ready=1 acks=5 interrupted=true resume_sent=1 resumed=1 recovery_acks=3 close=close_requested completion=completed` - PASS. |
| HTTP connection pooling | v0.15.0 REST probe (`http.Client.Reactor` + `HttpPoolMetrics.Reactor`): `available=true dials=1 reuses=10 idle=1 active=0` on each of 3 alternating runs. v0.14.0 (`ClientFetch`): pool counters unavailable. |
| REST latency comparison | 3 alternating pairs (plus a pre-guided pair), 10 `GET /users/@me` after one warm-up each: v0.14.0 n=40 median 276.5 ms, p95 331 ms (min 255, max 360); v0.15.0 n=40 median 194.5 ms, p95 254 ms (min 179, max 624). Measured median REST latency reduction: **29.7%** (276.5 ms to 194.5 ms). Small sample; consistent with connection reuse, not a statistically reliable p95 improvement claim. The 500 ms p95 target is **not claimed achieved**. |
| Actual interaction acknowledgement latency | v0.15.0 guided session: n=12 interactions (7 slash, 3 button, 1 select, 1 modal). Receipt-to-ack: min 214.3 ms, median 323.6 ms, p95 546 ms, max 546 ms. Queue wait: min 0.02 ms, median 0.415 ms, p95 6.36 ms, max 6.36 ms. HTTP duration: min 213.5 ms, median 316.3 ms, p95 533 ms, max 533 ms. v0.14.0 guided interaction sample: not collected (user skipped the v0.14.0 guided sequence). |
| Journal persistence and restart recovery | v0.15.0 probe: hydrate entries=0 -> write config/ticket/audit -> restart hydrate entries=4, bytes=1666, recovered=true, journal_records=19; config and ticket workflow survived restart. After the live guided session: hydrate entries=5, bytes=2695, recovered=false, journal_records=22; snapshot, journal and manifest files present. v0.14.0 comparison (`StateBackend.File`): entries=4, bytes=1666, version=1 after restart. |
| Asynchronous logging | v0.15.0 probe: `log_written=5 log_dropped=0 log_queued=1 log_capacity=64`, flush written=6. The first 1000-record/capacity-8 offline load reported `written=27 dropped=0`; investigation found a real counter-loss defect (the worker published a stale local snapshot over concurrent `emit` drops). After the fix, the same load reported `attempted=1000 filtered=0 enqueued=35 written=35 dropped=965 failed=0`, with `queued=0` and `in_flight=0` after shutdown; redaction true, secret false. Live guided log contains ticket open/close records; token hits 0. v0.14.0 `Log.File` probe: `log_written=6 log_dropped=0`, flush written=6. |
| Shared rate limits and unfinished work | 120 s sessions: `rate_limited=0 queue_saturated=0 unfinished_jobs=0 unfinished_acks=0 unfinished_effect_jobs=0 unfinished_background_jobs=0` for both versions. Offline simulated load: 8 concurrent tasks sharing `RateLimits.Shared`, exactly 1 granted, `wait_ms=65000`. No deliberate Discord rate limits triggered. |
| Representative commands, panels, modals and tickets | v0.14.0 and v0.15.0 handler probes produced expected replies for config commands, `/panel`, `/about`, `/runtime-status`, panel refresh/select, feedback modal open/submit, ticket open, ownership denial, ticket close, warnings and audit. Live v0.15.0 guided session verified `/runtime-status`, `/panel`, Refresh, topic select, Feedback modal open/submit, Close, `/about`, `/config-show`, `/ticket-open`, `/ticket-close` and `/audit`; the ticket channel was created and closed. |
| Cleanup | Deleted 3 temporary test channels and 18 test-created commands. The pre-existing `discord-blood-sdk-tests` channel and 14 pre-existing commands remained with unchanged IDs. No leftover ticket channels or test processes. Token hits in evidence/logs: 0; no interaction token patterns in logs. |

## Post-verification gap resolution

Two focused gaps found during review were resolved before publication:

1. **Async logging accounting defect (real defect, not a measurement issue):** the original 1000-record/capacity-8 probe reported `written=27 dropped=0` because `Log.async_file_worker` and `Log.async_file_drain` published a stale local `LogLayerState` snapshot over shared counters, erasing concurrent `emit` drop increments. The fix adds `LogControl.attempted()`, `filtered()`, `enqueued()`, `in_flight()`, `rejected()` and `failed()`, tracks pre-enqueue drops separately from post-enqueue failures, and merges per-record deltas into shared state. General identity: `attempted == filtered + written + rejected + failed + queued + in_flight`; `dropped == rejected + failed`; `enqueued == written + failed + queued + in_flight`. Queue overload increments `rejected`/`dropped` without blocking or setting `last_error`. Regression tests cover a running worker with concurrent drops, filtered records, write failures and shutdown draining. The corrected offline load accounts for all 1000 records: `attempted=1000`, `filtered=0`, `enqueued=35`, `written=35`, `rejected=965`, `dropped=965`, `failed=0`, `queued=0`, `in_flight=0` after shutdown.
2. **Guided Ctrl-C shutdown diagnostics:** the guided session used a temporary instrumented build with a `BOT_LIVE_STOP_AFTER_MS` timer fork that `run_live` joined unconditionally. Ctrl-C stopped the Gateway loop, but `run_live` then waited for the timer (and later a temporary monitor) before printing diagnostics; a second Ctrl-C during that wait terminated the process before diagnostics flushed. The repository bot has no such timer/monitor. A focused live Ctrl-C test of the repository bot stopped promptly and printed `run:`/`run_diagnostics`. In addition, `signal_watch_loop` now keeps the signal watcher open until the run finishes and ignores repeated signals during graceful shutdown, preventing a second Ctrl-C from restoring the default handler before diagnostics flush. Focused tests verify the watcher stays open until done, cooperative stop cancels active work and reports unfinished jobs, and `Log.AsyncFile` drains and accounts for records on shutdown.

## Controlled comparison notes

- The v0.14.0 and v0.15.0 comparison builds were run sequentially on the same host and network path, with alternating REST probe pairs before and around the guided session.
- The v0.15.0 REST probe reused one pooled connection (`dials=1`, `reuses=10` for 11 requests). The v0.14.0 comparison used `ClientFetch` and exposes no pool counters.
- The v0.15.0 guided interaction sample is small (n=12). The p95 values are near the sample maximum and are not statistically reliable; no p95 improvement is claimed and the 500 ms p95 target is not claimed achieved.
- The v0.14.0 guided interaction sequence was skipped by the user, so no v0.14.0 real-interaction latency sample was collected. The v0.14.0 instrumentation build was prepared but received no guided interactions.
- A short follow-up v0.15.0 diagnostics run received 0 interactions, so the built-in `RunReport.ack_latency` JSON was not populated with interaction samples. The timing figures above come from temporary instrumentation logs outside the repositories; the repository SDK and bot source were not modified for instrumentation.
- The v0.15.0 guided process was stopped with Ctrl-C and did not emit its final `run_diagnostics` line because the temporary instrumented build joined its stop timer/monitor before printing; the repository bot's focused Ctrl-C test did print diagnostics, and the 120 s timer-stopped sessions and probes provided the gateway, unfinished-work and journal/logging diagnostics.

## Limitations

- Small sample sizes; no statistically reliable p95 comparison. The measured 29.7% median REST latency reduction is a median comparison only; the 500 ms p95 target is not claimed achieved.
- No v0.14.0 real-interaction latency sample.
- No deliberate Discord rate-limit testing; shared rate-limit behavior was verified with offline simulated load and live diagnostics.
- No destructive moderation (kick/ban) or real-member warning was performed live; stub/probe tests cover those paths.
- No audited TLS/crypto, HTTP interaction signature verification, OAuth2 command permissions or voice/DAVE support is claimed.
- Linux offline verification was not possible in this environment; live Linux networking remains unverified.
- Publication was completed through the established PR and release workflow.
