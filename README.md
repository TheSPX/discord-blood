<p align="center"><img src="apps/bdiscord/assets/dblood.png" width="150" alt="Discord Blood"></p>

# Discord Blood

**0.13.1 preview candidate — security and repository quality hotfix. Made with love by Ayouboto.**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Blood 0.0.24](https://img.shields.io/badge/Blood-0.0.24-blue.svg)](https://github.com/anomalyco/blood/releases/tag/v0.0.24)
[![Version](https://img.shields.io/badge/version-v0.13.1--preview-orange.svg)](CHANGELOG.md)
[![Native tests](https://img.shields.io/badge/native%20tests-506%20passing-brightgreen.svg)](docs/TESTING.md)
[![Verified platform](https://img.shields.io/badge/verified-Windows%20x86--64-lightgrey.svg)](docs/TESTING.md)

[Install](docs/INSTALL.md) · [Quickstart](docs/QUICKSTART.md) · [API guide](docs/API.md) · [Compatibility](docs/COMPATIBILITY.md) · [Roadmap](docs/ROADMAP.md) · [Migration](docs/MIGRATION.md) · [Test results](docs/TESTING.md) · [Live verification](docs/LIVE-VERIFICATION.md) · [Security](SECURITY.md) · [Changelog](CHANGELOG.md)

Discord Blood is a Discord SDK and bot CLI written entirely in Blood. It provides REST calls, Gateway sessions, slash commands, components, modals, collectors, management and moderation helpers, bounded delivery workers, and deterministic offline tests.

> **Status:** `v0.13.1-preview` is a prepared hotfix candidate on top of the published `v0.13.0-preview` pre-release. It fixes confirmed SDK security defects and repairs repository documentation and encoding. It has not been tagged, packaged or published; those steps require separate review and approval. The published `v0.13.0-preview` release remains available.

## Highlights in 0.13.1

- **SDK security:** module guards, middleware and failure handlers now apply to parameterized component routes; autocomplete evaluates parent checks and middleware; sticker multipart fields reject CR/LF and boundary injection; structured log redaction covers more credential-like keys; `RestReply` Show redacts response bodies; terminal output strips C1/bidi/zero-width controls; Gateway transport slots are removed on close; REST rate-limit attempts are observed; URL, path, webhook-token, cache and state boundaries are hardened.
- **Repository quality:** repaired mixed UTF-8/CP1252 encoding in six documentation files, redacted a private test category identifier from current documentation, corrected version/install/architecture/security/contributing documentation, added community templates and `.gitignore` coverage, and updated the CI workflow to Blood 0.0.24.
- **Compatibility:** all 492 v0.13.0-preview tests remain present; 14 new Blood-native security regression tests bring the suite to **506/506** passing. Public API changes are additive; Blood 0.0.24 remains required; no dependency changes.

## Requirements

- [Blood 0.0.24](https://github.com/anomalyco/blood/releases/tag/v0.0.24)
- A native linker toolchain (Clang/lld on Linux, MSVC on Windows)
- Git for independent package installation

All application, example and test source is Blood. The source repository contains no external language runtime, embedded credentials, compiled binaries or local stores. The Windows release archive contains compiled `bdiscord.exe` and `showcase.exe` binaries; current Windows x86-64 builds import `VCRUNTIME140.dll` and the Universal CRT (`api-ms-win-crt-*`). Install the Microsoft Visual C++ Redistributable for Visual Studio 2015–2022 (x64) if those DLLs are not already present.

## Choose a layout

- **Independent project (recommended):** install the library from the repository tag with `blood pkg add github:ayoubboto/discord-blood@v0.13.1-preview --path apps/bdiscord`. Until the `v0.13.1-preview` tag is published, use the published `v0.13.0-preview` tag or the workspace. See the [installation guide](docs/INSTALL.md) for the exact manifest, grants and minimal bot.
- **This workspace:** uses official `.Blood` packages pinned by `package.lock`; run the commands below from the directory containing `workspace.blood`. The historical vendored snapshot from [Blood commit 6e78ffe](https://github.com/anomalyco/blood/tree/6e78ffe67d85e5f98313ce158257c69db66a1db1) is preserved under `vendor/blood-6e78ffe/` for reference and is not part of the workspace build.
- **Apps only:** select the packages under `apps` from the workspace. For an existing Blood checkout, copy the folders under its `apps` directory. Avoid overwriting local changes or keeping two copies of the same namespace. The library package resolves `http` from Blood's official `.Blood` packages, so no vendored `std` or `pkg` checkout is required.

## Try it offline first

Run these commands at the workspace root. The last command renders the interactive panel as JSON without a token or network request.

```sh
blood check apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench
blood lint apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench
blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello
blood build --dev apps/hello -o showcase
blood build --dev apps/bdiscord-cli -o bdiscord
./showcase --demo
```

On Windows, use `.\showcase.exe` and `.\bdiscord.exe`. Open the workspace root in your editor so it can find the packages.

## Try the Studio demo

Install Blood 0.0.24 and a native linker. From the folder containing `workspace.blood`, build a session guide with Next, Previous and Close buttons. Give the reader a short feedback form and validate their score. The [Studio guide](docs/STUDIO.md) explains the [working example](apps/hello/studio.blood), including the owner check and the private summary option.

```sh
blood build --dev apps/hello -o showcase
./showcase --studio-demo
./showcase --studio-schema
./showcase --extension-demo
```

All three commands run offline. The first shows what the reader sees, including a private denial for a different user. The second prints the two command definitions. The third shows how replacing a module changes its scheduled reminder.

For a smaller example, try the [community notice board](docs/WORKSHOP.md). The [developer-experience tour](examples/dx-tour/main.blood) covers configuration validation, typed commands, middleware, bounded state, component routing, scheduled tasks and structured logging offline.

## Test in Discord

Blood's TLS implementation is unaudited. Use an isolated development application and a test server. Avoid production credentials, administrator grants and real moderation data.

1. Create an application in the [Discord Developer Portal](https://discord.com/developers/applications). Install it to a private test guild with the bot and `applications.commands` scopes. Start with View Channel, Send Messages and Embed Links.
2. Supply `DISCORD_BOT_TOKEN` through the process environment. Registration needs `DISCORD_APPLICATION_ID` and `DISCORD_GUILD_ID`. The optional live REST check also needs `DISCORD_GUILD_ID`. Keep credentials out of source, screenshots and shell history. No `.env` loader is required or included.
3. Run `./showcase --register` once to upsert the example's ten commands. It leaves other command names alone. Register again after changing metadata. Modified names may leave previous commands in the guild.
4. Run `./showcase` to listen for up to 24 hours. Try `/ping`, `/preview` and `/panel`. Click Feedback and submit some text. The reply is private. Try the language selector and My ID. The default mode uses interactions. For `!quote`, enable Message Content in the Developer Portal and start with `--prefix` instead.
5. For a custom bot, change the handler functions and routes in `apps/hello/main.blood`. Rebuild only that application. Use separate Discord applications when testing the CLI and example concurrently.

## Original CLI

`./bdiscord --help` lists commands. `./bdiscord whoami` checks authentication. The original CLI's `listen` enables the privileged Message Content intent and defaults to 60 seconds. Enable it in the portal for that application. Set `BDISCORD_CATEGORY_ID` only for `/channel`. Enable server permissions only for features that need them. Run `./bdiscord listen --seconds 3600` for an hour.

**Important:** `./bdiscord register-commands GUILD_ID` is a bulk overwrite of this application's guild commands. Use a dedicated test application. The administrator CLI assumes a trusted local operator. Its explicit moderation operations act with the bot's privileges.

## Project layout

| Source | Role |
|---|---|
| `apps/bdiscord/` | `bdiscord` library package: client, events, builders, REST, Gateway, workers, modules, state, logging, tasks, management, moderation and tests |
| `apps/bdiscord-cli/` | Process entry point for the `bdiscord` executable |
| `apps/bdiscord-bench/` | Native Blood benchmarks for SDK hot paths |
| `apps/hello/` | Working example bot, offline demos and Studio/workshop examples |
| `examples/` | Independent-project templates: minimal bot, feature tour, management tour and developer-experience tour |
| `docs/` | Installation, quickstart, API, architecture, compatibility, migration, testing, performance, live verification and release notes |
| `licenses/` | Upstream notices and license texts |
| `package.lock` | Pins the official `.Blood` packages used by the workspace |
| `vendor/blood-6e78ffe/` | Preserved historical `std`/`pkg` snapshot (not used by the build) |

## Documentation

- [Installation](docs/INSTALL.md)
- [Quickstart](docs/QUICKSTART.md)
- [API reference](docs/API.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Compatibility](docs/COMPATIBILITY.md)
- [Migration](docs/MIGRATION.md)
- [Testing](docs/TESTING.md)
- [Performance](docs/PERFORMANCE.md)
- [Live verification](docs/LIVE-VERIFICATION.md)
- [Security policy](SECURITY.md)
- [Contributing](CONTRIBUTING.md)
- [Changelog](CHANGELOG.md)
- [0.13.1-preview release notes](docs/release-notes-0.13.1-preview.md)

## Security and limitations

- The bot token comes from the process environment and is never written to a file or logged by the SDK. It is sent only in the `Authorization` header and Gateway IDENTIFY/RESUME frames over TLS.
- `pkg/tls` remains unaudited. Do not use production credentials, administrator grants or real moderation data in tests.
- No HTTP interaction signature verification, OAuth2 command permissions, voice/DAVE support or live Linux networking verification is claimed.
- GitHub Actions remains blocked by the billing restriction; the workflow is updated to Blood 0.0.24 but has not run successfully.
- See [SECURITY.md](SECURITY.md) for the full security policy, supported versions and responsible reporting instructions.

## License

Discord Blood is released under the [MIT License](LICENSE). Upstream notices for the bundled Blood dependencies are in [licenses/THIRD-PARTY-NOTICES.md](licenses/THIRD-PARTY-NOTICES.md) and [licenses/UNICODE-LICENSE.txt](licenses/UNICODE-LICENSE.txt). The historical `vendor/blood-6e78ffe/` snapshot is preserved for reference and attribution and is not part of the workspace build.
