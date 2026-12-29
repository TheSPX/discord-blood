# Security Policy

## Supported versions

| Version | Status |
| --- | --- |
| `v0.15.0-preview` | Published pre-release: application permissions, credential redaction, private storage file permissions and M1-M6 reliability work |
| `v0.14.0-preview` | Current published pre-release (effectful runtime, durable state and background jobs) |
| `v0.13.2-preview` | Previous published pre-release (Blood 0.0.25 toolchain compatibility) |
| `v0.13.1-preview` | Earlier published pre-release |
| `v0.13.0-preview` | Earlier published pre-release |
| Older previews | Unsupported |

The 0.15.0-preview release is built on the `develop/0.15.0` line from `v0.14.0-preview` and published as a GitHub pre-release. It preserves all 635 M5 tests and adds 7 M6 tests (642 total) for application-permission parsing/checks, expanded credential-key redaction, private POSIX storage file permissions, pooled local HTTP connection reuse and async logging accounting; it preserves all 51 benchmarks. The standalone bot preserves 63 tests and adds 8 M6 tests (71 total). It requires Blood 0.0.25. Public API changes are additive. Focused live verification was completed; the measured live REST median latency reduction was 29.7% (v0.14.0 median 276.5 ms vs v0.15.0 median 194.5 ms, n=40 each), while the 500 ms p95 target is not claimed achieved.

The 0.14.0-preview release is built on the published `v0.13.2-preview` pre-release. It keeps all 507 baseline tests and adds 71 additive tests (578 total) for safe command sync, shared rate limits, effectful logging, durable state, effectful handlers, background jobs and effectful event routing. It requires Blood 0.0.25. Public API changes are additive.

## Reporting a vulnerability

Use GitHub's private vulnerability reporting for this repository (Security → Report a vulnerability). If private reporting is unavailable, open a minimal issue asking for a private channel; do not include exploit details, tokens, private server/channel IDs or other sensitive data in a public issue.

Please include:

- the affected version and platform;
- a minimal reproduction or proof of concept;
- the impact and any known preconditions;
- whether the issue affects the SDK, CLI, examples, documentation or release artifacts.

Do not test against production credentials, production guilds or real moderation data. Avoid privacy violations, service disruption and data destruction. Good-faith research that follows this policy and avoids those harms is welcome.

## Security verification

- The v0.15.0-preview release is offline-verified and focused live-verified on Windows x86-64 with Blood 0.0.25: `blood check` ok, `blood lint` 0 findings, **642/642** native SDK tests passing (635 M5 baseline preserved + 7 additive M6 tests), 51 benchmarks preserved, both builds, and standalone bot `blood check` ok, `blood lint` 0 findings, **71/71** native tests (63 preserved + 8 M6 tests). Linux offline verification was not possible in this environment (no WSL, Docker or Linux host); live Linux networking remains unverified.
- **Focused live verification for v0.15.0-preview:** completed in the previously authorized test category `testinglive` with the dedicated test application/token. Controlled RESUME passed for both v0.14.0 and v0.15.0; v0.15.0 pooling reported `dials=1 reuses=10` per 11-request probe; v0.15.0 guided interaction sample n=12 (receipt-to-ack median 323.6 ms, queue wait median 0.415 ms, HTTP duration median 316.3 ms); v0.14.0 guided interaction sample was skipped; journal persistence/restart recovery, async logging/flush, shared rate-limit and unfinished-work probes passed. The sample is small and p95 is not statistically reliable. All 3 temporary test channels and 18 test-created commands were removed; the pre-existing channel and 14 pre-existing commands were preserved; token hits in evidence were 0. See [docs/LIVE-VERIFICATION-0.15.0.md](docs/LIVE-VERIFICATION-0.15.0.md).
- **M6 security review:** reviewed credential isolation, redaction, storage file permissions and failure handling. The token remains environment-only and is not written to files or logs; interaction tokens remain in memory; `LogRecord.redacted()` covers the expanded key set while caller-provided `message` text remains unsanitized; private state/journal/manifest/backup/log files are tightened to owner-only POSIX permissions (`0600`) and permission failures fail closed (`permission failed`); Windows has no POSIX mode bits and the helpers are no-ops there. Application permissions are parsed separately from member permissions and fail closed on missing/malformed/negative/overflowing bitfields. No audited TLS/crypto, HTTP interaction signature verification, OAuth2 command permissions or voice/DAVE support is claimed.
- The 0.14.0-preview release is verified on Windows x86-64 with Blood 0.0.25: `blood check` ok, `blood lint` 0 findings, **578/578** native tests passing, 44 benchmarks, both builds, fresh consumer installation and guided live verification. The 0.13.2-preview live verification record remains historical.
- The 0.13.2-preview toolchain compatibility release is verified on Windows x86-64 with Blood 0.0.25: `blood check` ok, `blood lint` 0 findings, **507/507** native tests passing, 35 benchmarks, both builds, fresh consumer installation and focused live verification. The 0.13.1-preview live verification record remains historical.
- The 0.13.1 hotfix is offline-verified and focused live-verified on Windows x86-64 with Blood 0.0.24: `blood check` ok, `blood lint` 0 findings, and **507/507** native tests passing (492 v0.13.0-preview baseline tests preserved + 15 security regression tests).
- The 15 security regression tests cover component route authorization and route policy preservation, autocomplete parent checks and middleware, sticker multipart injection and audit reasons, structured log redaction, `RestReply` Show redaction and bucket sanitization, terminal sanitization, Gateway transport slot cleanup, REST path and webhook-token validation, cache token-path bypass, bounded collectors and rate-limit attempt observation.
- Guided live verification for 0.14.0-preview: 18 interactions received and acknowledged, 0 failed, 0 expired; measured bot-side receipt-to-callback latency median 420 ms, p95 941 ms; estimated end-to-end latency median 298 ms, p95 804 ms (estimate, not a direct client-side measurement). The first feedback modal submission exposed a modal follow-up edit failure (HTTP 400 because a modal submit's `@original` points at the panel message); the standalone bot fixed this in commit `7451f06` by sending the feedback acknowledgement as an ephemeral follow-up, and the retest passed. Temporary test messages, channels and 18 commands were removed; the pre-existing channel and 14 commands were preserved; token hits in evidence were 0 and interaction tokens were redacted.
- Focused live verification for 0.13.2-preview: 5-minute Gateway stability PASS (`connections=1 ready=1 acks=7 interrupted=false resume_sent=0 resumed=0 close=close_requested completion=stopped`; delivery failures 0; `rate_limited=0`; unfinished 0/0); controlled RESUME PASS (`connections=2 ready=1 interrupted=true resume_sent=1 resumed=1 recovery_acks=2 completion=completed`); representative slash command, button, select menu and modal interactions each ran once with protected REST actions and no duplicates; cleanup complete; token hits 0.
- Focused live verification for 0.13.1-preview: 15-minute Gateway stability PASS (`connections=1 ready=1 acks=22 interrupted=false resume_sent=0 resumed=0 close=close_requested completion=stopped`; delivery failures 0; `rate_limited=0`; unfinished 0/0); controlled RESUME PASS (`connections=2 ready=1 interrupted=true resume_sent=1 resumed=1 recovery_acks=3 completion=completed`); authorized/unauthorized component interactions, module permission checks, ownership, middleware and autocomplete verified; rejected interactions did not run handlers or REST actions; cleanup complete; token hits 0; no existing member roles changed.
- Published source and Windows archives and SHA-256 checksums are available with the release. The focused live verification records are in [docs/LIVE-VERIFICATION.md](docs/LIVE-VERIFICATION.md); the 0.13.0-preview live record remains historical. See [docs/TESTING.md](docs/TESTING.md) and [docs/history/](docs/history/README.md).

## Credential handling

- The bot token is read from the configured environment variable (`DISCORD_BOT_TOKEN` by default). The SDK does not write it to a file or log it.
- The token is sent only in the `Authorization: Bot <token>` header and Gateway IDENTIFY/RESUME frames over TLS. It is not included in interaction callback or webhook-token execution requests.
- `Webhook` and `GroupDmRecipient` Show output redacts tokens; `FileUpload` Show output excludes uploaded bytes; `RestReply` Show output redacts the response body and sanitizes the bucket. Read `RestReply.body` explicitly when needed and do not log it.
- Interaction tokens stay in worker job paths in memory. `Delivery` is not printable, and `RunReport.diagnostics_json` contains counters/classifications only.
- `LogRecord.redacted()` replaces values for credential-like field keys (`token`, `secret`, `authorization`, `password`, `passwd`, `pwd`, `cookie`, `url`, `credential`, `key`, `session`, `bearer`, `signature`, `webhook`, `oauth`, `auth` exact/underscore forms, `authentication`, plus `passphrase`, `certificate`, `private`, `mnemonic`, `recovery`, `verifier`, `assertion`, exact `pin`, `otp`, `totp`, `jwt`, `nonce`, `csrf`, `xsrf`, `seed`, `pkce`). **Caller-provided `message` text is not automatically sanitized**; keep secrets out of `message`. SDK-emitted messages never include tokens.
- On POSIX, private state, journal, manifest, backup and log files are tightened to owner-only permissions (`0600`) through `file_security.blood`; permission failures fail closed (`permission failed`). Windows has no POSIX mode bits and the helpers are no-ops there. `Log.AsyncFile` still requires the caller to fork the worker and call `LogControl.shutdown()` before joining it.
- Raw payload helpers (`Reply.followup_data`, `Reply.edit_original_data`, `DeferredPlan.edit_data`, `Rest.request`, `Rest.request_multipart`, etc.) are the caller's responsibility. Built-in message builders disable automatic mentions with `allowed_mentions: {"parse": []}`; raw payloads must do the same when needed.
- Do not commit `.env` files, tokens, private server/channel IDs, personal filesystem paths, unsanitized logs or local stores. Use the GitHub noreply address for commit author email when possible.

## Authorization and input validation

- Permission checks fail closed: a missing or malformed `member.permissions` reads as 0. Administrator (`1 << 3`) implies every permission.
- Application permissions (`app_permissions`) are parsed separately from member permissions into `Event.app_permissions`; missing, malformed, negative or overflowing bitfields fail closed as 0. `Check.app_permission_all`/`Check.app_permission_any` and `Event.app_has_permission` evaluate the application's computed permissions; Administrator in `app_permissions` implies every application permission. `default_member_permissions` parsing returns 0 for null/missing/malformed command fields.
- `/purge`, `/role`, `/channel` and `/thread` require Manage Messages, Manage Roles, Manage Channels and Create Public Threads respectively at runtime and at registration (`default_member_permissions`).
- Parameterized `ComponentRoute` handlers enforce `require_permission`, route `Check`s, module and route guards, module and route middleware, module failure handlers and `owner_param` before the handler runs. Exact component routes registered with `Client.on` or `CommandModule.component` rely on module guards or handler checks.
- Autocomplete evaluates the parent slash command's permission, guards, `Check`s and middleware before the autocomplete route.
- `Client.interaction_scope` can restrict inbound interactions to one guild/channel; invalid scope IDs fail closed.
- REST paths reject traversal, C0/C1 control characters and backslashes; webhook tokens reject path/query characters; `Rest.get_cached` does not cache `/webhooks/` or `/interactions/` paths; `GatewayTransport.Live` rejects non-Discord or non-`wss://` gateway URLs.
- Duplicate interactions are ignored using a bounded, time-limited record. A deferred command whose acknowledgement is rejected is never executed.
- Worker queues, caches, rate books, tasks, deferred plans, `StateStore` and collector registration are bounded (`MAX_COLLECTORS` = 256). `StateStore` is in-memory only; cleared rows are zeroed.
- `sanitize_terminal` strips C0/C1 controls, DEL, bidi controls, zero-width/format controls and line/paragraph separators, and normalizes invalid UTF-8 while preserving printable Unicode. CLI output sanitizes API-derived text and successful response bodies.

## Dependency and release integrity

- Blood 0.0.26 is required for the current `develop/0.16.0` checkpoint. Blood 0.0.25 is required for the historical `v0.15.0-preview`, `v0.14.0-preview` and `v0.13.2-preview` releases; `v0.13.1-preview` used Blood 0.0.24. The workspace uses official `.Blood` packages pinned in `package.lock`; the historical `vendor/blood-6e78ffe/` snapshot is preserved for reference and attribution and is not part of the workspace build.
- The `v0.15.0-preview` tag is a local annotated release-candidate tag until publication; release-candidate archives and `SHA256SUMS` are prepared locally and verified before publication.
- The SDK, examples and tests are Blood-native and require no external language runtime.
- Source archives exclude binaries, credentials and local stores. Windows packages contain the compiled `bdiscord.exe` and `showcase.exe` binaries, source workspace, documentation, examples and licenses.
- Release artifacts are published with `SHA256SUMS`. Verify checksums before use:
  - PowerShell: `Get-FileHash <file> -Algorithm SHA256`
  - Linux/macOS: `sha256sum -c SHA256SUMS`

## Known limitations

- **TLS/crypto are unaudited:** Blood's `pkg/tls` is pre-alpha. Use an isolated development application and a private guild; do not use production credentials or administrator grants.
- No HTTP interaction signature verification, OAuth2 command permissions or voice/DAVE support is claimed.
- Live verification is Windows x86-64 only; live Linux networking is unverified. GitHub Actions is not currently running for this repository. v0.15.0-preview focused live verification completed with a small v0.15.0 interaction sample (n=12) and no v0.14.0 guided interaction sample; the measured live REST median latency reduction was 29.7% (v0.14.0 median 276.5 ms vs v0.15.0 median 194.5 ms, n=40 each), and the 500 ms p95 target is not claimed achieved. Linux offline verification was not possible in this environment.
- Shard coordination is single-process only: the supervisor accepts at most 64 shards, background scheduling/background workers run only on shard zero, and separate processes have independent IDENTIFY gates, rate-limit books, presence pacing and scheduler state (no cross-process lock, leader election, shared IDENTIFY budget or exactly-once scheduled jobs).
- Caller-provided log messages and raw payloads are not automatically sanitized or mention-limited.
- The 0.14.0-preview guided live run covered Gateway stability, representative authorized interactions, deferred REST-backed ticket flows and the modal follow-up fix; destructive moderation and a successful live warning against a real member were not performed live (stub tests cover them; warning persistence/audit used test data and restart). Unauthorized/permission-denial, autocomplete and module authorization checks were last live-verified for 0.13.1-preview. The 0.13.2-preview and 0.13.1-preview live verification records remain historical.
- Live permission denial was verified in a temporary DM with the authorized user during 0.13.1 verification because the test guild owner has administrator permissions; no roles were changed. The 0.13.2 DM test message was deleted; the DM channel retains pre-existing unrelated messages and could not be deleted by the bot. Live mid-run per-task cancellation was not verified.
- No arbitrary background callbacks or forced termination are provided; scheduled work is declarative and cancellation is cooperative.

## Historical privacy note

The published `v0.13.0-preview` documentation and release assets included a private test category identifier and mixed-encoding documentation. Current documentation redacts the identifier and is valid UTF-8; published releases and Git history were not rewritten or deleted. Some historical merge commits use a personal author email address; future commits should use the GitHub noreply address. Do not repeat private identifiers or personal contact details in issues, pull requests or logs.
