# 0.16.0 M6 hardening checkpoint

Date: 2026-12-29. Baseline: `develop/0.16.0` at `d799955` (M5.2), Blood 0.0.26, Windows x86-64. M6 is an offline release-candidate hardening pass; no authenticated Discord operations, publication, pushes, release tags, billing/account changes, repository security-setting changes or upstream compiler changes were performed. M7 has not started.

## Phase 1 — M5.2 derive follow-up

Confirmed and corrected:

- **Derived runtime constraints were schema-only.** `from_context` validated types but did not enforce declared choices, string lengths or numeric bounds. Generated decoders now enforce choices, `min_length`/`max_length`, and `min`/`max` for string, integer and number options and return `CommandError.validation` errors. The deriver passes constraints through the additive `CommandOptionRules` struct and `command_option_rules` helper; existing generated signatures are unchanged.
- **Module duplicate registration was delayed until mount.** `CommandModule.command_spec_typed` now rejects a duplicate slash command immediately, sets the module invalid and returns `"duplicate slash command"`, matching the client path.
- **Mentionable mapping:** no dedicated `Mentionable` value type exists in the SDK; `COMMAND_OPTION_MENTIONABLE` remains available through the existing `ApplicationCommandOption`/`SlashBuilder` APIs. Mapping a new public type was deferred as a larger API change.
- **Autocomplete integration:** the `autocomplete: true` schema flag was already implemented. M6 verified that existing `Client.on("autocomplete", ...)` routes still evaluate the derived parent command's permission, checks and middleware; callback generation remains intentionally not derived.

Verified with new tests:

- Generated schema for a derived command with permission, NSFW, DM permission, contexts, integration types, localizations, choices, length/numeric bounds and autocomplete matches the equivalent manually declared `ApplicationCommandSpec` byte-for-byte after `build()`.
- Required and optional options, missing required options, malformed numbers, invalid choices, length bounds and numeric bounds.
- Duplicate client and module registration, invalid cooldown policy rejection, permission/middleware/cooldown enforcement and autocomplete parent checks.
- Enum subcommand groups through script `"subcommand"` simulation.
- Existing compile-time refusal checks (unsupported types, missing descriptions, invalid choices/bounds, mixed subcommands/groups, nested groups) remain in the M5.2 verification record.

## Phase 2 — Defensive security review

Confirmed and corrected:

- **`LogRecord` direct printing/serialization could expose credential fields.** `LogRecord` previously derived `Show` and `LogRecord.json` serialized fields without redacting unless the caller first called `redacted()`. `Show` now renders redacted fields and `LogRecord.json` redacts credential-like keys while preserving the existing allocation profile of the common `record.redacted().json()` path.
- **CLI response bodies were terminal-sanitized but not credential-redacted.** Added public `redact_sensitive_text` (terminal sanitization plus existing `Bot`/`Bearer`/`token=`/authorization-header/webhook-path redaction) and used it for CLI error and success response bodies.
- **Percent-encoded REST traversal could bypass raw `..` checks.** `valid_rest_path` now rejects `%2e`/`%2E`, `%2f`/`%2F`, `%5c`/`%5C` and `%00` escapes in addition to raw traversal, control characters, backslashes and double slashes.

Reviewed without new defects found in existing controls:

- Bot token remains environment-only (`DISCORD_BOT_TOKEN` by default) and is sent only as `Authorization: Bot ...` or Gateway IDENTIFY/RESUME over TLS; it is not written to files or logs by the SDK.
- Interaction and webhook-token paths omit Authorization; `RestReply` Show redacts bodies and sanitizes bucket/scope; `ApiError`, `Webhook`, `WebhookInfo` and `GroupDmRecipient` Show outputs redact token values.
- `Rest.get_cached` does not cache webhook/interaction paths; upload builders enforce file count/size, names, content types, boundary collisions and total request size.
- Terminal sanitization strips C0/C1, DEL, bidi, zero-width/format and line/paragraph separator controls.
- Simulator paths use stubbed HTTP/clock services and accept no network/token; doctor reads only env-presence booleans.
- Examples and tracked documentation contain no real credentials, private IDs or committed binaries/stores; synthetic fixture strings are used.
- POSIX private file mode helpers remain owner-only (`0600`) with fail-closed behavior; Windows remains a documented no-op.

This is an internal defensive review, not an independent security audit. Blood TLS/crypto remain unaudited.

## Phase 3 — Reliability hardening

Existing regression coverage remains in place for Gateway reconnect/RESUME, heartbeat priority/deadlines, shared rate-limit reservations, worker shutdown, queue saturation, collectors, interaction sessions, cache partial updates/eviction, async logging rotation/accounting, journal recovery/migration, scheduler cancellation/persistence and single-process shard supervision.

M6 adds bounded offline checks for:

- 100 concurrent rate-limit reservation attempts against a bucket of 3: exactly 3 grants, 97 denied with waits, ambiguous completion releases in-flight reservations without refunding capacity.
- Maximum 256 collectors with retained data: expiry sweep clears retained ids/texts/keys and cancellation marks all collectors cancelled.
- Credential-free derived-command simulation with a synthetic token environment; `try`, `inspect` and `doctor` outputs do not contain the token value.
- Existing async-log accounting stress (1,000-record burst), duplicate interaction protection, queue saturation, cooperative shutdown, journal interrupted-tail recovery and backup recovery tests remain passing.

No assertions were weakened.

## Phase 4 — Blood 0.0.26 networking assessment

See [NETWORKING-0.0.26-ASSESSMENT.md](NETWORKING-0.0.26-ASSESSMENT.md). An isolated loopback package verified both `http.Client.Reactor` with `max_in_flight` and `http.Client.ReactorWithTls` with `http.ClientTls.Native`; each reused one keep-alive connection (`dials=1`, `reuses=1`). The SDK continues to use its existing single-request `http.Client` transport and optional pooled reactor; no replacement was made because no correctness or measurable benefit was demonstrated. TLS/crypto remain unaudited.

## Phase 5 — Cross-platform verification

Linux x86-64 offline execution was not available: the host is Windows 11 x86-64 with no WSL distribution, Docker, bash/sh, QEMU or Multipass, and GitHub Actions remains blocked by the existing billing restriction. See [PLATFORM-SUPPORT.md](PLATFORM-SUPPORT.md) for the exact blocker, supported-platform matrix and reproducible Linux verification procedure. No Linux support is claimed from source review alone.

## Phase 6 — Performance verification

Raw final baseline: [`performance-baseline-0.16.0-m6.json`](performance-baseline-0.16.0-m6.json). Environment: Windows x86-64, Blood 0.0.26, `blood bench apps/bdiscord-bench apps/bdiscord-bench-effect apps/bdiscord-bench-scheduler --samples 10 --min-ms 200 --json`, three runs.

- All 57 benchmarks preserved.
- M5.2 (`a65abfe`) versus pre-M5.2 (`e7b345a`) on Blood 0.0.26, alternating three pairs: pair medians **+1.82%**, **-0.90%**, **+0.66%**; three-run per-benchmark median **+0.06%** (28 faster, 27 slower). Allocations unchanged except the prior `bench_log_file_append` floating rounding difference. This indicates no measurable M5.2 overhead beyond noise.
- M6 versus M5.2: median **+2.34%** (18 faster, 39 slower), with host variance visible; allocations unchanged apart from the same floating rounding difference. The derived-command dispatch path now performs declared choice/bound validation, so its higher median is a correctness cost rather than an unexplained regression.
- Cross-toolchain reference against the recorded `v0.15.0-preview` 51-benchmark baseline: median **-4.17%** on 51 common benchmarks (36 faster, 15 slower). This mixes Blood 0.0.25/0.0.26 and host conditions and is not claimed as an SDK speed improvement.
- A later post-refactor full-suite rerun was host-load affected (about 2x slower on unchanged benchmarks, 100% CPU observed) and is not used. Targeted post-refactor runs kept allocation counts unchanged but timings were unstable. The committed baseline is the earlier three-run M6 candidate run.
- Benchmark RSS medians: pre-M5.2 4,444,160 bytes; M5.2 4,423,680; M6 4,448,256. M6 executable sizes: `bdiscord.exe` 5,747,712 bytes; `showcase.exe` 4,739,072 bytes. No performance improvement is claimed from noisy measurements.

## Verification summary

- `blood check` across SDK, CLI, showcase, benchmarks and all workspace examples: ok.
- `blood lint` same set: 0 findings.
- SDK tests: **727/727** (718 M5.2 baseline preserved + 9 M6 tests).
- Benchmarks: **57** preserved.
- Examples: all eight `examples/m52-*` verified offline; other workspace examples and tours verified.
- Standalone bot: 67/67 bot-owned tests, check/lint/build verified against the M6 candidate.
- Independent consumer: 9/9 tests, check/lint/build/run verified against the M6 candidate.
- CLI/showcase/simulator builds verified; version reports `0.16.0`.
- No authenticated Discord operations, publication, pushes, release tags, billing/security-setting changes or upstream compiler changes.

## Remaining limitations

- No independent security audit or audited cryptography/TLS; no HTTP interaction signature verification or voice/DAVE support. Per-command guild application-command permission REST endpoints (`Rest.guild_command_permissions`, `Rest.command_permissions`, `Rest.edit_command_permissions`) are implemented and offline-tested; the PUT requires a caller-supplied Bearer token with documented `applications.commands.permissions.update` scope. OAuth2 authorization flows, token acquisition/refresh and local scope verification are not implemented; the batch edit-permissions endpoint is disabled by Discord and not implemented; no live verification was performed.
- Linux/macOS offline and live verification remain unperformed; Windows live verification is historical (v0.15.0-preview) and was not repeated.
- Gateway WebSocket compression remains unsupported.
- Derive API still does not derive context-menu/entry-point commands, `Mentionable` mapping, autocomplete callbacks or nested attribute-list syntax.
- Cross-process shard coordination, leader election and exactly-once scheduled jobs remain unsupported; coordination is single-process only.
- M7/release publication has not started.
