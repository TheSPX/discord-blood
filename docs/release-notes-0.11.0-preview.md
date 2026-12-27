# Discord Blood v0.11.0-preview — Management, Events & Attachments

Discord Blood is a Discord SDK and bot CLI written entirely in Blood. Version 0.11.0-preview builds on the published 0.10.0-preview release with guild/member/role management, moderation and audit logs, scheduled events, expanded event models, reaction collectors, multi-file attachments and additional Discord API coverage.

> **Status:** release candidate prepared for approval. No commit, tag, push or publication has been made for this candidate. Windows x86-64 verification passed; Linux and GitHub Actions verification remain pending because the GitHub Actions billing restriction is unresolved. Live Discord verification was not performed. TLS/crypto remain unaudited.

## Highlights

### Permissions, hierarchy and overwrites
- Complete Discord `PERM_*` constant set, `permission_name` and `permission_bit_label`.
- `Channel.effective_permissions` and `Channel.effective_permissions_in_thread` apply implicit `VIEW_CHANNEL`, `SEND_MESSAGES`, voice `CONNECT`, timeout and thread-specific rules on top of `Channel.permissions_for`.
- `Member.timed_out`, `Guild.highest_role`, `Guild.can_manage_role` and `Guild.can_manage_member`; equal positions are ordered by snowflake id (lower id higher), and managed roles cannot be edited, deleted or reordered. `Member.timeout`/`Member.edit` validate a future timeout up to 28 days; Discord also rejects timeouts for owners and administrators.
- Typed `Overwrite.role`/`member`/`valid`, `Channel.overwrite_for`, `Channel.set_overwrite` and `Channel.delete_overwrite`.
- Unknown permission bits are preserved. Local calculations are helpers, not a replacement for Discord's authorization.

### Guild, channel, member and role management
- Extended `Guild`, `Channel`, `Member` and `Role` models with additive fields.
- `GuildEdit`, `ChannelEdit`, `MemberEdit`, `RoleEdit`, `RolePosition` and `GuildPreview`.
- `Rest.guild`, `Rest.modify_guild`, `Rest.guild_preview`.
- `Guild.channels`, `Guild.create_channel`, `Channel.edit`, `Channel.delete`.
- `Guild.member`, `Guild.members`, `Guild.search_members`, `Member.edit`, `Member.add_role`, `Member.remove_role`, `Member.kick`.
- `Guild.roles`, `Guild.create_role`, `Role.edit`, `Role.delete`, `Guild.set_role_positions`.

### Moderation and audit logs
- `Ban`, `BanOptions`, `BulkBanResult`, `PruneOptions`, `PruneResult`.
- `Guild.ban`, `Guild.unban`, `Guild.bans`, `Guild.ban_info`, `Guild.bulk_ban`, `Guild.prune_members`, `Guild.prune_count`.
- `Member.timeout`, `Member.remove_timeout`, `Message.delete`, `Rest.bulk_delete_messages` (preserves 2–100 and 14-day rules).
- `AuditLog`, `AuditEntry`, `AuditChange`, `AuditOptions`, `Rest.audit_log`; raw `Rest.audit` remains available.
- `X-Audit-Log-Reason` support through `Rest.request_reason`/`Rest.checked_reason` (URL-encoded, ≤512 characters).

### Scheduled events and expanded event models
- `ScheduledEvent`, `ScheduledEventBuilder`, `ScheduledEventEdit`, `ScheduledEventUser`.
- `Guild.scheduled_events`, `Guild.scheduled_event`, `Guild.create_event`, `ScheduledEvent.edit`, `ScheduledEvent.delete`, `ScheduledEvent.users`, `ScheduledEvent.start`, `ScheduledEvent.end`, `ScheduledEvent.cancel`. Status transitions are validated: SCHEDULED → ACTIVE, ACTIVE → COMPLETED, SCHEDULED → CANCELED; completed/canceled are terminal.
- `VoiceState`, `Presence`, and `Event` snapshots/accessors for guild, channel, ban, scheduled event, voice state, presence and resolved attachments.
- Expanded `event_from` coverage for guild, channel, member remove, message delete/bulk, ban, scheduled event, voice state, presence, typing, webhooks and integrations events.

### Collectors
- `Collector.messages` and `Collector.reaction` convenience constructors.
- Reaction collectors support `include_remove` and deduplication that allows legitimate remove-and-readd sequences while suppressing duplicate events.
- Existing message/button/select/modal collectors are unchanged.

### Attachments and files
- `Attachment`, `Message.attachments`, `Event.attachments`.
- `FileUpload`, `MessageBuilder.attach`, `build_multipart`, `Rest.send_message`, `Rest.request_multipart`.
- `MessageBuilder.keep_attachment`/`keep_attachment_description`, `Rest.edit_message` and `Message.edit_builder` preserve listed existing attachments when editing; unlisted existing attachments are removed by Discord.
- `Webhook.execute` and `Webhook.edit_message` automatically use multipart when files are attached. `Webhook` Show output redacts the token.
- Upload limits follow current Discord defaults: 20 MiB default per file (higher limits may apply for Nitro/boosted servers), 25 MiB per request, up to 10 files. `Rest.upload` remains available.

### Additional Discord API coverage
- Invites: `Invite`, `InviteFetchOptions`, `InviteOptions`, `Rest.invite`, `Rest.create_invite`, `Rest.delete_invite`, `Rest.guild_invites`, `Rest.channel_invites`.
- Emojis: `Emoji`, `EmojiEdit`, `Rest.guild_emojis`, `Rest.emoji`, `Rest.create_emoji`, `Rest.modify_emoji`, `Rest.delete_emoji`.
- Stickers: `Sticker`, `StickerCreate`, `StickerEdit`, `Rest.sticker`, `Rest.guild_stickers`, `Rest.guild_sticker`, `Rest.create_sticker`, `Rest.modify_sticker`, `Rest.delete_sticker`.
- Channels/messages: `Rest.channel`, `Rest.message`, `Rest.messages`, `Rest.pin_message`, `Rest.unpin_message`, `Rest.channel_pins`, `Rest.typing`, `Rest.crosspost_message`.
- Threads: `ThreadMember`, `Thread.members`, `Thread.member`, optional `ThreadEdit.rate_limit_per_user` and `ThreadEdit.applied_tags`.

### Examples, benchmarks and docs
- Added `examples/management-tour/`, an offline Blood tour of permissions, audit logs, scheduled events, collectors, multipart uploads and parsed invite/emoji/sticker fixtures.
- Added 7 native benchmarks (23 total) for permissions, effective permissions, audit parsing, collector acceptance, multipart building, scheduled-event parsing and attachment parsing, with `black_box` guards.
- Updated `docs/API.md`, `docs/MIGRATION.md`, `docs/PERFORMANCE.md`, `docs/TESTING.md`, `docs/ROADMAP.md`, `README.md` and `CHANGELOG.md`.

## Verification

Windows x86-64, Blood 0.0.22:

| Check | Result |
| --- | --- |
| `blood check apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: check` |
| `blood lint apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: 0 lint findings` |
| `blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello` | `picked=393 executed=393 passed=393 failed=0 skipped=0 refused=0` |
| `blood bench apps/bdiscord-bench --samples 10 --min-ms 200 --json` | 23 benchmarks, exit 0 |
| `blood build --dev apps/bdiscord-cli -o bdiscord` | ok |
| `blood build --dev apps/hello -o showcase` | ok |
| `./bdiscord.exe --version` | `bdiscord 0.11.0` |
| `./showcase.exe --demo` | Components V2 panel JSON, exit 0 |
| Independent Git-package consumer | check ok, lint exit 0 (upstream advice only), tests 4/4, build ok, run without token exits 2 |
| Management tour | check/build/offline run ok |

The 344 v0.10.0 baseline tests remain present (0 missing); 49 new tests bring the total to 393.

**Not verified:** Linux x86-64 and GitHub Actions. The GitHub Actions billing restriction is unresolved; CI workflows were preserved but not executed. Live Discord operations were not performed. Do not treat Windows results as cross-platform verification.

## Installation

Requirements: Blood 0.0.22, a native linker toolchain, and Git.

```sh
blood new mybot
cd mybot
blood pkg add github:ayoubboto/discord-blood@v0.11.0-preview --path apps/bdiscord --dry-run
# Paste the printed Grant lines into package.blood, then:
blood pkg add github:ayoubboto/discord-blood@v0.11.0-preview --path apps/bdiscord
# Add the caps list to the generated bdiscord dependency (see docs/INSTALL.md)
blood pkg lock
blood check
blood build --dev mybot.main -o mybot
DISCORD_BOT_TOKEN=... ./mybot
```

## Migration

0.11.0 is additive. Existing 0.10 calls keep working; new struct fields have defaults and new REST functions are additive. See `docs/MIGRATION.md` for the full list. Notable points:

- `Channel.permissions_for` keeps its 0.10 overwrite behavior; use `Channel.effective_permissions` for implicit rules and timeouts.
- `Rest.request_reason`/`checked_reason` take `Option<str>` for the audit reason.
- `MessageBuilder` gained `files`/`attach`; `Rest.upload` remains available.
- `ThreadEdit` gained optional `rate_limit_per_user` and `applied_tags`.
- Upload limits are 20 MiB default per file (higher limits may apply for Nitro/boosted servers), 25 MiB per request and 10 files per message.

## Known limitations and deferred work

- Linux x86-64 and GitHub Actions verification are pending; no Linux package is included.
- Live Discord verification (management, moderation, scheduled events, collectors, attachments) was not performed; it is a separate phase requiring explicit authorization.
- TLS/crypto remain unaudited; use isolated development applications and guilds.
- WebSocket close handshake remains unverified.
- Live multi-sharding, live worker rate limits, Studio live modes and moderation remain unverified.
- Scheduled-event recurrence rules, File Upload modal component, AutoMod, advanced guild settings, soundboard, stage instances, entitlements, HTTP interaction servers and command permissions requiring Bearer/OAuth2 are deferred.
- Voice/DAVE is blocked by Blood 0.0.22 (no Opus, MLS/DAVE or XChaCha20-Poly1305; crypto unaudited).
- The expanded `Event` model increases dispatch benchmark cost; the measured trade-off is recorded in `docs/PERFORMANCE.md`.
- This is a pre-release, not a stable release.

## Upgrade

```sh
blood pkg update bdiscord
blood pkg lock
blood check
```

Review the printed `Grant` lines after an upgrade; new transitive packages may need new grants.
