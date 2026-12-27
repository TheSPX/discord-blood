# Live verification checklist — 60-minute Gateway soak

**Status: COMPLETED for v0.13.0-preview (Windows x86-64, Blood 0.0.24).** The authorized 60-minute soak and separate controlled RESUME diagnostic passed. One performance target was missed: callback request-start latency p95 was **718 ms** versus the original **500 ms** target. See the recorded results below. This checklist remains for future re-verification; do not run it against production credentials, production guilds, or real moderation/reward data.

## Recorded v0.13.0-preview results

- 60-minute soak: `connections=1 ready=1 acks=87 interrupted=false resume_sent=0 resumed=0 close=close_requested completion=stopped`.
- Delivery: `acknowledgements_succeeded=10 acknowledgements_failed=0 deliveries_succeeded=64 deliveries_failed=0 rate_limited=0 queue_saturated=0 expired_jobs=0 duplicate_interactions=0 unfinished_jobs=0 unfinished_acks=0`.
- Tasks: `due=60 enqueued=60 skipped=0 saturated=0 cancelled=1 finished=0 timed_out=0`.
- RSS: 120 samples; first 11.80 MiB, max 12.27 MiB, at 10 min 12.25 MiB, final 11.00 MiB, 10→60 min growth −1.25 MiB.
- Callback request-start latency: min 666 ms, median 690 ms, **p95 718 ms**, max 718 ms across 10 callbacks. **Missed the 500 ms target by 218 ms.** This is interaction snowflake creation → callback request start (`http.Client.open` start), not Discord-confirmed acknowledgement latency. `http.Client.open` duration was 399–532 ms, a separate post-start phase; total to response headers was approximately 1065–1205 ms. Existing logs do not timestamp interaction receipt, so the pre-open split cannot be isolated without new instrumentation.
- Controlled RESUME: `connections=2 ready=1 acks=6 interrupted=true resume_sent=1 resumed=1 recovery_acks=4 close=close_requested completion=completed` — PASS.
- Manual interactions: real slash command, button, select menu, modal open and modal submission; deferred-plan edits/actions and cooldown message observed.
- Cleanup: temporary channel and `/bloodverify` command deleted; token hits in live logs: 0.

**Not live-verified:** live mid-run per-task cancellation, component `owner_param` binding, structured log sink output, live Linux networking, GitHub Actions, voice/DAVE, OAuth2 command permissions, HTTP interaction signature verification and TLS/crypto audit.

## 1. Authorization and safety gate

- [ ] Separate approval for live testing has been granted.
- [ ] Use an isolated Discord application and private test guild.
- [ ] Use a fresh token supplied only through the process environment; do not paste it into source, logs, screenshots, shell history or chat.
- [ ] Confirm the token is not present in the repository, archives, logs or diagnostics.
- [ ] Grant only the intents and permissions needed for the soak (start with `GUILDS`; add guild messages only if the test needs them).
- [ ] Confirm no other listener is connected to the same application.
- [ ] Do not change GitHub billing settings, publish a release, push a tag, or start v0.14.0.
- [ ] Blood TLS/crypto remains unaudited; treat the test as development-only.

## 2. Build and install the candidate

- [ ] Blood 0.0.24 and a native linker are installed.
- [ ] Fresh consumer project is created outside the workspace.
- [ ] Candidate package is installed from the local candidate tag (or the published tag once available).
- [ ] `blood pkg lock`, `blood check`, `blood lint`, `blood test` and `blood build --dev` pass in the consumer.
- [ ] The lock file pins the expected commit and content hash.

## 3. Soak harness

Use the existing SDK entry points; do not add a new runtime or a standalone reference bot.

- [ ] Build a small temporary launcher (outside the repository) that:
  - [ ] creates `Client.new(ClientConfig { ... })` with `log_level: LogLevel.Info` and an `on_log` sink that writes redacted JSON to a local file;
  - [ ] registers one typed command, one parameterized component route with `owner_param` and `require_permission`, and one bounded `TaskSpec` (for example a 60-second `GET /gateway/bot` action);
  - [ ] uses `RunControl` and `Client.run_controlled` (or `run_report_controlled`) for a 60-minute session;
  - [ ] samples process RSS every 30 seconds;
  - [ ] records `RunReport.diagnostics_json()` at shutdown;
  - [ ] stops via `RunControl.stop()` at 60 minutes (or earlier on failure).
- [ ] Run the controlled RESUME diagnostic separately if needed; do not combine it with the first soak run.
- [ ] Keep the launcher and token out of the repository and archives.

## 4. Pass criteria

Record exact values; do not round away failures.

| Metric | Target |
| --- | --- |
| Session duration | 60 minutes |
| Unexpected reconnects | 0 |
| Dropped acknowledgements | 0 |
| Acknowledgement latency | All within Discord's 3 s window; p95 < 500 ms for fast handlers |
| Gateway heartbeats | No missed-ACK disconnect; heartbeats remain responsive while tasks tick |
| Task scheduler | No blocking tick; `TaskMetrics.saturated`/`timed_out` reported if they occur |
| RSS | RSS at 60 min ≤ RSS at 10 min + 8 MiB; no monotonic growth across the final 30 min |
| Bounded state/queues | No unbounded growth; `StateStore` ≤ 32 entries; task count ≤ 32; action plans ≤ 8 |
| Graceful stop | `RunControl.stop()` completes within the configured grace + 1 s; `completion=stopped`; `close=close_requested` |
| Unfinished work | `unfinished_jobs`/`unfinished_acks` reported accurately; 0 after a clean drain |
| Logs/diagnostics | No token, Authorization header, interaction token, raw URL or secret field value in logs or diagnostics |
| Structured logging | Caller-provided messages contain no secrets; field redaction verified |

## 5. Abort conditions

Stop the run and preserve only sanitized counters if any of these occur:

- token or credential appears in any log, diagnostic, screenshot or file;
- fatal Gateway close (4004, 4010–4014) or repeated reconnect loop;
- acknowledgement failures or dropped interactions;
- RSS growth beyond the target or monotonic growth across the final 30 minutes;
- heartbeat missed-ACK disconnect caused by scheduler or handler work;
- unexpected unfinished work after graceful drain.

## 6. Cleanup and record

- [ ] Stop the launcher and confirm the Gateway socket closed.
- [ ] Delete temporary channels/messages/commands created for the test.
- [ ] Remove the temporary token from the environment.
- [ ] Record sanitized results in `docs/TESTING.md` (no token, guild id, channel id or user id).
- [ ] Record any limitations or follow-up issues without publishing a release.

## 7. Current status

- Offline verification: complete (see [TESTING.md](TESTING.md)).
- Live 60-minute soak: **completed** for v0.13.0-preview; p95 request-start latency 718 ms missed the 500 ms target. See recorded results above.
- Live Linux networking, GitHub Actions, voice/DAVE, OAuth2 command permissions, HTTP interaction signature verification and TLS/crypto audit remain separate/unverified.
