<p align="center"><img src="apps/bdiscord/assets/dblood.png" width="150" alt="Discord Blood"></p>

# Discord Blood

**0.13.0 preview candidate - Made with love by Ayouboto**
[Install](docs/INSTALL.md) — [Quickstart](docs/QUICKSTART.md) — [API guide](docs/API.md) — [Compatibility](docs/COMPATIBILITY.md) — [Roadmap](docs/ROADMAP.md) — [Migration](docs/MIGRATION.md) — [Test results](docs/TESTING.md) — [Live verification checklist](docs/LIVE-VERIFICATION.md) — [0.13.0 release notes](docs/release-notes-0.13.0-preview.md)


Build a Discord bot in Blood. Start with the [minimal bot](examples/minimal-bot/main.blood) and the [installation guide](docs/INSTALL.md), or read the [sample bot](apps/hello/main.blood) and the [client and CLI guide](apps/bdiscord/README.md). The [management tour](examples/management-tour/main.blood) demonstrates permissions, management, moderation, audit logs, scheduled events, collectors and attachments offline. The [Architecture](docs/ARCHITECTURE.md) covers what changed and what still needs testing.

## Try the new Studio demo

Install Blood 0.0.24 and a native linker. From the folder containing `workspace.blood`, build a session guide with Next, Previous and Close buttons. Give the reader a short feedback form and validate their score. The [Studio guide](docs/STUDIO.md) explains the [working example](apps/hello/studio.blood), including the owner check and the private summary option.

```sh
blood build --dev apps/hello -o showcase
./showcase --studio-demo
./showcase --studio-schema
./showcase --extension-demo
```

All three commands run offline. The first shows what the reader sees, including a private denial for a different user. The second prints the two command definitions. The third shows how replacing a module changes its scheduled reminder.

The reviewed 0.9 source passed **250 native tests on Linux and Windows x86-64**; with the F-001 modal fix and F-002 Unicode limits, **277 native tests pass on Windows x86-64**. The 0.10.0 preview passed **344/344 native tests on Windows x86-64** and was published with independent installation from the public GitHub tag. The 0.11.0 preview passed **393/393 native tests on Windows x86-64**. The 0.12.0 preview added 42 focused AutoModeration, guild-settings, stage/soundboard, monetization, transport, message/channel-extra and verification tests. The 0.12.1 Gateway reliability hotfix adds 6 deterministic timeout/reconnect/RESUME regression tests: **441/441 native tests pass on Windows x86-64** on Blood 0.0.24. The 0.13.0 preview candidate adds lifecycle, typed contexts, middleware, component routing, deferred plans, scheduled tasks and structured logging: **492/492 native tests pass** with **35 benchmarks**; see [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) and [docs/QUICKSTART.md](docs/QUICKSTART.md). Native benchmarks and the recorded baseline are in [docs/PERFORMANCE.md](docs/PERFORMANCE.md). An independent Linux review confirmed 435/435 tests, zero lint findings, Linux builds, 23 benchmarks and authenticated REST HTTP 200 for 0.12.0, but live Linux networking remains unverified because DNS resolution failed. GitHub Actions remains blocked by the billing restriction. See [test results](docs/TESTING.md) for details.

For a smaller example, try the [community notice board](docs/WORKSHOP.md).

## Choose a layout

- **Independent project (recommended)** â€” install the library from the repository tag with `blood pkg add github:ayoubboto/discord-blood@v0.13.0-preview --path apps/bdiscord`. See the [installation guide](docs/INSTALL.md) for the exact manifest, grants and minimal bot.
- **This workspace** â€” uses official `.Blood` packages pinned by `package.lock`; run the commands below from the directory containing `workspace.blood`. The historical vendored snapshot from [Blood commit 6e78ffe](https://github.com/anomalyco/blood/tree/6e78ffe67d85e5f98313ce158257c69db66a1db1) is preserved under `vendor/blood-6e78ffe/` for reference and is not part of the workspace build.
- **Apps only** â€” select the packages under `apps` from the workspace. For an existing Blood checkout, copy the folders under its `apps` directory. Avoid overwriting local changes or keeping two copies of the same namespace. The library package resolves `http` from Blood's official `.Blood` packages, so no vendored `std` or `pkg` checkout is required.

All layouts require [Blood 0.0.24](https://github.com/anomalyco/blood/releases/tag/v0.0.24) and a working native linker toolchain. The Linux verification used Clang 19; the Windows x86-64 verification used the MSVC linker through Blood 0.0.24. Blood uses the native toolchain at build time. All application, example and test source is Blood. No external language runtime, embedded credentials, compiled binaries or local stores are included.

## Try it offline first

Run these commands at the workspace root. The last command renders the interactive panel as JSON without a token or network request.

```
blood check apps/bdiscord apps/bdiscord-cli apps/hello
blood lint apps/bdiscord apps/bdiscord-cli apps/hello
blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello
blood build --dev apps/hello -o showcase
blood build --dev apps/bdiscord-cli -o bdiscord
./showcase --demo
```

On Windows, use `.\showcase.exe` and `.\bdiscord.exe`. Open the workspace root in your editor so it can find the packages.

### Windows runtime requirements

Earlier Windows x64 builds required the Microsoft Visual C++ Redistributable (2015â€“2022, x64) for `VCRUNTIME140.dll`. Verify the runtime dependencies when packaging a new build.

## Test in Discord

Blood's TLS implementation is unaudited. Use an isolated development application and a test server. Avoid production credentials, administrator grants and real moderation data.

1. Create an application in the [Discord Developer Portal](https://discord.com/developers/applications). Install it to a private test guild with the bot and applications.commands scopes. Start with View Channel, Send Messages and Embed Links.
2. Supply DISCORD_BOT_TOKEN through the process environment. Registration needs DISCORD_APPLICATION_ID and DISCORD_GUILD_ID. The optional live REST check also needs DISCORD_GUILD_ID. Keep credentials out of source, screenshots and shell history. No .env loader is required or included.
3. Run `./showcase --register` once to upsert the exampleâ€™s ten commands. It leaves other command names alone. Register again after changing metadata. Modified names may leave previous commands in the guild.
4. Run `./showcase` to listen for up to 24 hours. Try /ping, /preview and /panel. Click Feedback and submit some text. The reply is private. Try the language selector and My ID. The default mode uses interactions. For !quote, enable Message Content in the Developer Portal and start with --prefix instead.
5. For a custom bot, change the handler functions and routes in apps/hello/main.blood. Rebuild only that application. Use separate Discord applications when testing the CLI and example concurrently.

## Original CLI

`./bdiscord --help` lists commands. `./bdiscord whoami` checks authentication. The original CLI's `listen` enables the privileged Message Content intent and defaults to 60 seconds. Enable it in the portal for that application. Set BDISCORD_CATEGORY_ID only for /channel. Enable server permissions only for features that need them. Run `./bdiscord listen --seconds 3600` for an hour.

**Important** Â· `./bdiscord register-commands GUILD_ID` is a bulk overwrite of this application's guild commands. Use a dedicated test application. The administrator CLI assumes a trusted local operator. Its explicit moderation operations act with the bot's privileges.

## Project layout

| Source | Role |
|---|---|
| apps/hello/main.blood | Working consumer, handlers and offline demo |
| apps/bdiscord/client.blood | Client, event parsing, callback registry, slash schemas |
| apps/bdiscord/messages.blood | Cards, buttons, menus and one-input modal |
| apps/bdiscord/api.blood | REST facade, registration and start helper |
| apps/bdiscord/gateway.blood | WebSocket session, heartbeat and built-ins |
| apps/bdiscord/workers.blood | Bounded delivery and acknowledgement workers |
| apps/bdiscord/discord.blood, ratelimit.blood | HTTP transport and delay parsing |
| apps/bdiscord/permissions.blood, purge.blood, interactions.blood | Validation, moderation planning and duplicate tracking |
| apps/bdiscord/main.blood | CLI command implementations and tests (library package) |
| apps/bdiscord-cli/main.blood | Process entry point for the `bdiscord` executable |
| examples/minimal-bot/ | Minimal independent-project bot template |
| package.lock | Pins the official `.Blood` packages used by the workspace |
| vendor/blood-6e78ffe/ | Preserved historical `std`/`pkg` snapshot (not used by the build) |

The original source archive had no license file. The upstream notices in the workspace archive and the preserved `vendor/blood-6e78ffe/` snapshot apply to the bundled Blood dependencies. Keep your project's existing license when merging.
