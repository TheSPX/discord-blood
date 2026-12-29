# Discord Blood v0.16.0-preview - M7-A offline release candidate

> **Status:** unpublished local release candidate on `develop/0.16.0`, built with Blood 0.0.26. No release tag, publication, push or authenticated Discord operation has been performed. Windows x86-64 offline verification completed; Linux x86-64 and live verification remain pending. Documentation and artifacts remain in release-candidate status until publication is explicitly authorized.

Discord Blood is a Discord SDK and bot CLI written entirely in Blood. The v0.16.0-preview candidate is additive for `v0.15.0-preview` and 0.16.0 M0-M6 applications. Existing public APIs, literals, handlers, `SyncMode` and diagnostics remain source-compatible. Blood 0.0.26 is required.

## Highlights

- **M0-M2 compatibility and API foundations:** compatibility guardrails, bounded credential-safe `ApiError`/`FieldError` parsing, typed JSON helpers, reusable cursor pagination, additive models, REST coverage for users/DMs, guild message search, modern pins, thread options, typed webhooks, invite target users, applications, voice and guild extras.
- **M3/M3.1 commands, interactions and Components V2:** typed application command CRUD, localization/contexts/integration types/permissions/options, Bearer-token REST auth, read-only-by-default safe deployment with explicit write/prune/bulk-replace opt-ins, per-command guild command-permission endpoints (Bearer required for PUT), interaction metadata/resolved data, autocomplete/deferred/follow-up/modal helpers, modern Components V2 builders and raw validation.
- **M4-M5.1 Gateway and developer experience:** typed Gateway events/accessors, intent metadata/filtering, bounded cache with partial-update merge, collector filters/cancellation, `Confirmation`/`InteractionSession`, metadata/help helpers and offline `bdiscord try`/`inspect`/`doctor` simulator.
- **M5.2 simplified command declarations:** opt-in `@derive(bdiscord.Command)` for struct slash commands and enum subcommands/groups, typed option decoding, doc-comment descriptions, choices/constraints/localizations, registration through the existing typed path and eight independently buildable examples.
- **M6 hardening:** runtime enforcement of declared choices/length/numeric bounds, explicit module duplicate registration rejection, direct `LogRecord` Show/JSON redaction, CLI response-body credential redaction, percent-encoded REST traversal rejection, networking assessment and final 57-benchmark baseline.
- **M7-A final offline candidate:** REST path validation now applies traversal checks only to the path component so legitimate encoded query parameters remain usable; command-permission/OAuth2 wording reconciled across docs; CI candidate tag and README badge refreshed; standalone bot upgraded on a separate branch with derived commands, typed options, read-only planning, collectors/confirmation/session, cache/typed events, top-level V2, offline inspect/doctor and automatic help; local source/Windows archives prepared and verified.

## Standalone bot integration

The private `blood-guild-bot` repository was upgraded on separate branch `feature/m7a-0.16.0` to the exact local candidate tag (not published):

- Derived `/sdk-echo` typed options/choices and ephemeral visibility; `/sdk-admin cache show` derived subcommand group with permission/cooldown; `/sdk-confirm` Confirmation prompt with owner-bound Confirm/Cancel buttons.
- Read-only deployment planning summary via the simulator stub.
- Offline collector/confirmation/session and Gateway cache/typed-event summaries.
- Top-level Components V2 cache panel; offline `BOT_MODE=inspect`/`doctor` and automatic `help_text()` output.
- Preserved all existing configuration, permissions, panels/modals, preflight, persistent journal state, moderation stubs, tickets, scheduled announcements, logging, shared rate limits and graceful shutdown.
- Offline verification: **73 bot-owned tests** (67 prior preserved + 6 M7-A integration tests), check ok, lint 0 findings, build ok.

## Verification

| Check | Result |
| --- | --- |
| `blood check` SDK/CLI/showcase/benchmarks/tours and all eight `examples/m52-*` | `ok: check` |
| `blood lint` same set | `0 lint findings` |
| `blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello` | `picked=729 executed=729 passed=729 failed=0 skipped=0 refused=0` (727 M6 baseline preserved + 2 M7-A regressions) |
| Benchmarks | **57** preserved; final baseline `docs/performance-baseline-0.16.0-m6.json` |
| Eight M5.2 examples | All check/lint/build/run offline; `m52-help` test passes |
| CLI/showcase/simulator | Built; `bdiscord 0.16.0`; `showcase --demo` exit 0; `try`/`inspect`/`doctor` verified |
| Standalone bot | **73/73** bot-owned tests, check ok, lint 0, build ok; existing 67 preserved |
| Independent consumer | **9/9** tests, check ok, lint 0, build/run ok |
| Linux x86-64 offline | Not performed: no WSL/Docker/bash/Linux host; GitHub Actions blocked by existing billing restriction |
| Live Discord verification | Not performed for M7-A; see [LIVE-VERIFICATION-0.16.0-PLAN.md](LIVE-VERIFICATION-0.16.0-PLAN.md) |

## Release artifacts

Prepared locally in the release-candidate directory (not published):

- `discord-blood-0.16.0-preview-source.zip` - source tree, no binaries, credentials or local stores.
- `discord-blood-0.16.0-preview-source.tar.gz` - source tree in tar.gz form.
- `discord-blood-0.16.0-preview-windows-x86_64.zip` - Windows x86-64 `bdiscord.exe`, `showcase.exe`, source workspace, docs, examples, licenses and `PACKAGE-README.txt`.
- `SHA256SUMS` and `SHA256SUMS.txt` - SHA-256 checksums for the three archives.

Verify checksums from the directory containing `SHA256SUMS`:

- PowerShell: `Get-FileHash <file> -Algorithm SHA256`
- Linux/macOS: `sha256sum -c SHA256SUMS`

## Known limitations and release blockers

- **No authenticated live verification for 0.16.0:** requires explicit authorization for the prepared live plan; no destructive moderation or deliberate rate-limit triggering.
- **Linux/macOS unverified:** Linux offline execution unavailable on this host; reproducible procedure in [PLATFORM-SUPPORT.md](PLATFORM-SUPPORT.md).
- **TLS/crypto unaudited:** Blood `pkg/tls` and crypto remain pre-alpha. No audited TLS/crypto, HTTP interaction signature verification or voice/DAVE support is claimed.
- **OAuth2 command permissions:** per-command guild command-permission REST endpoints are implemented and offline-tested; `Rest.edit_command_permissions` requires a caller-supplied Bearer token and documents `applications.commands.permissions.update`. OAuth2 authorization flows, token acquisition/refresh and local scope verification are not implemented; the batch edit-permissions endpoint is disabled by Discord.
- **Derive limits:** context-menu/entry-point derivation, `Mentionable` mapping, autocomplete callback generation and nested attribute-list syntax are not implemented.
- **Platform/runtime limits:** POSIX private modes are no-ops on Windows; cross-process shard coordination, leader election and exactly-once scheduled jobs are not provided; Gateway WebSocket compression is unsupported.
- **No M7-B publication:** no release tag, push, publication or v0.17.0 work was performed.
