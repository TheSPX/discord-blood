# Live verification plan - Discord Blood v0.16.0-preview M7-A/M7-B

> **Status:** executed for M7-B on 2026-12-29 (UTC) in the dedicated test application/guild and authorized `testinglive` category. Results, fixes and limitations are recorded in [LIVE-VERIFICATION-0.16.0.md](LIVE-VERIFICATION-0.16.0.md). No publication was performed. Do not use production credentials, production guilds or real moderation data.

## Objectives and hard safety rules

- Verify Gateway READY/heartbeat stability, controlled reconnect/RESUME, derived slash commands, permissions/cooldowns, automatic help, buttons/selects/modals/ephemeral responses, confirmation/collector workflows, ticket ownership/closure, persistent configuration/restart recovery, scheduled announcements, structured logging/redaction, REST pooling/latency, acknowledgement latency, resource counters and graceful Ctrl-C shutdown.
- Preserve all pre-existing channels, commands, roles and members. Create only explicitly recorded test resources and delete only those in cleanup.
- No destructive moderation (`/kick`, `/ban` live mutations), no deliberate rate-limit triggering, no billing/account/security-setting changes.
- Never print or write the token. Use `DISCORD_BOT_TOKEN` from the process environment only. Evidence must have token hits 0.
- Keep all live state/log files in a temporary directory outside the repository.
- Stop and clean up on any unexpected failure.

## Prepared harness

`tools/live/m7a-live-harness.ps1` prepares and automates the non-user parts:

- `preflight`: checks required environment variable presence (never values), toolchain, built binaries and offline artifacts; prints a redacted summary.
- `prepare`: verifies bot identity, guild and authorized category; snapshots existing guild commands, channels, roles and members to a local baseline file; creates temporary interaction and announcement channels inside the authorized category and records them in the run manifest.
- `register`: inspects bot command schemas offline, registers only missing test commands through the guild application-command endpoint, skips existing name/type collisions (including `/help` if present), records created command IDs in the run manifest, and never edits/deletes pre-existing commands. (Run only after authorization.)
- `stability`: starts the bot with `BOT_MODE=run` for a 30-minute session using the temporary channels and isolated state/log files, captures stdout/stderr and the async log, sends Ctrl-C at the end, and records `run:`/`run_diagnostics:` lines and log stats.
- `guided`: starts the bot for the shorter guided session in the temporary interaction channel, prints the exact checklist of user interactions, waits for the operator to press Enter after interactions, then sends Ctrl-C and records diagnostics/logs.
- `cleanup`: stops any recorded bot process, deletes only IDs recorded as test-created in the run manifest plus discovered ticket channels inside the authorized category that were absent from the baseline, then compares post-cleanup commands/channels/roles/members with the baseline and reports differences. It never deletes pre-existing resources.
- `report`: scans all run evidence for exact token hits (must be 0) and summarizes manifest/evidence paths.
- HTTP helper normalizes JSON list responses and handles a bounded Discord 429 response by waiting for the advertised retry interval before retrying (maximum 5 retries); command creation is paced. No deliberate rate-limit triggering is performed.

The harness uses only explicit environment variables; it never embeds a token or guild/channel ID. The user performs only the Discord client interactions listed below.

## Environment variables (set in the authorized shell, not committed)

- `DISCORD_BOT_TOKEN` - dedicated test bot token.
- `DISCORD_APPLICATION_ID` - dedicated test application id.
- `BOT_GUILD_ID` - isolated test guild id.
- `BOT_AUTHORIZED_CATEGORY_ID` - previously authorized `testinglive` category; temporary interaction/announcement/ticket channels are created inside it.
- `BOT_WELCOME_CHANNEL_ID` - test welcome channel (if welcome enabled).
- `BOT_TICKET_CATEGORY_ID` - set by the harness from the authorized category.
- `BOT_STATE_PATH`, `BOT_LOG_PATH` - temporary run files (harness sets defaults under `%TEMP%`).
- `BOT_LIVE_TEST_USER_ID` - the authorized real user who will perform interactions.
- `BOT_LIVE_SECOND_USER_ID` - optional second test user without Manage Server for denial checks.
- `BLOOD_BOT_BINARY` - path to the built M7-A standalone bot executable used for `inspect` command definitions and live sessions.

## Phase A - offline preflight (no token needed)

Completed at M7-A/M7-B: SDK check/lint, 736 tests (729 baseline preserved + 7 M7-B regressions), 57 benchmarks, eight examples, CLI/showcase/simulator, standalone bot 76 tests, independent consumer 9/9. Re-run before publication:

```sh
blood check apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench apps/bdiscord-bench-effect apps/bdiscord-bench-scheduler examples/commands-tour examples/m52-ping examples/m52-user-info examples/m52-options examples/m52-moderation examples/m52-panel examples/m52-workflow examples/m52-groups examples/m52-help
blood lint apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench apps/bdiscord-bench-effect apps/bdiscord-bench-scheduler examples/commands-tour examples/m52-ping examples/m52-user-info examples/m52-options examples/m52-moderation examples/m52-panel examples/m52-workflow examples/m52-groups examples/m52-help
blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello
```

## Phase B - prepare and register (authorized only)

```powershell
pwsh tools/live/m7a-live-harness.ps1 preflight
pwsh tools/live/m7a-live-harness.ps1 prepare
pwsh tools/live/m7a-live-harness.ps1 register
```

Harness records baseline command/channel/role/member IDs and created test-command IDs in a local manifest. Verify `GET /applications/{app}/guilds/{guild}/commands` baseline was not modified by prepare; register only adds missing test commands and records them.

## Phase C - 30-minute stability session

Run with the bot built from the M7-A candidate, runtime mode, dry-run false, `GUILD_MEMBERS` only if welcome is enabled, `BOT_ANNOUNCEMENT_INTERVAL_MS=60000`, initial delay 5000 ms, async log queue configured, journal state in the temporary directory.

```powershell
pwsh tools/live/m7a-live-harness.ps1 stability
```

During the session:

1. Wait for READY and observe heartbeats/acks for 30 minutes.
2. Controlled reconnect/RESUME: use the harness/probe or restart the network connection briefly (no destructive gateway action); confirm `resume_sent=1`, `resumed=1`, `recovered=true`, no duplicate interactions and unfinished work 0.
3. Confirm scheduled announcements arrive in the test announcement channel at the configured interval; no other channel receives them.
4. Confirm journal state, async log accounting (`attempted`, `written`, `dropped`, `queued`, `in_flight`) and structured redaction (token hits 0).
5. At 30 minutes the harness sends Ctrl-C; verify graceful `completion=stopped`, `close=close_requested`, `unfinished_jobs=0`, `unfinished_acks=0`, `unfinished_effect_jobs=0`, `unfinished_background_jobs=0`, and logs flushed.

## Phase D - guided interaction session (10-15 minutes)

```powershell
pwsh tools/live/m7a-live-harness.ps1 guided
```

Perform only these Discord client interactions in the test interaction channel:

1. `/help` - automatic help panel includes derived commands; `/about` - scope/safety; `/runtime-status`.
2. `/sdk-echo user:@TestUser note:hello visibility:Public`; then `/sdk-echo user:@TestUser visibility:Private`; repeat quickly to observe the 3 s cooldown.
3. As a user with Manage Server: `/sdk-admin cache show limit:2`; as a user without it: confirm permission denial. Use a second test user where available.
4. `/sdk-confirm` - click Confirm and Cancel; verify owner-bound buttons and ephemeral replies.
5. `/panel` - Refresh, select topic, Feedback modal open/submit, Close; verify Components V2 and ephemeral responses.
6. `/ticket-open subject:M7A live ticket` - verify channel created in test category; repeat to verify duplicate prevention; `/ticket-close channel:#ticket-...` as owner; verify ownership denial with another user if available; verify audit/warnings state.
7. `/warn user:@TestUser reason:M7A live warning` (non-destructive state/audit only), `/warnings user:@TestUser`, `/audit`. Do not run live kick/ban.
8. Collector/confirmation workflow: offline regression covers collector matching/expiry/session ownership; live confirmation is covered by `/sdk-confirm`; optionally run the prepared collector probe in the test channel (send one message as the authorized user) and verify one match/complete then cleanup.
9. `/config-show` and `/config-welcome`/`/config-announcement`/`/config-ticket` only against test channel/category IDs; verify restart recovery.
10. Restart the bot once during the guided session (or use the harness restart step) and verify persistent configuration, warnings/audit and ticket state survive; verify no duplicate scheduled announcements.
11. Verify structured log contains ticket/warning/announcement records, no token or interaction token, and diagnostics counters are identifier-free.

At the end press Enter in the harness; it sends Ctrl-C and records the report.

## Phase E - metrics and evidence

Record:

- Gateway: `connections`, `ready`, `acks`, `resume_sent`, `resumed`, `interrupted`, `recovered`, `recovery_acks`, `completion`, `close`.
- Delivery/workers: acknowledgements succeeded/failed, deliveries succeeded/failed, rate_limited (expected 0; no deliberate triggering), queue_saturated, expired_jobs, duplicate_interactions, unfinished jobs/acks.
- Effect/background: jobs enqueued/completed/failed/timed_out/cancelled, rest confirmed success/failure/ambiguous/not_sent, background scheduled/started/completed/skipped/failed/ambiguous/cancelled, unfinished counts.
- Ack latency: queue wait and HTTP duration samples/median/p95, pool `dials`/`reuses`/`idle`/`active`.
- REST pooling/latency: alternating same-host probes (`GET /users/@me`) with v0.15.0-preview only if an authorized comparison build is available; record median/p95 and sample size honestly.
- Logging: `attempted`, `filtered`, `enqueued`, `written`, `dropped`, `rejected`, `failed`, `queued`, `in_flight`, last_error; redaction checks.
- Resource observations: process memory/RSS, handle count, thread count where available; no forced termination.
- Token-hit count in all evidence: must be 0.
- Cleanup: all test-created commands/channels deleted; pre-existing commands/channels/roles/members preserved with unchanged IDs.

## Phase F - cleanup and report

```powershell
pwsh tools/live/m7a-live-harness.ps1 cleanup
pwsh tools/live/m7a-live-harness.ps1 report
```

Do not claim live verification complete unless cleanup reports no unexpected baseline differences and token hits are 0. Record results in `docs/LIVE-VERIFICATION-0.16.0.md` (not created until an authorized run actually occurs).

## Authorization gate

Phases B-F were explicitly authorized for the dedicated test application and `testinglive` category and executed for M7-B. The release was subsequently published as the `v0.16.0-preview` GitHub pre-release; no v0.17.0 work is included. See [LIVE-VERIFICATION-0.16.0.md](LIVE-VERIFICATION-0.16.0.md) for actual results and the remaining live-retest limitation.
