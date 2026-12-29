<p align="center">
  <img src="apps/bdiscord/assets/dblood.png" width="160" alt="Discord Blood logo">
</p>

<h1 align="center">Discord Blood</h1>

<p align="center">
  <strong>A Discord SDK and bot CLI written entirely in Blood.</strong><br>
  REST, Gateway, slash commands, components, modals, collectors, moderation and deterministic offline tests.
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-yellow.svg?style=flat-square" alt="License: MIT"></a>
  <a href="https://github.com/anomalyco/blood/releases/tag/v0.0.26"><img src="docs/assets/badges/blood-0.0.26.svg" alt="Blood 0.0.26"></a>
  <a href="CHANGELOG.md"><img src="docs/assets/badges/version-v0.16.0-preview-candidate.svg" alt="Version v0.16.0-preview release candidate (unpublished)"></a>
  <a href="docs/TESTING.md"><img src="https://img.shields.io/badge/native%20tests-727%20passing-brightgreen.svg?style=flat-square" alt="727 native tests passing"></a>
  <a href="docs/TESTING.md"><img src="https://img.shields.io/badge/verified-Windows%20x86--64-lightgrey.svg?style=flat-square" alt="Verified on Windows x86-64"></a>
</p>

<p align="center">
  <a href="docs/INSTALL.md">Install</a> Â·
  <a href="docs/QUICKSTART.md">Quickstart</a> Â·
  <a href="docs/API.md">API</a> Â·
  <a href="docs/ARCHITECTURE.md">Architecture</a> Â·
  <a href="docs/COMPATIBILITY.md">Compatibility</a> Â·
  <a href="docs/TESTING.md">Testing</a> Â·
  <a href="docs/history/README.md">History</a> Â·
  <a href="SECURITY.md">Security</a> Â·
  <a href="CONTRIBUTING.md">Contributing</a> Â·
  <a href="CHANGELOG.md">Changelog</a>
</p>

> [!NOTE]
> **Release status:** `v0.15.0-preview` is the current published pre-release, adding acknowledgement metrics, atomic rate-limit reservations, an append-only journal state backend, non-blocking structured logging, single-process shard supervision, application permissions, broader credential redaction and private storage file permissions. The unpublished `develop/0.16.0` M0-M7-A/M7-B release candidate adds bounded structured API errors, reusable cursor pagination, expanded REST coverage, typed application commands/permissions, hardened read-only-by-default safe deployment, interaction metadata/resolved data, modern Components V2 builders/validation, typed Gateway events/intents/cache, collector/developer APIs, the offline `try`/`inspect`/`doctor` simulator, opt-in derive-based simplified command declarations, M6/M7-A security/reliability/compatibility/performance/platform hardening and M7-B live-verification fixes for derived-command dispatch and private deferred replies; it preserves all 729 M7-A tests and adds 7 privacy/reply regressions (**736 total**), preserves all 57 benchmarks, and brings the standalone bot to **76 bot-owned tests**. M7-B focused live verification was executed on 2026-12-29 with live defects fixed and re-verified offline, followed by a final focused guided retest against corrected candidate `e5cabf5`. Focused live verification for `v0.15.0-preview` remains recorded (measured live REST median latency reduction 29.7%, v0.14.0 median 276.5 ms vs v0.15.0 median 194.5 ms, n=40 each; the 500 ms p95 target is not claimed achieved). Linux offline verification was not possible in this environment and live Linux networking remains unverified. See the [0.16.0 release notes](docs/release-notes-0.16.0-preview.md), [0.15.0 release notes](docs/release-notes-0.15.0-preview.md), [live verification record](docs/LIVE-VERIFICATION-0.15.0.md), [0.16.0 live plan](docs/LIVE-VERIFICATION-0.16.0-PLAN.md), [changelog](CHANGELOG.md), [testing record](docs/TESTING.md), [0.0.26 migration record](docs/MIGRATION-0.0.26.md), [M5.2 command declarations](docs/M5.2-COMMAND-DECLARATIONS.md), [M6 hardening](docs/M6-HARDENING.md), [threat model](docs/THREAT-MODEL.md) and [platform support](docs/PLATFORM-SUPPORT.md) for results and known limitations.

Discord Blood is a Blood-native SDK for building Discord bots and tools. It provides typed slash commands, Components V2 panels, modals, collectors, REST and Gateway clients, bounded workers, structured logging, scheduled tasks and management/moderation helpers â€” with deterministic offline tests and no external language runtime.

## Why Discord Blood?

- **Blood-native:** the SDK, examples and tests are Blood; no external language runtime is required.
- **Batteries included:** REST, Gateway, slash commands, components, modals, collectors, management, moderation, AutoModeration and structured logging in one library.
- **Safety-focused defaults:** bounded queues, state and collectors; credential-key redaction; terminal sanitization; REST path and webhook-token validation; deterministic offline tests.

## Features

| Area | What you get |
| --- | --- |
| **Gateway & REST** | WebSocket Gateway sessions with identify/resume, heartbeats, reconnect classification, injectable transport and a rate-limit-aware REST client. |
| **Commands & interactions** | Typed guild/global application command CRUD and permissions, read-only-by-default safe deployment, slash commands, context menus, autocomplete, buttons, selects, modals, interaction metadata/resolved data, parameterized component routes, checks, middleware, cooldowns and deferred plans. |
| **Messages & components** | Classic embeds and cards, Components V2 panels, File/Collapsible/Overflow Menu/Menu Action Item builders, action rows, modals, collectors, message builders, raw component validation, attachments and multipart uploads. |
| **Guild management** | Channels, threads, forums, roles, members, permissions, overwrites, invites, scheduled events, audit logs, AutoModeration, guild settings, entitlements and subscriptions. |
| **Runtime** | Bounded worker queues, in-memory `StateStore`, durable `StateBackend` (memory, file and checksummed journal), declarative scheduled tasks, bounded/async structured logging with expanded credential-key redaction, diagnostics and cooperative stop. |
| **Reliability** | Pooled HTTP transport metrics, atomic rate-limit reservations, shared in-process rate limits, single-process shard supervision with bounded restarts, presence pacing and shard-zero-only scheduled work. |
| **Safety & limits** | Application-permission parsing/checks separate from member permissions, owner-only POSIX permissions for private state/journal/log files, redacted `RestReply` Show output with sanitized bucket, terminal sanitization, REST path and webhook-token validation, bounded caches/collectors and zeroed cleared state rows. |
| **Tooling** | `bdiscord` CLI, offline showcase demos, native benchmarks and 736 deterministic Blood-native tests. |

## Requirements

- [Blood 0.0.26](https://github.com/anomalyco/blood/releases/tag/v0.0.26)
- A native linker toolchain (Clang/lld on Linux, MSVC on Windows)
- Git for independent package installation

All SDK, example and test source is Blood. Windows builds import `VCRUNTIME140.dll` and the Universal CRT; install the Microsoft Visual C++ Redistributable 2015â€“2022 (x64) if those DLLs are not already present.

## Installation

### Use the SDK in an independent project

Create a Blood project and add the `bdiscord` library from the repository tag:

```sh
blood new mybot
cd mybot
blood pkg add github:ayoubboto/discord-blood@v0.15.0-preview --path apps/bdiscord --dry-run
```

Paste the printed `Grant` lines into `package.blood`, then install and lock:

```sh
blood pkg add github:ayoubboto/discord-blood@v0.15.0-preview --path apps/bdiscord
blood pkg lock
```

The resulting dependency entry looks like this:

```blood
Dep {
    name: "bdiscord"
    source: .Git {
        url: "https://github.com/ayoubboto/discord-blood.git"
        tag: "v0.15.0-preview"
        path: "apps/bdiscord"
    }
    caps: [.Clock, .Env, .Fs, .Net, .Process, .Random, .Scheduler, .Stdio]
}
```

> `v0.15.0-preview` is the current published pre-release; `v0.14.0-preview` is the previous published pre-release and `v0.13.2-preview` is the earlier published pre-release. The `develop/0.16.0` M7-A release candidate is unpublished and has no release tag; use the candidate commit/archive for evaluation. See [docs/INSTALL.md](docs/INSTALL.md) for the full manifest, grants and troubleshooting, and [docs/PLATFORM-SUPPORT.md](docs/PLATFORM-SUPPORT.md) for the supported-platform matrix.

### Build the workspace and CLI

From the repository root (the directory containing `workspace.blood`):

```sh
blood check apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench
blood lint apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench
blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello
blood build --dev apps/bdiscord-cli -o bdiscord
blood build --dev apps/hello -o showcase
./showcase --demo
```

On Windows use `.\bdiscord.exe` and `.\showcase.exe`.

## Quick start

A complete bot with `/ping` and a typed `/echo` command backed by bounded state:

```blood
namespace mybot;

priv fn ping(e: bdiscord.Event) -> bdiscord.Reply {
    bdiscord.reply("Pong!")
}

priv fn echo(ctx: bdiscord.CommandContext, state: bdiscord.StateStore) -> Result<bdiscord.Reply, bdiscord.CommandError> {
    let name = ctx.options.text("name")?
    let count = state.increment("echo:${name}", ctx.now_ms, 1u64, 0u64) ?? 0u64
    .Ok(bdiscord.reply("hello ${name} ${count}"))
}

pub fn main() -> u8 {
    provide {
        std.sys.SystemFs, std.sys.Env.Snapshot, std.sys.SystemStdio,
        std.sys.Clock.Live, std.sys.Net.Live, std.sys.Dns.Live,
        std.sys.Poll.Live, std.sys.Random.Live, std.sys.TlsRoots.Live, http.DnsLookup,
        http.ClientFetch(http.ClientFetchConfig.default()), std.tasks.Tasks = std.tasks.PoolTasks,
    } {
        let client = bdiscord.Client.new(bdiscord.ClientConfig.default())
        client.command("ping", "Reply with Pong", ping)
        let spec = bdiscord.SlashBuilder.new("echo", "Echo a name")
        spec.text_option("name", "Name", true, 64u64)
        let _ = client.slash_typed(spec, echo)
        client.start(86_400, false)
    }
}
```

Set `DISCORD_BOT_TOKEN` in the process environment and run the bot. To register `/ping` and `/echo` in a development guild, set `DISCORD_APPLICATION_ID` and `DISCORD_GUILD_ID` and call `client.start(86_400, true)` once, then switch back to `false`. Keep credentials out of source files, screenshots and shell history.

For middleware, component routes, deferred plans, scheduled tasks and structured logging, continue with the [Quickstart](docs/QUICKSTART.md).

## Examples

| Example | What it shows | Run offline |
| --- | --- | --- |
| [Minimal bot](examples/minimal-bot/) | Smallest independent-project bot with `/ping` | Copy template |
| [Showcase](apps/hello/) | Panels, embeds, buttons, selects, modals, Studio and workshop demos | `./showcase --demo` |
| [Studio](docs/STUDIO.md) | Paged session guide with owner checks and a feedback form | `./showcase --studio-demo` |
| [Workshop](docs/WORKSHOP.md) | Community notice board with a slash command and button flow | `./showcase --workshop-demo` |
| [Developer-experience tour](examples/dx-tour/) | Config validation, typed commands, middleware, state, tasks and logging | Copy template |
| [Management tour](examples/management-tour/) | Permissions, management, moderation, audit logs, events, collectors and attachments | Copy template |

## CLI

The `bdiscord` executable is built from `apps/bdiscord-cli`:

```sh
./bdiscord --help
./bdiscord whoami
DISCORD_BOT_TOKEN=offline-placeholder ./bdiscord slash echo --option hello
./bdiscord listen --seconds 3600
```

`bdiscord register-commands GUILD_ID` bulk-overwrites the application's guild commands. Use a dedicated test application. The CLI assumes a trusted local operator; moderation commands act with the bot's privileges.

## Documentation

| Start here | Go deeper | Project |
| --- | --- | --- |
| [Installation](docs/INSTALL.md) | [API reference](docs/API.md) | [Security policy](SECURITY.md) |
| [Quickstart](docs/QUICKSTART.md) | [Architecture](docs/ARCHITECTURE.md) | [Contributing](CONTRIBUTING.md) |
| [Examples](examples/) | [Compatibility](docs/COMPATIBILITY.md) | [Code of Conduct](CODE_OF_CONDUCT.md) |
| [Studio guide](docs/STUDIO.md) | [Migration](docs/MIGRATION.md) | [Support](SUPPORT.md) |
| [Workshop](docs/WORKSHOP.md) | [Live verification](docs/LIVE-VERIFICATION.md) | [Testing](docs/TESTING.md) |
| [Documentation index](docs/index.md) | [Roadmap](docs/ROADMAP.md) Â· [History](docs/history/README.md) | [Performance](docs/PERFORMANCE.md) |
| [Changelog](CHANGELOG.md) | [0.15.0 release notes](docs/release-notes-0.15.0-preview.md) | [License](LICENSE) |

## Repository layout

| Path | Purpose |
| --- | --- |
| `apps/bdiscord/` | SDK library package: client, REST, Gateway, builders, modules, state, logging, management, moderation and tests |
| `apps/bdiscord-cli/` | Process entry point for the `bdiscord` executable |
| `apps/bdiscord-bench/` | Native Blood benchmarks for SDK hot paths |
| `apps/hello/` | Example bot, offline demos and Studio/workshop examples |
| `examples/` | Independent-project templates: minimal bot, feature tour, management tour and developer-experience tour |
| `docs/` | Guides, API reference, architecture, compatibility, testing, performance and release records |
| `docs/history/` | Archived historical reports and older verification records |
| `vendor/blood-6e78ffe/` | Preserved historical `std`/`pkg` snapshot (not used by the build) |

## Security and limitations

- The bot token is read from the process environment and is sent only in the `Authorization` header and Gateway IDENTIFY/RESUME frames over TLS. The SDK does not write it to files or logs.
- `LogRecord.redacted()` redacts credential-like field keys (including the M6 additions), but caller-provided `message` text and raw payload helpers are the caller's responsibility. `RestReply` Show output redacts the response body and sanitizes the bucket.
- On POSIX, private state/journal/manifest/backup/log files are tightened to owner-only permissions (`0600`) and permission failures fail closed; Windows has no POSIX mode bits and the helpers are no-ops there.
- Application permissions (`app_permissions`) are parsed and checked separately from member `permissions`; missing or malformed bitfields fail closed.
- Blood's `pkg/tls` implementation is unaudited. Use an isolated development application and guild; do not use production credentials, administrator grants or real moderation data in tests.
- No HTTP interaction signature verification, voice/DAVE support or live Linux networking verification is claimed. Per-command guild application-command permission REST endpoints are implemented and offline-tested; `Rest.edit_command_permissions` requires a caller-supplied Bearer token (`Rest.new_bearer`) with documented `applications.commands.permissions.update` scope. OAuth2 authorization flows, token acquisition/refresh and local scope verification are not implemented; the batch edit-permissions endpoint is disabled by Discord.
- v0.15.0-preview is published as a pre-release after focused live verification in the authorized test category. The measured live REST median latency reduction was 29.7% (v0.14.0 median 276.5 ms vs v0.15.0 median 194.5 ms, n=40 each); the 500 ms p95 target is not claimed achieved. The v0.15.0 guided interaction sample is small (n=12), the v0.14.0 guided interaction sequence was skipped, and p95 is not statistically reliable. The 0.14.0-preview release remains verified by the offline checks and final guided live verification recorded in [docs/TESTING.md](docs/TESTING.md) and [docs/LIVE-VERIFICATION.md](docs/LIVE-VERIFICATION.md). Linux offline verification was not possible in this environment; Linux networking and GitHub Actions remain unverified because the existing billing restriction is unresolved; TLS/crypto remain unaudited. See [SECURITY.md](SECURITY.md) and [docs/LIVE-VERIFICATION-0.15.0.md](docs/LIVE-VERIFICATION-0.15.0.md) for limitations.

## Contributing

Contributions are welcome. Keep the SDK and tests Blood-native, preserve existing tests, add focused regression tests for fixes, and run the verification commands in [CONTRIBUTING.md](CONTRIBUTING.md). Report security issues privately as described in [SECURITY.md](SECURITY.md).

## License

Discord Blood is released under the [MIT License](LICENSE). Upstream notices for bundled Blood dependencies are in [licenses/THIRD-PARTY-NOTICES.md](licenses/THIRD-PARTY-NOTICES.md) and [licenses/UNICODE-LICENSE.txt](licenses/UNICODE-LICENSE.txt). The historical `vendor/blood-6e78ffe/` snapshot is preserved for reference and attribution and is not part of the workspace build.

Made with â™¥ by Ayouboto.

