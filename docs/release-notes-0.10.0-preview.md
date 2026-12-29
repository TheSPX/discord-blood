# Discord Blood v0.10.0-preview — Developer Experience & API Expansion

Discord Blood is a Discord SDK and bot CLI written entirely in Blood. Version 0.10.0-preview is the first release after the 0.9 audit phase. It makes the SDK installable into an independent Blood project, expands the developer-facing API, adds the highest-value missing Discord capabilities, and records native performance baselines. All SDK code, examples, benchmarks and regression tests remain Blood; there is no new runtime dependency.

> **Status:** release candidate prepared for approval. No commit, tag, push or publication has been made for this candidate. Linux and GitHub Actions verification have not been run for 0.10.0; see [Verification](#verification).

## Highlights

### 1. Independent package installation

- `apps/bdiscord` is now a library package (`bdiscord` namespace, no `entry`, no `ffi`).
- `apps/bdiscord-cli` is the CLI wrapper (`entry: "bdiscord_cli.main"`, `ffi: Ffi {}`). The `bdiscord` executable name and all CLI commands are unchanged.
- `http` resolves from Blood's official `.Blood` packages; `workspace.blood` lists `apps/*` and the `http -> schedule/tls/tls.io` grants; `package.lock` pins the dependency graph.
- The historical vendored `std/` and `pkg/` snapshot from Blood commit `6e78ffe` was moved out of the workspace build at this release and was later removed from the current source tree; its upstream notices and attribution remain preserved under `licenses/`.
- Independent projects install with `blood pkg add github:ayoubboto/discord-blood@v0.10.0-preview --path apps/bdiscord`; see [INSTALL.md](INSTALL.md) and [`examples/minimal-bot/`](../examples/minimal-bot/). No `allow_ffi`, `ffi` declaration or `std.os.Libc` is needed in the consumer.
- An independent Git-package consumer was verified outside the development workspace: `blood pkg add` from a tagged local Git repository, `blood pkg lock` (5 verified dependencies), `blood check`, `blood build`, and run without a token (exit 2 with `Set DISCORD_BOT_TOKEN`).

### 2. Developer experience

- **Typed client configuration:** `INTENT_*` constants, `ClientConfig` (`default`, `guild_bot`, `validate`) and `Client.new`. Default intents remain GUILDS only; `guild_bot()` includes the privileged MESSAGE_CONTENT intent (33281).
- **Interaction responses:** `Reply.defer`, `Reply.defer_update`, `Reply.followup`, `Reply.followup_ephemeral`, `Reply.followup_data`, `Reply.edit_original`, `Reply.edit_original_data`, `Reply.delete_original`, `MAX_FOLLOWUPS` (25), and builder `.update()` helpers.
- **Worker delivery:** callback → edit/delete original → ordered follow-ups, using the run worker rate book, bounded queues, expiry and existing delivery counters. Interaction tokens stay in the worker. `reply_valid_for` allows post plans only for callback kinds 4/5/6/7, rejects edit+delete conflicts, invalid JSON and more than 25 follow-ups.
- **MessageBuilder and AllowedMentions:** content, up to 10 embeds (6000-character aggregate), up to 5 action rows, or one Components V2 panel; `reply_to`, `ephemeral`, `suppress_notifications`, `allowed_mentions`, `build`, `reply`, `update`, `send`. Mention-safe defaults (`{"parse":[]}`).
- **Typed Event accessors:** `Event.values_for`, `Event.member`, `Event.message`, `Event.role`, `Event.thread`, `Event.poll`, `Event.target_user`, `Event.target_message`; message/member/role/thread/poll snapshots populated by `event_from`.
- **Complete slash options:** user, channel, role, mentionable, number, signed integer; string/integer/number choices (max 25); `min_length`; duplicate-option detection no longer collides with choice names.
- **Global commands:** `Client.register_global` and `Client.sync_global`; `sync_guild`/`sync_global` share the same read-before-write comparison.
- **Error helpers:** `ApiError.is_rate_limit`, `is_not_found`, `is_forbidden`, `is_server_error`, `is_transport`, `retry_after_ms`.
- **Modules:** `CommandModule.on_failure` takes precedence over `Client.on_failure` for routes owned by that module.

### 3. Discord API expansion

- **Context menu commands:** `ContextMenuBuilder`, `Client.context_menu`, `CommandModule.context_menu`, USER/MESSAGE target decoding, 15+15 limits, sync comparison by `(type, name)` and metadata.
- **Modern modals:** `ModalBuilder.select` (with `ModalSelectOptions`), `user_select`, `role_select`, `mentionable_select`, `channel_select`, `radio`, `checkbox_group`, `checkbox`, `color`; `SelectOption`; nested Label parsing; extended modal validation.
- **Modal collectors:** `Collector.new`, `Client.collect`, `CollectorScope`, modal matching with optional `source_message`/`origin_id` filters, collected values in `Event.collected`.
- **Extended selects and buttons:** `RowBuilder.select_options`, `role_select`, `mentionable_select`, `channel_select`, `button_emoji`, `link_emoji`, `emoji_json`.
- **Advanced Components V2:** `PanelBuilder.spoiler`, `action_row`, `section_thumbnail`, `section_link`, 40-component limit, `build_checked` aggregate 4000-character text limit (used by `reply`, `update` and `MessageBuilder.panel`; `build` keeps the 0.9 per-text behaviour for existing callers/tests).
- **Webhooks:** `Webhook`, `WebhookOptions`, `Webhook.new`/`from_url`/`execute`/`edit_message`/`delete_message`/`get_message`; `Rest.create_webhook`/`channel_webhooks`/`guild_webhooks`/`webhook`/`modify_webhook`/`delete_webhook`; empty-token webhook token execution (`/webhooks/{id}/{token}...`) with Authorization omitted. Webhook management endpoints require a bot token and send Authorization.
- **Threads and forums:** `Thread`, `Thread.parse`, `ThreadEdit`, `ForumTag`, `Channel` forum fields, `Channel.start_thread`/`start_thread_from_message`/`start_forum_thread`/`active_threads`/`archived_threads`, `Thread.edit`/`join`/`leave`/`add_member`/`remove_member`, `Event.thread()`.
- **Polls:** `PollBuilder`, `PollAnswer`, `Poll`, `Poll.parse`, `MessageBuilder.poll`, `Message.poll`, `Event.poll()`, `Rest.end_poll`/`poll_voters`.
- **Reactions:** `Reaction`, `ReactionTarget`, `Rest.remove_reaction`/`remove_user_reaction`/`clear_reactions`/`clear_emoji_reactions`/`reaction_users`, `Message.reactions`, reaction remove-all/emoji event decoding.
- **Application-command metadata/localization:** `SlashBuilder.contexts`/`integration_types`/`nsfw`/`localize_name`/`localize_description`/`localize_option_name`/`localize_option_description`; `ContextMenuBuilder.localize_name`; sync compares localization/context metadata.

### 4. Performance and reliability

- 16 native Blood benchmarks in the separate `apps/bdiscord-bench` package (`apps/bdiscord-bench/bench.blood`) covering dispatch, cache, rate book, JSON, percent encoding and Gateway helpers. The benchmarks live outside the library package because `std.perf.Bencher.step` requires the root machine capability and would otherwise make independent consumer `blood check` fail.
- Raw baseline in [`docs/performance-baseline.json`](performance-baseline.json); methodology and results in [`docs/PERFORMANCE.md`](PERFORMANCE.md). Run with `blood bench apps/bdiscord-bench`.
- 4 `@budget` tests in `apps/bdiscord/bench_budget_tests.blood` for dispatch, cache hit, rate wait, Gateway helpers and `json_string`.
- Highlights (AMD Ryzen 7 7800X3D, Windows NT 10.0.26300.0, Blood 0.0.22, `-O3`): deferred dispatch ~127 ns/iter with 0 allocations; `reply("ok")` dispatch ~282 ns/iter with 6 allocations / 904 bytes; 100-route scan ~775 ns/iter; cache hit ~126 ns/iter allocation-free; cache miss ~59 ns/iter allocation-free; `RateBook.wait_ms` ~127 ns/iter; `json_string` ~11 ns/iter; `next_backoff` ~0.46 ns/iter; `GatewaySession.due` ~0.52 ns/iter; benchmark peak RSS ~4 MiB. Startup medians: `showcase --demo` 5.30 ms, `bdiscord --version` 5.41 ms (10 runs, process wall clock). The benchmark functions use `black_box` where the compiler could otherwise constant-fold the measured helper; the IR was inspected to confirm the measured calls remain in the loop.

## Packaging migration

- Build the CLI from `apps/bdiscord-cli`: `blood build --dev apps/bdiscord-cli -o bdiscord`.
- `bdiscord.main` moved to `bdiscord_cli.main`; `bdiscord.exec_words`, `bdiscord.parse_args`, `bdiscord.VERSION_TRIPLE`, `bdiscord.channel_type_word` and `bdiscord.showcase_embed_payload` remain in the library.
- `workspace.blood` now lists `apps/*`; the historical vendored `std/`/`pkg/` snapshot was later removed from the current tree, with upstream notices preserved under `licenses/`.
- Independent projects use `blood pkg add ... --path apps/bdiscord`; see [INSTALL.md](INSTALL.md).
- All public API additions are additive; existing 0.9 calls keep working. See [MIGRATION.md](MIGRATION.md).

## Release artifacts (local candidate)

- `discord-blood-0.10.0-preview-source.tar.gz` — source tree (no binaries, credentials or local stores).
- `discord-blood-0.10.0-preview-windows-x86_64.zip` — Windows x86-64 binaries (`bdiscord.exe`, `showcase.exe`), source workspace, docs, examples and licenses.
- `SHA256SUMS` — SHA-256 checksums for the archives.
- A Linux x86-64 package is not built in this Windows-only pass; it requires a Linux build/CI run.
- The Windows binaries were built with Blood 0.0.22 (`--dev`) and import `VCRUNTIME140.dll` plus the UCRT `api-ms-win-crt-*` DLLs; install the Microsoft Visual C++ 2015–2022 Redistributable (x64) on machines that do not already have it. Sizes: `bdiscord.exe` 5,213,184 bytes, `showcase.exe` 4,544,512 bytes.

## Verification

Windows x86-64, Blood 0.0.22, branch `develop/0.10.0` from `c0ced2836e74793aa77954c91db1d0f523afe70a`:

| Check | Result |
| --- | --- |
| `blood check apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: check` |
| `blood lint apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: 0 lint findings` |
| `blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello` | `picked=344 executed=344 passed=344 failed=0 skipped=0 refused=0` |
| `blood bench apps/bdiscord-bench --samples 10 --min-ms 200 --json` | 16 benchmarks, saved to `docs/performance-baseline.json` |
| `blood build --dev apps/bdiscord-cli -o bdiscord` | ok |
| `blood build --dev apps/hello -o showcase` | ok |
| `./bdiscord.exe --version` | `bdiscord 0.10.0` |
| `./showcase.exe --demo` | Components V2 panel JSON |
| Independent Git-package consumer | `blood pkg add` from tagged local Git repo; 5 verified dependencies; check ok; build ok; run without token exits 2 |
| Feature tour example | `examples/feature-tour` checked, built and ran offline (exit 0) from the Git package |

The 277 baseline tests, 26 Milestone 2 tests, 37 Milestone 3 tests and 4 Milestone 4 budget tests all pass. Final review fixed webhook management authorization: `/webhooks/{id}` management endpoints now send the bot `Authorization` header, while `/webhooks/{id}/{token}...` execution paths still omit it and accept an empty-token `Rest`. Regression assertions were added to the existing webhook tests; the count remains 344.

**Not verified for 0.10.0:** Linux x86-64 and GitHub Actions. The CI workflow was updated for the new package structure, Windows job and independent consumer smoke test, but it has not been executed here. Do not treat Windows results as cross-platform verification. Live Discord verification (context menus, modals, follow-ups, webhooks, threads, polls, reactions) is a separate phase requiring explicit authorization; no live Discord operations were performed for this candidate.

## Known limitations

- TLS/crypto remain unaudited; use isolated development applications and guilds.
- WebSocket close handshake remains unverified (`http.WsConn.close` returns no status).
- Live multi-sharding, live worker rate limits, Studio live modes and moderation remain unverified.
- Guild/member/role management and scheduled events are deferred to 0.11.0.
- Voice/DAVE is blocked by Blood 0.0.22 (no Opus, MLS/DAVE or XChaCha20-Poly1305; crypto unaudited).
- `PanelBuilder.build` keeps the 0.9 per-text limit behaviour; use `build_checked`, `reply`, `update` or `MessageBuilder.panel` for the 4000-character aggregate limit.
- CI is configured for Linux and Windows (with a report-only Linux benchmark job) but has not been run for this candidate; Linux local verification has not been run.
- Benchmarks live in `apps/bdiscord-bench`, not in the `bdiscord` library package; `blood bench apps/bdiscord-bench` is the command.

## Upgrade

```sh
blood pkg update bdiscord
blood pkg lock
blood check
```

Review the printed `Grant` lines after an upgrade; new transitive packages may need new grants.
