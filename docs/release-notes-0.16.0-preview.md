# Discord Blood v0.16.0-preview

> **Status:** published as the `v0.16.0-preview` GitHub pre-release on top of `v0.15.0-preview`. Built with Blood 0.0.26. M7-B focused live verification was executed on 2026-12-29; live defects were fixed and re-verified offline, and a final focused guided retest against exact corrected implementation `e5cabf5` verified the runtime panel, public/private echo, cooldown, admin panel, confirmation prompt and panel feedback flows. The supervised retest captured counters/latency for runtime-status, echo and cooldown before the operator skipped the remaining steps; remaining steps were confirmed in the earlier guided attempt without final diagnostics. Windows x86-64 offline verification completed; Linux and macOS remain unverified. See [Verification](#verification), [Release artifacts](#release-artifacts), [Known limitations](#known-limitations) and [LIVE-VERIFICATION-0.16.0.md](LIVE-VERIFICATION-0.16.0.md).

Discord Blood is a Discord SDK and bot CLI written entirely in Blood. Version 0.16.0-preview is additive for `v0.15.0-preview` and 0.16.0 M0-M6 applications. Existing public APIs, literals, handlers, `SyncMode` and diagnostics remain source-compatible. Blood 0.0.26 is required.

## Highlights

- **M0-M2 compatibility and API foundations:** compatibility guardrails, bounded credential-safe `ApiError`/`FieldError` parsing, typed JSON helpers, reusable cursor pagination, additive models, REST coverage for users/DMs, guild message search, modern pins, thread options, typed webhooks, invite target users, applications, voice and guild extras.
- **M3/M3.1 commands, interactions and Components V2:** typed application command CRUD, localization/contexts/integration types/permissions/options, Bearer-token REST auth, read-only-by-default safe deployment with explicit write/prune/bulk-replace opt-ins, per-command guild command-permission endpoints (Bearer required for PUT), interaction metadata/resolved data, autocomplete/deferred/follow-up/modal helpers, modern Components V2 builders and raw validation.
- **M4-M5.1 Gateway and developer experience:** typed Gateway events/accessors, intent metadata/filtering, bounded cache with partial-update merge, collector filters/cancellation, `Confirmation`/`InteractionSession`, metadata/help helpers and offline `bdiscord try`/`inspect`/`doctor` simulator.
- **M5.2 simplified command declarations:** opt-in `@derive(bdiscord.Command)` for struct slash commands and enum subcommands/groups, typed option decoding, doc-comment descriptions, choices/constraints/localizations, registration through the existing typed path and eight independently buildable examples.
- **M6 hardening:** runtime enforcement of declared choices/length/numeric bounds, explicit module duplicate registration rejection, direct `LogRecord` Show/JSON redaction, CLI response-body credential redaction, percent-encoded REST traversal rejection, networking assessment and final 57-benchmark baseline.
- **M7-A final offline candidate:** REST path validation now applies traversal checks only to the path component so legitimate encoded query parameters remain usable; command-permission/OAuth2 wording reconciled across docs; CI candidate tag and README badge refreshed; standalone bot upgraded on a separate branch with derived commands, typed options, read-only planning, collectors/confirmation/session, cache/typed events, top-level V2, offline inspect/doctor and automatic help; local source/Windows archives prepared and verified.
- **M7-B focused live verification and fixes:** live 30-minute stability, scheduled announcements, controlled RESUME, REST pooling/latency, isolated synthetic warning/audit persistence and restart recovery were verified. Live testing found that the bot runtime did not dispatch derived SDK commands/confirmation routes and that deferred acknowledgements made ephemeral replies public. Fixed with runtime dispatch and additive `CommandPolicy.defer_ephemeral`/`ComponentRoute.defer_ephemeral` fields plus immediate/deferred-ephemeral bot policies; `AckStrategy` remains source-compatible for exhaustive matches. Added privacy regression coverage for errors, timeouts, queue saturation, failed acknowledgements, modal submissions and follow-ups. Full live record and limitations: [LIVE-VERIFICATION-0.16.0.md](LIVE-VERIFICATION-0.16.0.md).

## Standalone bot integration

The private `blood-guild-bot` repository was upgraded on separate branch `feature/m7a-0.16.0` to the exact corrected implementation; it is preserved separately and is not included in any public release archive:

- Derived `/sdk-echo` typed options/choices and ephemeral visibility; `/sdk-admin cache show` derived subcommand group with permission/cooldown; `/sdk-confirm` Confirmation prompt with owner-bound Confirm/Cancel buttons.
- Read-only deployment planning summary via the simulator stub.
- Offline collector/confirmation/session and Gateway cache/typed-event summaries.
- Top-level Components V2 cache panel; offline `BOT_MODE=inspect`/`doctor` and automatic `help_text()` output.
- Preserved all existing configuration, permissions, panels/modals, preflight, persistent journal state, moderation stubs, tickets, scheduled announcements, logging, shared rate limits and graceful shutdown.
- Offline verification after M7-B fixes: **76 bot-owned tests** (67 prior preserved + 6 M7-A integration tests + 3 M7-B runtime/simulator regressions), check ok, lint 0 findings, build ok.

## Verification

| Check | Result |
| --- | --- |
| `blood check` SDK/CLI/showcase/benchmarks/tours and all eight `examples/m52-*` | `ok: check` |
| `blood lint` same set | `0 lint findings` |
| `blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello` | `picked=736 executed=736 passed=736 failed=0 skipped=0 refused=0` (all 729 M7-A tests preserved + 7 M7-B privacy/reply regressions) |
| Benchmarks | **57** preserved; final baseline `docs/performance-baseline-0.16.0-m6.json` |
| Eight M5.2 examples | All check/lint/build/run offline; `m52-help` test passes |
| CLI/showcase/simulator | Built; `bdiscord 0.16.0`; `showcase --demo` exit 0; `try`/`inspect`/`doctor` verified |
| Standalone bot | **76/76** bot-owned tests, check ok, lint 0, build ok; existing 67 preserved; pinned to corrected candidate tag |
| Independent consumer | **9/9** tests, check ok, lint 0, build/run ok; pinned to corrected candidate tag |
| Exhaustive `AckStrategy` consumer | Compiles and runs `compat-ok` against both baseline and corrected candidate; enum variants unchanged |
| Linux x86-64 offline | Not performed: no WSL/Docker/bash/Linux host; GitHub Actions blocked by existing billing restriction |
| Live Discord verification | M7-B executed: 30-minute stability, announcements, RESUME, REST pool/latency, synthetic warning/audit persistence, restart recovery and cleanup verified. Live defects found/fixed. Final guided retest against `e5cabf5` verified runtime-status, public/private echo, cooldown, admin panel, confirm/cancel and panel feedback responses; supervised counters/latency captured for runtime-status, echo and cooldown (`ack_succeeded=7 ack_failed=0 jobs_completed=7 jobs_failed=0 cooldown_denied=1 duplicates=0 expired=0`). Remaining interactive steps were skipped by the operator in the supervised retest. See [LIVE-VERIFICATION-0.16.0.md](LIVE-VERIFICATION-0.16.0.md) |

## Release artifacts

Published in the `v0.16.0-preview` GitHub pre-release:

- `discord-blood-0.16.0-preview-source.zip` - source tree, no binaries, credentials or local stores.
- `discord-blood-0.16.0-preview-source.tar.gz` - source tree in tar.gz form.
- `discord-blood-0.16.0-preview-windows-x86_64.zip` - Windows x86-64 `bdiscord.exe`, `showcase.exe`, source workspace, docs, examples, licenses and `PACKAGE-README.txt`.
- `SHA256SUMS` and `SHA256SUMS.txt` - SHA-256 checksums for the three archives.

The archives were regenerated from the final published tree and verified by fresh extraction before upload. Verify checksums from the directory containing `SHA256SUMS`:

- PowerShell: `Get-FileHash <file> -Algorithm SHA256`
- Linux/macOS: `sha256sum -c SHA256SUMS`

## Known limitations

- **Final guided retest scope:** the supervised retest captured counters/latency for `/runtime-status`, public/private `/sdk-echo` and cooldown; the operator asked to skip `/sdk-admin`, `/sdk-confirm` and `/panel` after those steps. Those remaining steps were confirmed in the earlier guided attempt (responses and public/private visibility) but that attempt's process ended before final diagnostics were captured. Deterministic effectful-runtime/simulator tests cover all steps.
- **Synthetic warning coverage only:** the operator skipped live `/warn`; warning/audit persistence was verified with isolated synthetic data only. No destructive live moderation verification was performed.
- **REST latency sample is small:** n=30 per version; the v0.16 median was 2.9% slower in this run. No performance improvement or 500 ms p95 objective is claimed achieved.
- **Linux/macOS unverified:** Linux offline execution was unavailable on this host (no WSL, Docker, bash/sh, QEMU or Multipass) and macOS is unverified; GitHub Actions remains blocked by the existing billing restriction. Reproducible procedure in [PLATFORM-SUPPORT.md](PLATFORM-SUPPORT.md).
- **TLS/crypto unaudited:** Blood `pkg/tls` and crypto remain pre-alpha. No audited TLS/crypto, HTTP interaction signature verification or voice/DAVE support is claimed.
- **OAuth2 command permissions:** per-command guild command-permission REST endpoints are implemented and offline-tested; `Rest.edit_command_permissions` requires a caller-supplied Bearer token and documents `applications.commands.permissions.update`. OAuth2 authorization flows, token acquisition/refresh and local scope verification are not implemented; the batch edit-permissions endpoint is disabled by Discord.
- **Derive limits:** context-menu/entry-point derivation, `Mentionable` mapping, autocomplete callback generation and nested attribute-list syntax are not implemented.
- **Platform/runtime limits:** POSIX private modes are no-ops on Windows; cross-process shard coordination, leader election and exactly-once scheduled jobs are not provided; Gateway WebSocket compression is unsupported.
- **No v0.17.0 work:** no v0.17.0 changes are included.
