# Discord Blood v0.12.0-preview — Platform & Scale

Discord Blood is a Discord SDK and bot CLI written entirely in Blood. Version 0.12.0-preview builds on the published 0.11.0-preview release with Blood 0.0.24 compatibility, an injectable Gateway transport, AutoModeration, advanced guild settings, stage instances and soundboard, application emojis and sticker packs, entitlements/SKUs/subscriptions, message forwards/stickers/themes, File Upload modal components, remaining message/channel API coverage, and performance work.

> **Status:** release candidate prepared for approval. No commit, tag, push or publication has been made for this candidate. Windows x86-64 verification passed; Linux and GitHub Actions verification remain pending because the GitHub Actions billing restriction is unresolved. Live Discord verification was not performed. TLS/crypto remain unaudited.

## Highlights

### Blood 0.0.24 compatibility
- Toolchain and dependency migration to Blood 0.0.24 (`package.lock` pins `http`, `schedule`, `tls`, `tls.io` and the test-only `verify` package at the v0.0.24 release commit).
- The installed Blood 0.0.22 toolchain was preserved for rollback.
- Source and tests use Blood 0.0.24 syntax and package signatures; no Python or JavaScript runtime dependency was added.

### Blood-native production Gateway transport testing
- New `GatewayTransport` service (`transport.blood`) with `GatewayEvent`, `GatewayTransportError` and the production `GatewayTransport.Live` layer backed by `http.WsConn`.
- The production Gateway loop (`listen_loop`) now runs on the injectable service; tests drive the real loop deterministically without network or TLS.
- `transport_tests.blood` covers graceful close and RESUME after a transport close on the production loop; `verify_tests.blood` adds property-style checks for backoff, session-start planning, strict decimal parsing, percent encoding and character truncation using the `verify` test dependency.
- `RunReport.diagnostics_json()` emits structured, identifier-free diagnostics (counters and classifications only; no transcript, token, user, guild, channel or path).

### Concurrency and lifetime reliability
- `GatewayTransport.Live` keeps connection handles as plain integers and holds its mutex only around the in-memory connection slot, never across a blocking socket operation; the slot is taken out, the socket call runs unlocked, and the slot is restored before returning.
- Shutdown aborts any remaining live connections through a deferred cleanup.
- Session tests cover completion/close semantics and the new diagnostics JSON; existing bounded queues, caches and worker-failure merge behavior are preserved.

### AutoModeration
- `AutoModerationRule`, `AutoModerationAction`, `AutoModerationTriggerMetadata`, `AutoModerationActionExecution`, `AutoModerationRuleBuilder` and `AutoModerationRuleEdit`.
- Constants for trigger types, event types, action types and keyword presets.
- `Rest.automod_rules`, `Rest.automod_rule`, `Rest.create_automod_rule`, `Rest.modify_automod_rule`, `Rest.delete_automod_rule` with audit-log reasons.
- Gateway events `AUTO_MODERATION_RULE_CREATE/UPDATE/DELETE` and `AUTO_MODERATION_ACTION_EXECUTION`, typed `Event.automod_rule()` / `Event.automod_execution()` accessors and REST cache invalidation.

### Advanced guild management
- Welcome screen: `WelcomeScreen`, `WelcomeScreenChannel`, `WelcomeScreenEdit`, `Rest.welcome_screen`, `Rest.modify_welcome_screen`.
- Widgets: `WidgetSettings`, `WidgetEdit`, `Widget`, `Rest.widget_settings`, `Rest.modify_widget`, `Rest.widget`, `widget_image_url`.
- Vanity URL: `VanityURL`, `Rest.vanity_url`.
- Guild templates: `GuildTemplate`, `GuildTemplateEdit`, `Rest.guild_templates`, `Rest.guild_template`, `Rest.create_guild_template`, `Rest.sync_guild_template`, `Rest.modify_guild_template`, `Rest.delete_guild_template`.
- Onboarding: `GuildOnboarding`, `OnboardingPrompt`, `OnboardingPromptOption`, `OnboardingEdit`, `Rest.onboarding`, `Rest.modify_onboarding`.
- Integrations and incidents: `Integration`, `Rest.integrations`, `Rest.delete_integration`, `IncidentsData`, `IncidentActionsEdit`, `Rest.modify_incident_actions`.

### Stage instances, soundboard and application expressions
- Stage instances: `StageInstance`, `StageInstanceCreate`, `StageInstanceEdit`, `Rest.create_stage_instance`, `Rest.stage_instance`, `Rest.modify_stage_instance`, `Rest.delete_stage_instance`.
- Soundboard: `SoundboardSound`, `SoundboardSoundCreate`, `SoundboardSoundEdit`, `Rest.send_soundboard_sound`, `Rest.default_soundboard_sounds`, `Rest.guild_soundboard_sounds`, `Rest.guild_soundboard_sound`, `Rest.create_soundboard_sound`, `Rest.modify_soundboard_sound`, `Rest.delete_soundboard_sound`.
- Application emojis: `Rest.application_emojis`, `Rest.application_emoji`, `Rest.create_application_emoji`, `Rest.modify_application_emoji`, `Rest.delete_application_emoji`.
- Sticker packs: `StickerPack`, `Rest.sticker_packs`, `Rest.sticker_pack`.
- Forum tags: `ChannelEdit.available_tags` with validation and serialization.
- Gateway events for stage instances, soundboard sounds, emojis and stickers with typed accessors and REST cache invalidation.

### Entitlements, SKUs and subscriptions
- `Entitlement`, `EntitlementListOptions`, `EntitlementTestCreate`, `SKU`, `Subscription`, `SubscriptionListOptions` and entitlement/SKU/subscription constants.
- `Rest.entitlements`, `Rest.entitlement`, `Rest.consume_entitlement`, `Rest.create_test_entitlement`, `Rest.delete_test_entitlement`, `Rest.skus`, `Rest.sku_subscriptions`, `Rest.sku_subscription`.
- Gateway events `ENTITLEMENT_CREATE/UPDATE/DELETE` and `SUBSCRIPTION_CREATE/UPDATE/DELETE` with typed accessors and REST cache invalidation.

### Message and channel API coverage
- Message forwards: `MessageBuilder.forward`, `MessageBuilder.forward_in_guild` (type 1 `message_reference` with channel/guild ids; cannot be combined with replies or panels).
- Stickers: `MessageBuilder.sticker` (up to 3, duplicate rejection).
- Shared client themes: `SharedClientTheme`, `MessageBuilder.shared_client_theme` with color/angle/mix/base-theme validation.
- Attachment spoilers: `FileUpload.spoiler`, `MessageBuilder.keep_attachment_spoiler` and `is_spoiler` metadata.
- Expanded `Message` parsing: `message_reference`, `message_snapshots`, `sticker_items`, `shared_client_theme`, `flags`, `type`, `webhook_id`, `edited_timestamp`, `pinned` and raw `referenced_message`.
- File Upload modal components: `ModalBuilder.file_upload` builds a type 19 File Upload inside a Label (type 18) with `min_values`, `max_values`, `required` and `file_types` validation; modal submissions resolve uploaded attachments through `Event.values_for` and `Event.attachments`. Discord's `file_types` filters by file extension only and does not establish file-content safety; validate uploaded content server-side. `FileUpload` Show output reports metadata only and excludes uploaded bytes.
- Channel extras: `Rest.channel_member_permissions`, `Rest.channel_role_permissions`, `Rest.set_voice_status`, `Rest.follow_channel` (`FollowedChannel`), `Rest.add_group_recipient` (`GroupDmRecipient`) and `Rest.remove_group_recipient`.
- Gateway event `VOICE_CHANNEL_STATUS_UPDATE` populates `Event.channel`/`guild`/`text` and invalidates the REST cache.

### Performance investigation and optimization
- `AuditLog.parse`/`AuditEntry.parse`/`AuditChange.parse` now read JSON fields through borrowed views instead of cloning values: `bench_audit_parse` dropped from ~1.49 µs / 48 allocations to ~0.26 µs / 7 allocations on the same machine.
- Large 0.12 `Event` snapshots (AutoModeration rule/execution, stage instance, soundboard sound, entitlement, subscription) are stored as raw JSON strings and parsed lazily by the existing accessors, keeping `Event` small for dispatch and preserving `Event.clone()`.
- All 23 benchmarks were re-run on Blood 0.0.24 and compared with the published 0.11.0 baseline; results are recorded in `docs/PERFORMANCE.md` and `docs/performance-baseline.json` (the 0.11.0 raw baseline is preserved as `docs/performance-baseline-0.11.0.json`).

### Final engineering review fixes
- `GroupDmRecipient` Show output now redacts `access_token` (matching `Webhook` token redaction).
- `FileUpload` Show output now reports metadata (`name`, `size`, `description`, `content_type`, `spoiler`) and excludes uploaded bytes.
- Discord's File Upload `file_types` filters by file extension only and does not establish file-content safety; validate uploaded content server-side.
- AutoModeration keyword-preset metadata now parses numeric `presets` correctly; rule edits validate per-action metadata (timeout bounds, alert channel ids, custom message limits).
- Raw modal validation now enforces File Upload `required`/`min_values` rules and validates `file_types` (max 10, `image`/`video`/`audio` or dot-prefixed extensions).
- `GatewayTransport.Live` rejects connection id `0` without unsigned underflow and maps WebSocket errors to redacted detail labels (no URL, host or token).
- `MessageSnapshot.parse` rejects non-object payloads; `Message.referenced_message` stays empty for JSON `null`.
- Added 6 focused regression tests (435 total).

### Examples, benchmarks and docs
- Added 42 new native tests (435 total), including `automod_tests.blood`, `guild_settings_tests.blood`, `stage_soundboard_tests.blood`, `monetization_tests.blood`, `transport_tests.blood`, `verify_tests.blood`, `message_extras_tests.blood` and `channel_extras_tests.blood`.
- Updated `docs/API.md`, `docs/MIGRATION.md`, `docs/PERFORMANCE.md`, `docs/TESTING.md`, `docs/ROADMAP.md`, `README.md`, `CHANGELOG.md` and `docs/INSTALL.md`.

## Verification

Windows x86-64, Blood 0.0.24:

| Check | Result |
| --- | --- |
| `blood check apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: check` |
| `blood lint apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: 0 lint findings` |
| `blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello` | `picked=435 executed=435 passed=435 failed=0 skipped=0 refused=0` |
| `blood bench apps/bdiscord-bench --samples 10 --min-ms 200 --json` | 23 benchmarks, exit 0 |
| `blood build --dev apps/bdiscord-cli -o bdiscord` | ok |
| `blood build --dev apps/hello -o showcase` | ok |
| `./bdiscord.exe --version` | `bdiscord 0.12.0` |
| `./showcase.exe --demo` | Components V2 panel JSON, exit 0 |
| Independent Git-package consumer | 6 verified dependencies, check ok, lint `ok: 0 lint findings`, tests 4/4, build ok, run without token exits 2 |
| Management tour | check/build/offline run ok |

The 393 v0.11.0 baseline tests remain present (0 missing); 42 new tests bring the total to 435.

**Not verified:** Linux x86-64 and GitHub Actions. The GitHub Actions billing restriction is unresolved; CI workflows were preserved but not executed. Live Discord operations were not performed. Do not treat Windows results as cross-platform verification.

## Installation

Requirements: Blood 0.0.24, a native linker toolchain, and Git.

```sh
blood new mybot
cd mybot
blood pkg add github:ayoubboto/discord-blood@v0.12.0-preview --path apps/bdiscord --dry-run
# Paste the printed Grant lines into package.blood, then:
blood pkg add github:ayoubboto/discord-blood@v0.12.0-preview --path apps/bdiscord
# Add the caps list to the generated bdiscord dependency (see docs/INSTALL.md)
blood pkg lock
blood check
blood build --dev mybot.main -o mybot
DISCORD_BOT_TOKEN=... ./mybot
```

## Migration

0.12.0 is additive for 0.11.0 applications. Existing calls keep working; new struct fields have defaults and new REST functions are additive. See `docs/MIGRATION.md` for the full list. Notable points:

- Blood 0.0.24 is required. Re-run `blood pkg lock` and rebuild.
- `Event` gained typed accessors for AutoModeration, stage instances, soundboard sounds, emojis, stickers, entitlements and subscriptions. The six large new snapshot fields are stored as raw JSON strings and parsed lazily by the accessors; existing event literals keep working because all new fields have defaults.
- `MessageBuilder` gained `forward`, `forward_in_guild`, `sticker`, `shared_client_theme` and `keep_attachment_spoiler`; `FileUpload` gained `spoiler`; `ModalBuilder` gained `file_upload`.
- `Rest.add_group_recipient` takes a `GroupDmRecipient` struct instead of four adjacent string arguments.
- `RunReport.diagnostics_json()` is additive; `RunReport` fields are unchanged.
- `GatewayTransport` is a new service; production runs provide `GatewayTransport.Live` automatically through `Client.run_report`.

## Known limitations and deferred work

- Linux x86-64 and GitHub Actions verification are pending; no Linux package is included.
- Live Discord verification (AutoModeration, guild settings, stage/soundboard, monetization, forwards, file upload modals, channel extras) was not performed; it is a separate phase requiring explicit authorization.
- OAuth2 command permissions, HTTP interaction signature verification and voice/DAVE remain separate security-sensitive feasibility milestones and are not claimed as supported.
- TLS/crypto remain unaudited; use isolated development applications and guilds.
- WebSocket close handshake remains unverified.
- Live multi-sharding, live worker rate limits, Studio live modes and moderation remain unverified.
- This is a pre-release, not a stable release.
