# Live verification checklist — 60-minute Gateway soak

**Status: COMPLETED for v0.13.2-preview (Windows x86-64, Blood 0.0.25) and v0.13.1-preview (Windows x86-64, Blood 0.0.24).** The authorized v0.13.2 focused run covered a 5-minute Gateway stability session, separate controlled RESUME diagnostic and representative slash command, button, select menu and modal interactions. The v0.13.1 run covered 15-minute Gateway stability, controlled RESUME and focused component authorization checks. See the recorded results below. The historical v0.13.0-preview 60-minute soak record remains in [docs/history/live-verification-0.13.0.md](history/live-verification-0.13.0.md). Do not run these checks against production credentials, production guilds or real moderation/reward data.

## v0.13.2-preview focused live verification (recorded results below)

Scope: focused verification of the Blood 0.0.25 toolchain compatibility release on the previously authorized isolated test application and private test guild. Cover a 5-minute Gateway stability session, separate controlled RESUME diagnostic, representative slash command, button, select menu and modal interactions, cleanup and credential hygiene. No production credentials, production guilds or real moderation/reward data were used.

Windows x86-64, Blood 0.0.25, package content hash `blake3:3da14194c903a925c7a188e9711fa4d1d4669c8c636fadf85364ccbd9f014860`. The authorized test guild was the bot's only guild; no other server was used. No existing member roles were changed and no rate limits were intentionally triggered.

| Check | Result |
| --- | --- |
| 5-minute Gateway stability | `connections=1 ready=1 acks=7 interrupted=false resume_sent=0 resumed=0 close=close_requested completion=stopped` |
| Unexpected reconnections | 0 |
| Delivery counters | `acknowledgements_succeeded=5 acknowledgements_failed=0 deliveries_succeeded=10 deliveries_failed=0 rate_limited=0 queue_saturated=0 expired_jobs=0 duplicate_interactions=0` |
| Unfinished work | `unfinished_jobs=0 unfinished_acks=0` |
| Task counters | `due=5 enqueued=5 skipped=0 saturated=0 cancelled=1 finished=0 timed_out=0` |
| Controlled RESUME | `connections=2 ready=1 acks=4 interrupted=true resume_sent=1 resumed=1 recovery_acks=2 close=close_requested completion=completed` — PASS |
| RESUME transcript | identify sent, ready, heartbeat ack, interrupt, reconnect, resume sent, resumed, two heartbeat acks |
| Representative interactions | AUTH button, AUTH select (`Alpha`), modal open and submit, and `/bloodverify note:hello` each ran once; protected REST actions executed once each; no duplicate interactions |
| Cleanup | temporary channel and temporary commands deleted; DM test message deleted; DM channel deletion attempted (Discord did not allow bot deletion); token hits in live logs: 0; no leftover live processes |

**Live permission-denial note:** the 0.13.2 focused run did not repeat unauthorized/permission-denial, autocomplete or module authorization checks; those were last live-verified for 0.13.1-preview. The 0.13.2 DM test message was deleted; the DM channel retains pre-existing unrelated messages and could not be deleted by the bot.

**Not live-verified for 0.13.2:** unauthorized/permission-denial, autocomplete and module authorization checks, live Linux networking, GitHub Actions, voice/DAVE, OAuth2 command permissions, HTTP interaction signature verification, TLS/crypto audit and live mid-run per-task cancellation. The 0.13.1-preview live verification record below remains historical.

## v0.13.1-preview focused live verification checklist (recorded results below)

Scope: focused verification of the 0.13.1 security hotfix on an isolated test application and private test guild. Cover Gateway stability, controlled RESUME, authorized versus unauthorized component interactions, cleanup and evidence capture. Do not use production credentials, production guilds or real moderation/reward data.

### 1. Authorization and safety gate

- [ ] Separate approval for live testing has been granted for `v0.13.1-preview`.
- [ ] Use an isolated Discord application and private test guild; no other listener is connected to the same application.
- [ ] Use a fresh token supplied only through the process environment; do not paste it into source, logs, screenshots, shell history or chat.
- [ ] Confirm the token is not present in the repository, candidate archives, logs or diagnostics.
- [ ] Grant only the intents and permissions needed for the test (start with `GUILDS`; add guild messages only if needed).
- [ ] Do not change repository or account settings, publish a release, push a tag, or start v0.14.0.
- [ ] Blood TLS/crypto remains unaudited; treat the test as development-only.

### 2. Build and install the candidate

- [ ] Blood 0.0.24 and a native linker are installed.
- [ ] Fresh consumer project is created outside the workspace.
- [ ] Package is installed from the published tag.
- [ ] `blood pkg lock`, `blood check`, `blood lint`, `blood test` and `blood build --dev` pass in the consumer.
- [ ] The lock file pins the expected published commit and content hash.

### 3. Gateway stability session

Use the existing SDK entry points; do not add a new runtime or a standalone reference bot.

- [ ] Build a small temporary launcher outside the repository that creates `Client.new(ClientConfig { ... })` with `log_level: LogLevel.Info` and an `on_log` sink writing redacted JSON to a local file.
- [ ] Register one typed command, one parameterized component route with `owner_param` and `require_permission`, and one bounded `TaskSpec` (for example a 60-second `GET /gateway/bot` action).
- [ ] Use `RunControl` and `Client.run_controlled` (or `run_report_controlled`) for a stability session of at least 15 minutes (60 minutes if time permits).
- [ ] Sample process RSS every 30 seconds and record `RunReport.diagnostics_json()` at shutdown.
- [ ] Stop via `RunControl.stop()` at the end of the session (or earlier on failure).
- [ ] Record exact counters: `connections=1 ready=1`, heartbeat acknowledgements, `interrupted=false`, `resume_sent=0`, `resumed=0`, `close=close_requested`, `completion=stopped`, no unexpected reconnects, no missed-ACK disconnect, no token hits in logs, and stable RSS across the final 30 minutes.

### 4. Controlled RESUME diagnostic

Run separately from the stability session.

- [ ] Interrupt the socket once after READY and allow the production loop to reconnect and RESUME.
- [ ] Record exact counters: `connections=2 ready=1`, `interrupted=true`, `resume_sent=1`, `resumed=1`, `recovery_acks` >= 1, `close=close_requested`, `completion=completed`.
- [ ] Confirm no duplicate dispatch, no duplicate acknowledgement, and collectors survive the RESUMED session.
- [ ] Confirm the closed connection slot is removed and a later reconnect does not reuse a stale handle.

### 5. Authorized versus unauthorized component interactions

Use temporary test components and a temporary channel; delete them during cleanup.

- [ ] **Authorized interaction:** a user with the required permission and matching `owner_param` triggers a button, select menu and modal. The handler runs, exactly one acknowledgement is sent, the expected response is observed, and no duplicate interaction is processed.
- [ ] **Missing permission:** a user without the required permission triggers the same component. The handler must not run, no REST action is executed, and the expected permission failure is returned.
- [ ] **Non-owner:** a different user triggers an owner-bound component. The handler must not run, no REST action is executed, and the expected ownership failure is returned.
- [ ] **Module guard/middleware/failure handler:** an unauthorized interaction is blocked before the handler; the module failure handler message is observed; no REST action is executed.
- [ ] **Autocomplete:** an unauthorized user (for example in DM or without the required permission) receives empty choices; an authorized user receives suggestions; no handler side effect occurs for the denied request.
- [ ] **Exact component routes:** a module guard or handler check blocks an unauthorized exact component route registered with `Client.on` or `CommandModule.component`.
- [ ] **Evidence:** record only sanitized outcomes (allowed/denied, handler ran/not run, acknowledgement count, REST action count); do not record tokens, guild/channel/user IDs or raw payloads.

### 6. Abort conditions

Stop the run and preserve only sanitized counters if any of these occur:

- token or credential appears in any log, diagnostic, screenshot or file;
- fatal Gateway close (4004, 4010-4014) or repeated reconnect loop;
- acknowledgement failures, duplicate acknowledgements or dropped interactions;
- unauthorized interaction reaches a handler or executes a REST action;
- RSS growth beyond the target or monotonic growth across the final 30 minutes;
- heartbeat missed-ACK disconnect caused by scheduler or handler work;
- unexpected unfinished work after graceful drain.

### 7. Cleanup and record

- [ ] Stop the launcher and confirm the Gateway socket closed.
- [ ] Delete temporary channels, messages, commands and components created for the test.
- [ ] Remove the temporary token from the environment.
- [ ] Record sanitized results in `docs/TESTING.md` (no token, guild id, channel id or user id).
- [ ] Record any limitations or follow-up issues without publishing a release.

### 8. Recorded v0.13.1-preview results

Windows x86-64, Blood 0.0.24, package content hash `blake3:52527d13d19392e09c5b8b50b57bc2a66d6074920dfbd4710e666ee8cf948389`. The authorized test guild was the bot's only guild; no other server was used. No existing member roles were changed and no rate limits were intentionally triggered.

| Check | Result |
| --- | --- |
| 15-minute Gateway stability | `connections=1 ready=1 acks=22 interrupted=false resume_sent=0 resumed=0 close=close_requested completion=stopped` |
| Unexpected reconnections | 0 |
| Delivery counters | `acknowledgements_succeeded=19 acknowledgements_failed=0 deliveries_succeeded=22 deliveries_failed=0 rate_limited=0 queue_saturated=0 expired_jobs=0 duplicate_interactions=0` |
| Unfinished work | `unfinished_jobs=0 unfinished_acks=0` |
| Task counters | `due=15 enqueued=15 skipped=0 saturated=0 cancelled=1 finished=0 timed_out=0` |
| RSS (31 samples, 30 s) | first 9.71 MiB; max 12.72 MiB; at 10 min 12.70 MiB; final 12.71 MiB; 10 min to final +16 KiB; last 5 min -8 KiB |
| Controlled RESUME | `connections=2 ready=1 acks=5 interrupted=true resume_sent=1 resumed=1 recovery_acks=3 close=close_requested completion=completed` — PASS |
| Authorized component interactions | AUTH button, AUTH select (Alpha), modal open and submit, PERM check (Manage Guild), PERM admin (Administrator) and `/bloodverify note:hello` each ran once; protected REST actions executed once each; no duplicate interactions |
| Unauthorized component interactions | OWNER deny (ownership), MW deny (module middleware), GUARD deny (module guard), ROUTE MW (route middleware), ROUTE GUARD (route guard), EXACT deny (exact route module guard) and DM PERM deny (permission check) were rejected before handlers; handler runs 0; protected REST actions 0; failure handler messages observed |
| Autocomplete authorization | Authorized `/bloodauto_ok` returned `alpha`/`beta` suggestions and ran the handler once; `/bloodauto_deny` returned no choices with `CHECK_DENY`; `/bloodauto_mw` returned no choices with `MW_BLOCK`; denied handlers ran 0 times |
| Cleanup | temporary channel and temporary commands deleted; DM test message deleted; DM channel remains empty (Discord did not allow bot deletion); token hits in live logs: 0 |

**Live permission-denial note:** the authorized human user is the test guild owner and therefore has administrator permissions. Permission denial was verified in a temporary DM with the same authorized user, where `member.permissions` is 0; no roles were changed. The DM test message was deleted and the DM channel remains empty.

**Not live-verified:** live Linux networking, GitHub Actions, voice/DAVE, OAuth2 command permissions, HTTP interaction signature verification, TLS/crypto audit and live mid-run per-task cancellation. The 0.13.0-preview live record remains historical.

### 9. Current status

- Offline verification: complete for the 0.13.2-preview toolchain compatibility release and the 0.13.1 hotfix (see [TESTING.md](TESTING.md)).
- Focused live verification: **completed** for v0.13.2-preview and v0.13.1-preview; see recorded results above.
- Live Linux networking, GitHub Actions, voice/DAVE, OAuth2 command permissions, HTTP interaction signature verification and TLS/crypto audit remain separate/unverified.

## Historical record

The recorded v0.13.0-preview soak results and the original checklist are preserved in [docs/history/live-verification-0.13.0.md](history/live-verification-0.13.0.md).
