# Historical roadmap and v0.10 proposal

> **Historical document:** Preserved from `docs/ROADMAP.md`. Current release status is in [ROADMAP.md](../ROADMAP.md), [CHANGELOG.md](../../CHANGELOG.md), [TESTING.md](../TESTING.md) and the [0.13.1-preview release notes](../release-notes-0.13.1-preview.md).
>
> This file preserves milestone progress records and the v0.10 proposal.

## v0.13.1 hotfix candidate

Security and repository quality hotfix on top of v0.13.0-preview. Fixes S-1 through S-10, preserves all 492 baseline tests and adds 15 security regression tests (507 total). No v0.14.0 work.

## v0.13.0 — Developer Experience & Reliability (preview candidate)

**Status:** M0-M8 complete for v0.13.0-preview. Authorized 60-minute live soak and controlled RESUME passed; p95 callback request-start latency was 718 ms versus the original 500 ms target (documented shortfall). No v0.14.0 work.

- **M0–M2:** compatibility guardrails, configuration/lifecycle, cooperative stop, typed contexts, bounded `StateStore`, structured command errors, REST action plans.
- **M3–M4:** composable checks/middleware, module lifecycle hooks, cooldown management, parameterized component routes with server-side ownership/authorization, acknowledgement-first `DeferredPlan`.
- **M5–M6:** bounded declarative `TaskSpec` scheduler, cooperative cancellation, timeout/saturation metrics, structured logging with field redaction, diagnostics.
- **M7–M8:** installation/quickstart/API/migration docs, small offline SDK example, meaningful regression tests, fresh consumer/build/package/benchmark verification, live soak checklist.
- **Scope:** universal Discord SDK; no product-specific reference bot. A standalone general-purpose bot demonstration is deferred until separate approval.
- **Known limits:** no arbitrary background callbacks or forced termination; `StateStore` is fixed-size in-memory; caller-provided log messages are not auto-sanitized; worker delivery logs remain stderr/counters; live soak pending.

---
## Discord Blood Roadmap — v0.12.1 Gateway Reliability Hotfix

**Status:** `v0.12.0-preview` published at `b41192a395d3c021d53d526b97250522f778d5b1` (435 passing native tests); `v0.12.1-preview` hotfix published as a GitHub pre-release from branch `hotfix/0.12.1`.
**Published baseline:** `v0.12.0-preview` at `b41192a395d3c021d53d526b97250522f778d5b1` (435 passing native tests, Blood 0.0.24).
**Target:** `v0.12.1-preview` (Blood 0.0.24).
**Prepared:** 2026-12-27.
**Scope:** Focused Gateway reliability hotfix only. No unrelated feature development, no standalone Studio application, no external runtime dependencies.

## v0.12.1 progress record

- **Branch:** `hotfix/0.12.1`, created from `v0.12.0-preview` (`b41192a395d3c021d53d526b97250522f778d5b1`).
- **Confirmed v0.12.0 defect:** redacted read timeouts no longer matched the production loop's `"timed out"` check, causing reconnect/resume loops or startup failure on live Gateway sessions.
- **Correction:** added `GatewayTransportErrorKind` (`Timeout`, `Closed`, `Transport`, `Protocol`, `Fatal`), a defaulted `kind` field on `GatewayTransportError`, classification helpers, structured timeout handling in `GatewayTransport.Live.next_event`, and production-loop continuation on `Timeout` / stop on `Fatal`. Redaction preserved.
- **Regression tests:** 6 new deterministic Blood-native tests; all 435 v0.12.0 tests preserved (0 missing); total **441/441**.
- **Live verification (Windows x86-64, Blood 0.0.24):** uninterrupted 5-minute Gateway session PASS (`connections=1 ready=1 acks=7`); controlled RESUME diagnostic PASS (`connections=2 ready=1 acks=4 interrupted=true resume_sent=1 resumed=1 recovery_acks=2`); guided button/select/modal interactions PASS; temporary channel cleaned up.
- **Live Linux:** not verified here; independent Linux review confirmed 435/435 tests, zero lint findings, Linux builds, 23 benchmarks and authenticated REST HTTP 200, but DNS resolution failed for native live networking.
- **Verification:** check ok; lint 0 findings; 441/441 tests; Gateway benchmarks re-run; CLI/showcase builds; independent consumer verification; archives and SHA-256 checksums prepared.
- **Deferred / separate feasibility milestones:** OAuth2 command permissions, HTTP interaction signature verification and voice/DAVE remain separate security-sensitive feasibility milestones and are not claimed as supported.

## v0.12.0 progress record

- **Branch:** `develop/0.12.0`, created from `c62ad6042b7962c41b9926c817c9385c77670738` (`v0.11.0-preview`).
- **M0 — Blood 0.0.24 compatibility and dependency migration: completed.** Migrated toolchain and dependencies to Blood 0.0.24; `package.lock` pins `http`, `schedule`, `tls`, `tls.io` and the test-only `verify` package at the v0.0.24 release commit. Blood 0.0.22 was preserved for rollback.
- **M1 — Blood-native production Gateway transport testing: completed.** Added `GatewayTransport`/`GatewayEvent`/`GatewayTransportError`/`GatewayTransport.Live`; the production loop runs on the injectable service; deterministic tests cover graceful close and RESUME; `verify` tests cover backoff, session-start planning, strict decimal parsing, percent encoding and character truncation.
- **M2 — Concurrency and lifetime reliability: completed.** `GatewayTransport.Live` holds its mutex only around the connection slot, never across blocking socket operations, and aborts remaining connections on shutdown. Added `RunReport.diagnostics_json()` with identifier-free structured diagnostics.
- **M3 — AutoModeration: completed.** Added rule/action/trigger/execution models, builders, constants, REST endpoints, gateway events, typed accessors and cache invalidation.
- **M4 — Advanced guild management: completed.** Added welcome screen, widgets, vanity URL, guild templates, onboarding, integrations and incident actions.
- **M5 — Stage instances and soundboard: completed.** Added stage instance and soundboard models/builders/endpoints, application emojis, sticker packs, forum `available_tags`, gateway events and accessors.
- **M6 — Application expressions: completed.** Application emoji CRUD, sticker pack listing/lookup, emoji/sticker gateway events and forum tags.
- **M7 — Entitlements, SKUs and subscriptions: completed.** Added models, constants, REST endpoints, monetization gateway events and accessors.
- **M8 — File Upload modal components: completed.** `ModalBuilder.file_upload` builds type 19 inside Label (type 18) with validation; modal submissions resolve uploaded attachments through `Event.values_for`/`Event.attachments`.
- **M9 — Remaining message and channel API coverage: completed.** Message forwards, stickers, shared client themes, attachment spoilers, expanded message parsing, channel member/role permissions, voice status, channel following, Group DM recipients and `VOICE_CHANNEL_STATUS_UPDATE`.
- **M10 — Performance investigation and optimization: completed.** Audit parsing now uses borrowed JSON views (`bench_audit_parse` ~1.49 µs/48 allocs → ~0.26 µs/7 allocs); large new `Event` snapshots are stored as raw JSON and parsed lazily by accessors; all 23 benchmarks re-run on Blood 0.0.24 and compared with the 0.11.0 baseline.
- **M11 — Documentation and release preparation: completed.** Updated API/MIGRATION/TESTING/PERFORMANCE/ROADMAP/README/CHANGELOG/INSTALL and added 0.12.0 release notes; prepared local source and Windows archives with SHA-256 checksums.
- **Verification (Windows x86-64, Blood 0.0.24):** `blood check` ok; `blood lint` 0 findings; **435/435 native tests passed** (393 baseline + 42 new); 23 benchmarks; CLI and showcase builds; independent consumer verification. Linux and GitHub Actions remain unverified because the GitHub Actions billing restriction is unresolved.
- **Deferred / separate feasibility milestones:** OAuth2 command permissions, HTTP interaction signature verification and voice/DAVE remain separate security-sensitive feasibility milestones and are not claimed as supported. Live Discord operations were not performed.

## v0.11.0 progress record

- **Branch:** `develop/0.11.0`, created from `main` at `741e28dbab3924e29b8c471fe17984b1a2c7253b`.
- **M0 — Shared plumbing: completed.** Added `RestRequest.reason`, `Rest.request_reason`/`checked_reason` with `X-Audit-Log-Reason` encoding and validation, complete Discord `PERM_*` constants, `permission_name`/`permission_bit_label`, and shared validators.
- **M1 — Guild, channel, member, role management and permissions: completed.** Added extended models, `GuildEdit`/`ChannelEdit`/`MemberEdit`/`RoleEdit`/`RolePosition`/`GuildPreview`, guild/channel/member/role CRUD endpoints, overwrite endpoints, `Channel.effective_permissions`/`effective_permissions_in_thread`, timeout handling, thread-specific permissions, hierarchy helpers and managed-role checks.
- **M2 — Moderation and audit logs: completed.** Added bans, bulk bans, timeouts, pruning, bulk message deletion (preserving 2–100 and 14-day rules), typed `AuditLog`/`AuditEntry`/`AuditChange` and `Rest.audit_log`.
- **M3 — Scheduled events, expanded events and collectors: completed.** Added `ScheduledEvent`/builder/edit/user models, CRUD/status/users endpoints, `VoiceState`/`Presence`, expanded `Event` snapshots and `event_from` coverage, and reaction collectors with remove/readd-safe deduplication.
- **M4 — Attachments and additional coverage: completed.** Added `Attachment`, `FileUpload`, multi-file multipart, `MessageBuilder.attach`, `Rest.send_message`, webhook files, invites, emojis, stickers, channel/message reads, pins, typing, crossposting and thread members. Upload limits follow current Discord defaults: 20 MiB default per file (higher limits may apply for Nitro/boosted servers), 25 MiB per request, up to 10 files.
- **M5 — Docs, example, benchmarks and release candidate: completed.** Added `examples/management-tour/`, 7 new native benchmarks (23 total) with `black_box` guards, updated API/MIGRATION/TESTING/PERFORMANCE/README/CHANGELOG/release notes, and prepared local release archives.
- **Verification (Windows x86-64, Blood 0.0.22):** `blood check` ok; `blood lint` 0 findings; **393/393 native tests passed** (344 baseline + 49 new); 23 benchmarks; CLI and showcase builds; independent consumer verification. Linux and GitHub Actions remain unverified because the GitHub Actions billing restriction is unresolved.
- **Deferred:** scheduled-event recurrence rules, File Upload modal component, AutoMod, advanced guild settings, soundboard, stage instances, entitlements, voice/DAVE, HTTP interaction servers and command permissions requiring Bearer/OAuth2.

**How to read this document**


| Label | Meaning |
| --- | --- |
| **Shipped (0.9)** | Exists in `c0ced283` and is covered by the 277 native tests and/or the 0.9 documentation. |
| **Proposed (0.10)** | Design proposed in this document. **Not implemented.** |
| **Deferred (0.11+)** | Investigated here, deliberately excluded from 0.10.0. |
| **Blocked** | Requires a Blood 0.0.22 language/runtime/ecosystem change or an external dependency. |

Every code block marked *Proposed* is a design sketch, not a claim that the API works today.

**Progress record**

- **Branch:** `develop/0.10.0`, created from the published baseline `c0ced2836e74793aa77954c91db1d0f523afe70a`.
- **Milestone 1 — Independent package installation: completed (Windows x86-64 local verification; Linux/GitHub Actions not run yet).**
  - `apps/bdiscord` is now a library package (no `entry`, no `ffi`) with `http` from official `.Blood` packages; `apps/bdiscord-cli` is the CLI wrapper (`entry: "bdiscord_cli.main"`, `ffi: Ffi {}`, dep `bdiscord`). The `bdiscord` namespace, CLI commands and executable name are unchanged.
  - `workspace.blood` now lists `apps/*` and the `http -> schedule/tls/tls.io` grants; `package.lock` pins `http`, `schedule`, `tls`, `tls.io` at Blood `0d07ddcf8972`.
  - The historical vendored `std/` and `pkg/` snapshot was **moved, not deleted**, to `vendor/blood-6e78ffe/`. Impact: the workspace no longer builds against the 6e78ffe snapshot; Blood 0.0.22 auto-detects a root `std/` directory and then rejects the official `.Blood` packages, so the snapshot cannot stay at the root while using official packages. The files remain available for reference and upstream notices.
  - Added `docs/INSTALL.md`, `examples/minimal-bot/`, updated `README.md`, `apps/bdiscord/README.md`, `docs/index.md`, `docs/API.md`, `CHANGELOG.md`, `docs/TESTING.md` and `.github/workflows/ci.yml`.
  - Verified on Windows x86-64 with Blood 0.0.22: `blood pkg lock` (4 verified dependencies), `blood check` (ok), `blood lint` (0 findings), `blood test --engine native` (**277/277 passed**), `blood build --dev apps/bdiscord-cli -o bdiscord` (ok, `bdiscord --version` → `bdiscord 0.10.0`), `blood build --dev apps/hello -o showcase` (ok, `--demo` JSON).
  - Independent Git-package consumer verified outside the workspace: a temporary local Git repo tagged `v0.10.0-preview`; `blood pkg add file:///... --tag v0.10.0-preview --path apps/bdiscord`; `blood pkg lock` (5 verified dependencies); consumer `blood check` (ok); `blood build --dev -o mybot` (ok); run without token → `Set DISCORD_BOT_TOKEN`, exit 2. No `allow_ffi`, `ffi` declaration or `std.os.Libc` in the consumer.
  - Not verified: Linux x86-64 and GitHub Actions. The CI workflow was updated but not executed here.
  - No commits, pushes, tags or live Discord operations were performed.
- **Milestone 2 — Developer experience: completed (Windows x86-64 local verification; Linux/GitHub Actions not run yet).**
  - Added `INTENT_*` constants, `ClientConfig` (`default`, `guild_bot`, `validate`) and `Client.new`; default intents remain GUILDS only.
  - Added `Reply.defer`, `Reply.defer_update`, `Reply.followup`, `Reply.followup_ephemeral`, `Reply.followup_data`, `Reply.edit_original`, `Reply.edit_original_data`, `Reply.delete_original`, `MAX_FOLLOWUPS` (25), and builder `.update()` helpers (`EmbedBuilder`, `RowBuilder`, `PanelBuilder`, `MessageBuilder`, `update(data)`).
  - Extended the delivery worker with a post-response plan: callback → edit/delete original → ordered follow-ups, using the run worker rate book, bounded queues, expiry and existing delivery counters; tokens stay in the worker. `reply_valid_for` allows post plans only for callback kinds 4/5/6/7, rejects edit+delete conflicts, invalid JSON and more than 25 follow-ups.
  - Added `MessageBuilder` (content, up to 10 embeds with 6000-char aggregate, up to 5 action rows, or one Components V2 panel; `reply_to`, `ephemeral`, `suppress_notifications`, `allowed_mentions`, `build`, `reply`, `update`, `send`) and `AllowedMentions` (`none`, `users`, `roles`, `everyone`, `reply_user`).
  - Added typed `Event` accessors (`values_for`, `member`, `message`, `role`) and populated message/member/role snapshots in `event_from`; added `Role.parse`.
  - Added `SlashBuilder` options `user_option`, `channel_option`, `role_option`, `mentionable_option`, `number_option`, `signed_integer_option`, choices `choice`, `integer_choice`, `number_choice`, and `min_length`; fixed duplicate-option detection so choice names do not collide with later option names.
  - Added `Client.register_global` and `Client.sync_global`; `sync_guild`/`sync_global` share the same read-before-write comparison.
  - Added `ApiError` predicates (`is_rate_limit`, `is_not_found`, `is_forbidden`, `is_server_error`, `is_transport`, `retry_after_ms`) and `CommandModule.on_failure` (module handler takes precedence over the client handler).
  - Added 26 native tests in `dx_tests.blood`, `slash_options_tests.blood`, `message_builder_tests.blood`, `reply_followup_tests.blood` and `global_sync_tests.blood`.
  - Verified on Windows x86-64 with Blood 0.0.22: `blood check` (ok), `blood lint` (0 findings), `blood test --engine native` (**303/303 passed**), `blood build --dev apps/bdiscord-cli -o bdiscord` (ok, `bdiscord 0.10.0`), `blood build --dev apps/hello -o showcase` (ok, `--demo` JSON).
  - Not verified: Linux x86-64 and GitHub Actions. No commits, pushes, tags or live Discord operations were performed.
- **Milestone 3 — Discord API expansion: completed (Windows x86-64 local verification; Linux/GitHub Actions not run yet).**
  - **Context menus:** `ContextMenuBuilder`, `Client.context_menu`, `CommandModule.context_menu`, `Event.command_type`/`target_id`/`target_user()`/`target_message()`, `Client.commands()` types 2/3 with 15+15 limits, `sync_guild`/`sync_global` compare `(type, name)` and metadata.
  - **Modern modals and modal collectors:** `ModalBuilder.select`, `user_select`, `role_select`, `mentionable_select`, `channel_select`, `radio`, `checkbox_group`, `checkbox`, `color`; `SelectOption`; nested Label parsing in `read_fields`; extended modal validation; `Collector.new`, `Client.collect`, modal collector matching (`source_message`/`origin_id` optional), `Event.collected` values.
  - **Extended selects/buttons:** `RowBuilder.select_options`, `role_select`, `mentionable_select`, `channel_select`, `button_emoji`, `link_emoji`, `emoji_json`.
  - **Advanced Components V2:** `PanelBuilder.spoiler`, `action_row`, `section_thumbnail`, `section_link`, 40-component limit, `build_checked` aggregate 4000-character text limit (used by `reply`/`update`/`MessageBuilder.panel`; `build` keeps 0.9 per-text behaviour for existing tests).
  - **Webhooks:** `Webhook`, `WebhookOptions`, `Webhook.new`/`from_url`/`execute`/`edit_message`/`delete_message`/`get_message`; `Rest.create_webhook`/`channel_webhooks`/`guild_webhooks`/`webhook`/`modify_webhook`/`delete_webhook`; empty-token `/webhooks/` execution with Authorization omitted.
  - **Threads/forums:** `Thread`, `Thread.parse`, `ForumTag`, `Channel` forum fields, `Channel.start_thread`/`start_thread_from_message`/`start_forum_thread`/`active_threads`/`archived_threads`, `Thread.edit`/`join`/`leave`/`add_member`/`remove_member`, `Event.thread()`.
  - **Polls:** `PollBuilder`, `PollAnswer`, `Poll`, `Poll.parse`, `MessageBuilder.poll`, `Message.poll`, `Event.poll()`, `Rest.end_poll`/`poll_voters`.
  - **Reactions:** `Reaction`, `Rest.remove_reaction`/`remove_user_reaction`/`clear_reactions`/`clear_emoji_reactions`/`reaction_users`, `Message.reactions`, reaction remove-all/emoji event decoding.
  - **Application-command metadata/localization:** `SlashBuilder.contexts`/`integration_types`/`nsfw`/`localize_name`/`localize_description`/`localize_option_name`/`localize_option_description`; `ContextMenuBuilder.localize_name`; sync compares localization/context metadata.
  - **Stretch features deferred to 0.11.0:** guild/member/role management and scheduled events, as approved.
  - Added 37 native tests in `context_menu_tests.blood`, `command_metadata_tests.blood`, `modal_components_tests.blood`, `modal_collector_tests.blood`, `panel_v2_tests.blood`, `webhooks_tests.blood`, `threads_tests.blood`, `polls_tests.blood` and `reactions_tests.blood`; total **340 native tests**.
  - Verified on Windows x86-64 with Blood 0.0.22: `blood check` (ok), `blood lint` (0 findings), `blood test --engine native` (**340/340 passed**), `blood build --dev apps/bdiscord-cli -o bdiscord` (ok, `bdiscord 0.10.0`), `blood build --dev apps/hello -o showcase` (ok, `--demo` JSON).
  - Not verified: Linux x86-64 and GitHub Actions. No commits, pushes, tags or live Discord operations were performed.
- **Milestone 4 — Performance and reliability: completed (Windows x86-64 local verification; Linux/GitHub Actions not run yet).**
  - Added 16 native Blood benchmarks in `apps/bdiscord-bench/bench.blood` covering dispatch (slash 1/10/100 routes, button, modal, deferred empty reply), cache hit/miss/put, rate book wait/observe, JSON decode/string, percent encoding, Gateway backoff/due. The benchmarks live in a separate `apps/bdiscord-bench` package because `std.perf.Bencher.step` requires the root machine capability; keeping them in the library package made independent consumer `blood check` fail. `blood bench apps/bdiscord-bench` runs them.
  - Recorded the raw baseline in `docs/performance-baseline.json` and the methodology/results in `docs/PERFORMANCE.md` (AMD Ryzen 7 7800X3D, Windows NT 10.0.26300.0, Blood 0.0.22, `-O3`). Highlights: deferred dispatch ~127 ns/iter with 0 allocations; `reply("ok")` dispatch ~282 ns/iter with 6 allocations / 904 bytes; 100-route scan ~775 ns/iter; cache hit ~126 ns/iter allocation-free; cache miss ~59 ns/iter allocation-free; `RateBook.wait_ms` ~127 ns/iter; `json_string` ~11 ns/iter; `next_backoff` ~0.46 ns/iter; `GatewaySession.due` ~0.52 ns/iter; benchmark peak RSS ~4 MiB. Startup medians: `showcase --demo` 5.30 ms, `bdiscord --version` 5.41 ms (10 runs, process wall clock). The benchmark functions use `black_box` where the compiler could otherwise constant-fold the measured helper; the IR was inspected to confirm the measured calls remain in the loop.
  - Added 4 `@budget` tests in `apps/bdiscord/bench_budget_tests.blood` for dispatch, cache hit, rate wait, Gateway helpers and `json_string`; total **344 native tests**.
  - Verified on Windows x86-64 with Blood 0.0.22: `blood check` (ok), `blood lint` (0 findings), `blood test --engine native` (**344/344 passed**), `blood bench apps/bdiscord-bench` (16 benchmarks), `blood build --dev apps/bdiscord-cli -o bdiscord` (ok, `bdiscord 0.10.0`), `blood build --dev apps/hello -o showcase` (ok, `--demo` JSON). Independent Git-package consumer (final tree): `blood pkg add`, `blood pkg lock` (5 verified dependencies), `blood check` ok, `blood build` ok, run without token → exit 2; feature-tour example check/build/offline run ok (exit 0).
  - Not verified: Linux x86-64 and GitHub Actions. No commits, pushes, tags or live Discord operations were performed.
- **Release candidate prepared (uncommitted, awaiting approval).** Local artifacts: `discord-blood-0.10.0-preview-source.tar.gz` (source tree, no binaries/credentials/local stores), `discord-blood-0.10.0-preview-windows-x86_64.zip` (Windows binaries + source workspace + docs + examples + licenses) and `SHA256SUMS`. The source archive was extracted and re-verified (`blood check` ok, 344/344 tests); the Windows package was extracted and its binaries ran (`bdiscord --version` → `bdiscord 0.10.0`, `showcase --demo` ok). A Linux x86-64 package was not built in this Windows-only pass. Live verification remains a separate phase requiring explicit authorization.

**Contents**

1. [Executive summary](#1-executive-summary)
2. [Baseline: what v0.9.0-preview already provides](#2-baseline-what-v090-preview-already-provides)
3. [Competitive feature comparison](#3-competitive-feature-comparison)
4. [Priority 1 — Package installation](#4-priority-1--package-installation)
5. [Priority 2 — Developer experience](#5-priority-2--developer-experience)
6. [Priority 3 — New Discord capabilities](#6-priority-3--new-discord-capabilities)
7. [Priority 4 — Performance and reliability](#7-priority-4--performance-and-reliability)
8. [Implementation milestones](#8-implementation-milestones)
9. [Acceptance criteria](#9-acceptance-criteria)
10. [Risks and mitigations](#10-risks-and-mitigations)
11. [Proposed v1.0.0 roadmap](#11-proposed-v100-roadmap)
12. [Open questions for approval](#12-open-questions-for-approval)
- [Appendix A — Baseline verification record and known limitations](#appendix-a--baseline-verification-record-and-known-limitations)
- [Appendix B — Blood 0.0.22 constraints cheat sheet](#appendix-b--blood-0022-constraints-cheat-sheet-for-api-design)
- [Appendix C — Research sources](#appendix-c--research-sources-accessed-2026-12-27)
- [Appendix D — Proposed file/module layout](#appendix-d--proposed-filemodule-layout-for-0100)
- [Appendix E — Glossary](#appendix-e--glossary)

---

## 1. Executive summary

Discord Blood 0.9.0-preview closed the F-001/F-002 audit phase with a solid, well-tested foundation: REST transport with rate-limit handling and caching, a Gateway session state machine with resume and sharding, typed slash commands, buttons, selects, modals, Components V2 panels, embeds, pagers, typed forms, command modules, cooldowns, observers, reminders, permissions, models, delivery metrics and a CLI. All 277 native tests pass on Windows x86-64; the reviewed tree passed 250 tests on Linux x86-64.

The SDK is now ready to move from "audit-hardened preview" to "pleasant to install and use". v0.10.0 has four priorities:

1. **Package installation (P1).** Make Discord Blood installable into an independent Blood project with `blood pkg add`, without cloning the development workspace. This is currently broken by the package layout; the root causes were reproduced and a fix was verified in a temporary workspace (Section 4).
2. **Developer experience (P2).** Reduce boilerplate and magic values: typed client configuration and intents, first-class deferred/follow-up/update replies, a `MessageBuilder`, typed event accessors, complete slash-command options, global registration/sync, better error helpers and module improvements (Section 5).
3. **New Discord capabilities (P3).** Ship the highest-value missing features: context menu commands, modern modal components, follow-up messages and deferred responses, modal interaction collectors, webhooks, threads and forums, polls, reactions, complete application-command options, and advanced Components V2. Guild/member/role management and scheduled events are designed here and scheduled for 0.10.0 stretch or 0.11.0. Voice is investigated and explicitly blocked by Blood 0.0.22 (Section 6).
4. **Performance and reliability (P4).** Add a reproducible `blood bench` harness, record baselines for memory, dispatch throughput, concurrent interactions, REST handling, Gateway recovery, cache efficiency and startup, and add `@budget` tests for hot paths. Known CI, Linux, TLS and live-verification limitations are tracked separately and are not allowed to turn this release into another audit (Section 7).

**What success looks like**

- A new user can run `blood new mybot`, add Discord Blood with `blood pkg add`, paste the printed grants, write the minimal bot from Section 4.6, and have `blood check` and `blood build` succeed on Windows and Linux.
- Existing 0.9 applications continue to compile and behave the same. All 277 existing native tests pass unchanged; new features add new tests.
- Every proposed public API in this document is either implemented with tests and documentation, or explicitly deferred. No API is documented as working before it exists.
- `blood check`, `blood lint` (zero findings), `blood test --engine native`, and both development builds pass.
- Benchmarks are recorded and compared against the 0.9 baseline; no unexplained regression.
- The release candidate is presented for approval with source archive, Windows/Linux packages, SHA-256 checksums, changelog, release notes, API docs and a migration note.

**Non-goals for 0.10.0**

- Voice connections (blocked; see Section 6.15).
- Full Discord API parity (OAuth2, monetization/entitlements, activities, RPC, social SDK, auto-moderation, stage instances, soundboard, etc.).
- A standalone Studio application or a hosted service.
- External runtime dependencies or non-Blood SDK/test code.
- Breaking changes to the 0.9 public API (additive changes and documented deprecations only).
- Re-running the F-001/F-002 audit or expanding it into a new audit programme.

---

## 2. Baseline: what v0.9.0-preview already provides

This section is deliberately precise so the roadmap does not claim that shipped functionality is missing. The inventory is based on the source at `c0ced283` and the 0.9 documentation.

### 2.1 Transport, Gateway and runtime

| Area | Shipped in 0.9.0-preview | Notes / limits |
| --- | --- | --- |
| REST transport | `Rest.new(token)`, `Rest.request`, `Rest.send`, `Rest.edit`, `Rest.delete_message`, `Rest.react`, `Rest.upload`, `Rest.audit`, `Rest.checked` (typed `ApiError`), `Rest.get_cached`, `Rest.clear_cache`, `Rest.prune_cache`, `Rest.sync_epoch`, `Rest.apply_event`, `Rest.book`, `Rest.adopt` | API v10; 30 s max rate wait; 3 retries; 128-entry, 60 s GET cache; single-file upload up to 10 MiB; audit page 1–100; `Rest.checked` returns kind/status/Discord code/retry ms. |
| Rate limiting | `RateBook`, `RateLimit`, `rate_limit_of`, `retry_after_ms`, `seconds_to_ms`, `backoff_ms`, `jitter_offset`, `WorkerLimits` | Per-route, bucket and global deadlines; shared worker book per run; no lock held across HTTP; retained `Rest` clients have independent books. |
| Gateway | `GatewaySession` state machine, `identify_payload`, `identify_for`, `shard_identify`, `resume_payload`, `heartbeat_payload`, `hello_interval`, `gateway_opcode`, `trusted_resume`, `is_fatal_close`, `fresh_session`, `next_backoff` | Gateway v10; identify/resume/heartbeat; missing-ACK guard; reconnect backoff 1→2→4→8→10 s; fatal close classification (4004, 4010–4014); normal close only on graceful exit. |
| Sharding | `Client.shard_id`, `Client.shard_count`, `SessionStartLimit`, `session_start_plan`, `Discovery.parse`, `StartGate`, `acquire_identify`, `refresh_gate`, `gate_gate`, `should_retry`, `gate_should_retry`, `MAX_SHARD_ATTEMPTS` | Manual `--shard` and `--auto-shards` launcher; process-local coordination; live multi-sharding unverified. |
| Run lifecycle | `Client.run`, `Client.run_managed`, `Client.run_report`, `RunReport`, `RunSignals`, `run_completion`, `outcome_report`, `merge_worker_failure`, `GatewayMetrics`, `RunReport.resume_verified`, `probe_resume`, `--resume-check` | Structured completion (`completed`, `startup_failed`, `transport_exhausted`, `cancelled`, `fatal`, `worker_failed`); close state (`none`, `aborted`, `close_requested`); recovery diagnostic. |
| Delivery workers | `Delivery`, `accepted`, `late_deferral`, `LATE_DEFERRAL_NS`, `DeliveryMetrics` (8 counters), bounded ack/work FIFOs | Interaction callback and deferred edit are separate outcomes; queue saturation, expiry, local rate-limit suppression and duplicate interactions are counted. |
| Interaction dedupe | `InteractionSeen`, `ack_accepted` | Bounded dedupe window; ack accepted only on HTTP 200/204. |

### 2.2 Interactions, components and builders

| Area | Shipped in 0.9.0-preview | Notes / limits |
| --- | --- | --- |
| Slash commands | `Client.command`, `Client.on_command`, `Client.slash`, `SlashBuilder` (`text_option`, `bool_option`, `integer_option`, `attachment_option`, `sub`, `group`, `suggest_text`, `permission`), `suggestions`, autocomplete route | Chat-input commands only; text/bool/integer/attachment options; subcommands and one group level; required-before-optional; guild registration/sync. |
| Context menu commands | — | Not supported: no builder, no registration type 2/3, no target decoding. |
| Buttons | `RowBuilder.button` (styles 1–4), `RowBuilder.link` (style 5), `Card.button` | Labels 1–80 chars; custom IDs 1–100 chars; up to 5 per row; no emoji/disabled/premium buttons. |
| Select menus | `RowBuilder.select` (string, labels only), `RowBuilder.user_select`, `Card.select` | String select 1–25 options; user select; no role/mentionable/channel selects, no descriptions/emoji/defaults, no min/max values, no multi-select. |
| Modals | `ModalBuilder` (Label + text input only), `modal()` legacy helper, `TextForm` (up to 5 required text fields), `Event.required_text`, `Event.uint`, `Event.boolean` | Text inputs only in builders; validation already accepts more modal control types (3, 21, 22, 23, 28) but builders/parsing do not expose them. |
| Components V2 | `PanelBuilder` (Container 17, Text Display 10, Separator 14, Section 9 with primary button accessory, Media Gallery 12), flag 32768 | No thumbnail, file, action row inside container, spoiler, collapsible, overflow menu; no aggregate 40-component or 4000-char text check. |
| Embeds | `EmbedBuilder` (title, description, author name/link, URL, colour, footer text, image, thumbnail, up to 25 fields, 6000-char total) | One embed per `Card`/reply; no timestamp, footer icon, author icon, multiple embeds. |
| Cards | `Card` (content, one embed, up to 5 buttons, one string select, private reply) | Legacy convenience builder; mention-safe. |
| Pagers | `Pager` (2–12 pages, title ≤200 chars, page ≤2000 chars, TTL ≤900,000 ms), `Pager.open`, `DispatchState.prune_views` | Owner/guild/channel/origin/message-bound; `db:p:` prefix reserved; max 64 panels; lost on replacement READY/shutdown/restart. |
| Observers | `Client.listen`, `Client.subscribe`, `Client.unsubscribe`, `Event.notes` | Synchronous, ordered, return a note string; no reply capability. |
| Collectors | `Collector` (messages, button, select), `Collector.accept`, `Collector.cancel`, `Collector.ended`, `StreamState.sweep`, `StreamState.cancel_all` | Fixed author/channel scope; limit ≤100; no modal or reaction collectors; no callbacks (state via `Event.collected`/`collection_complete`). |
| Replies | `Reply` (kind 4/5/6/7/8/9, data, channel, pager), `reply`, `ephemeral`, `announce`, builders `.reply()`, `suggestions` | Deferred kinds 5/6 are possible via `Reply { kind: 5 }`; no first-class follow-up/edit-original/delete-original/update helpers. |

### 2.3 Developer surface

| Area | Shipped in 0.9.0-preview | Notes / limits |
| --- | --- | --- |
| Client | `Client` (intents, prefix, routes, builtins, interaction_scope, schedule, collectors, observers, failure_handler, shard_id/count, probe_resume), `Client.on`, `Client.dispatch`, `Client.dispatch_at`, `Client.notify`, `Client.commands`, `Client.start`, `Client.register` | Magic intent numbers; `Client.start` requires a fixed `provide` block; guild-only registration. |
| Modules | `CommandModule` (`guard`, `command`, `component`, `remind`), `Cooldown`, `CommandFailure`, `Client.on_failure`, `Client.mount`, `Client.unmount`, `Client.replace_module`, `DispatchState` | Atomic mount/replace; guards, cooldowns, observers, single responder; no context-menu or per-module failure handler. |
| Sync | `Client.sync_guild`, `CommandChanges` | Read-before-write; upsert only; never deletes unrelated commands; compares type 1 only. |
| Permissions | `PERM_ADMINISTRATOR`, `PERM_MANAGE_CHANNELS`, `PERM_MANAGE_MESSAGES`, `PERM_MANAGE_ROLES`, `has_permission`, `member_permissions`, `required_permission`, `command_allowed`, `default_member_permissions_suffix`, `permission_label`, `strict_decimal`, `valid_id` | Channel overwrite resolution and role hierarchy in `models.blood`; only four permission constants exported. |
| Models | `Guild`, `Channel`, `Member`, `Role`, `Message`, `Overwrite`, `ApiError`, `Page`, `Channel.history`, `Channel.send`, `Message.edit`, `Message.link`, `Guild.member_permissions`, `Guild.highest_position`, `Guild.outranks`, `Channel.permissions_for` | Selected fields only; no thread/forum/poll/scheduled-event/webhook models. |
| Cache | `Cache` (cap, TTL), `Cache.get`, `Cache.put`, `Cache.prune`, `Rest.prune_cache` | Saturated expiry arithmetic; disabled caches store nothing; no cross-process sharing. |
| CLI | `bdiscord` commands (`whoami`, `guilds`, `channels`, `channel`, `member`, `user`, `call`, `send`, `send-embed`, `send-button`, `edit`, `delete`, `messages`, `message-ids`, `purge`, `react`, `thread`, `create-channel`, `channel-rename`, `channel-delete`, `roles`, `role-create`, `role-delete`, `role-give`, `role-take`, `register-commands`, `commands`, `listen`, `slash`) | Built-in routes; `slash` dry-run allowlist of 8 local names; `register-commands` is a bulk overwrite. |
| Examples | `apps/hello` (showcase, workshop, studio, live, recovery), `apps/bdiscord` tests | All application, example and test source is Blood. |

### 2.4 Verification baseline

| Check | Result |
| --- | --- |
| `blood check apps/bdiscord apps/hello` | `ok: check` |
| `blood lint apps/bdiscord apps/hello` | `ok: 0 lint findings` |
| `blood test --engine native apps/bdiscord apps/hello` | `picked=277 executed=277 passed=277 failed=0 skipped=0 refused=0` (Windows x86-64, after F-001/F-002) |
| `blood build --dev apps/bdiscord -o bdiscord` | ok |
| `blood build --dev apps/hello -o showcase` | ok |
| Linux x86-64 | Reviewed tree `3d391c6` passed check, lint, 250 native tests and both builds; F-001/F-002 (277 tests) verified on Windows only. Public probe failed at DNS on Linux. |
| Live verification | 0.9 production recovery passed at `a5824e4` (READY, RESUMED, 2 recovery acks, close requested). Close handshake unverified. Multi-sharding, live worker rate limits, Studio live modes and moderation remain unverified. |
| Package installation | **Broken** for an independent project; see Section 4. |

### 2.5 What is partial (not missing)

These capabilities exist but are narrower than the Discord API or the mature libraries:

- **Deferred responses:** `Reply { kind: 5 }` and `Reply { kind: 6 }` are accepted and validated; the worker edits `@original` for built-in slow commands only. Custom handlers have no follow-up, edit-original or delete-original API.
- **Components V2:** a useful subset (container, text display, separator, section with button, media gallery) exists; the full component set and aggregate limits do not.
- **Modals:** text inputs work through `ModalBuilder`, `modal()` and `TextForm`; select/radio/checkbox/colour/file-upload modal controls do not.
- **Collectors:** message, button and select collectors work; modal and reaction collectors do not.
- **Webhooks:** raw `Rest.request` can call any webhook endpoint; there is no typed `Webhook` client or webhook management helper, and interaction follow-ups are not exposed.
- **Threads/forums:** the CLI and raw REST can create a public thread; there is no typed thread/forum model, member management, tag support or thread event decoding.
- **Guild/member/role management:** raw `Rest.request` and the CLI cover several operations; there are no typed, validated helpers for member edit/kick/ban, role CRUD/positions or channel management.
- **Reactions:** adding the bot's own reaction works; removing reactions, clearing reactions and listing reactors do not.
- **Application commands:** chat-input commands with a subset of option types work; context menus, user/channel/role/mentionable/number options, choices, min length, localization, contexts, integration types, NSFW, global registration/sync and command permissions do not.
- **Message sending:** `Card`, `EmbedBuilder`, `RowBuilder` and `PanelBuilder` cover common cases; multiple embeds, files with components, polls, replies/forwards, custom allowed mentions and message flags beyond ephemeral/Components V2 do not.

---

## 3. Competitive feature comparison

### 3.1 Method and sources

- **Discord Blood:** source inspection of `c0ced283` (`apps/bdiscord/*.blood`, `docs/API.md`, `docs/ARCHITECTURE.md`, `docs/TESTING.md`, `docs/WORKSHOP.md`, `docs/STUDIO.md`, `CHANGELOG.md`, `apps/hello/*.blood`).
- **Blood 0.0.22:** `blood --version`, `blood --help`, `blood pkg -h`, `blood build -h`, `blood bench -h`, `blood guide` topics (`overview`, `packages`, `language`, `ownership`, `effects`, `concurrency`, `testing`, `perf`, `traps`), and the bundled `std`/`pkg` sources.
- **Discord API:** official documentation at `docs.discord.com/developers` (application commands, interactions, components reference, message, webhook, poll, scheduled event, threads, voice, webhook events), accessed 2026-12-27.
- **discord.js:** `discord.js.org` package docs and `discordjs.guide` (collectors, webhooks, display components, builders), accessed 2026-12-27.
- **discord.py:** `discordpy.readthedocs.io` (interactions API, `discord.ext.commands`, UI kit, changelog for 2.7.x), accessed 2026-12-27.

### 3.2 Master comparison

Legend: **Yes** = first-class, documented support; **Partial** = some support or lower-level/raw support; **No** = not built in; **External** = separate package/dependency; **Blocked** = not feasible in Blood 0.0.22 without external dependencies.

| Capability | Discord Blood 0.9 | discord.js | discord.py | Discord API | Notes |
| --- | --- | --- | --- | --- | --- |
| Install into an independent project | **No** (workspace archive only; `blood pkg add` currently fails check) | Yes (`npm install discord.js`) | Yes (`pip install discord.py`) | n/a | P1 fixes this. |
| Client init / config | Partial (`Client { intents: 33281 }`, public fields) | Yes (`new Client({ intents })`) | Yes (`commands.Bot(...)`) | n/a | P2 adds `ClientConfig`/intent constants. |
| Slash commands | Yes (chat input; text/bool/int/attachment options; subcommands/groups; autocomplete) | Yes | Yes | Yes | 0.10 adds remaining option types/choices/localization/contexts. |
| Context menu commands (USER/MESSAGE) | **No** | Yes (`ContextMenuCommandBuilder`) | Yes (`app_commands.ContextMenu`) | Yes (types 2/3) | 0.10. |
| Application command option types | Partial (3, 5, 11; integer 4; sub/group 1/2) | Yes (all 1–11) | Yes (all) | Yes (1–11) | 0.10 adds user/channel/role/mentionable/number. |
| Choices / min length / localization / contexts / integration types / NSFW | **No** | Yes | Yes | Yes | 0.10 adds choices/min length/contexts/integration types/NSFW/localization. |
| Global command registration/sync | **No** (guild only) | Yes | Yes | Yes | 0.10 adds `register_global`/`sync_global`. |
| Command permissions (per user/role/channel) | **No** | Partial (REST/manager) | Yes (`app_commands` permissions) | Yes (Bearer token required) | Deferred 0.11 (needs OAuth2/Bearer token). |
| Buttons | Yes (styles 1–5; no emoji/disabled) | Yes | Yes | Yes | 0.10 adds emoji/disabled. |
| Select menus | Partial (string labels only, user select) | Yes (string/user/role/mentionable/channel, multi, options) | Yes | Yes | 0.10 adds options, role/mentionable/channel, multi-select. |
| Components V2 | Partial (container, text, separator, section+button, gallery) | Yes (recent v14 builders) | Yes (2.7 `LayoutView` etc.) | Yes | 0.10 adds action rows, section accessories, thumbnail, spoiler, aggregate limits. |
| Modern modals (Label + select/file/radio/checkbox/colour) | Partial (text inputs only; validation accepts more) | Yes (`LabelBuilder` + modal builders) | Yes (2.7 UI kit) | Yes | 0.10 adds select/radio/checkbox/colour; file upload deferred 0.11. |
| Deferred responses | Partial (raw `Reply { kind: 5/6 }`; built-in slow commands only) | Yes (`deferReply`, `deferUpdate`) | Yes (`response.defer`) | Yes (types 5/6) | 0.10 adds `Reply.defer()`/`defer_update()`. |
| Follow-ups / edit/delete original | **No** (raw REST only; token not exposed to handlers) | Yes (`followUp`, `editReply`, `deleteReply`) | Yes (`followup`, `edit_original_response`, `delete_original_response`) | Yes | 0.10 adds `Reply` follow-up/edit/delete plan + worker support. |
| Update-message responses (kind 7) | Partial (raw `Reply { kind: 7, data }`; pager uses it) | Yes | Yes | Yes | 0.10 adds builder `.update()` helpers. |
| Message collectors | Yes (`Collector`, messages) | Yes | Yes (`wait_for`) | n/a | 0.10 adds `Client.collect`/`Collector.new`. |
| Component collectors | Yes (button/select) | Yes | Yes (`View`/`wait_for`) | n/a | 0.10 adds modal collectors; reaction collectors 0.11. |
| Modal collectors | **No** | Yes (`awaitModalSubmit`) | Yes (`wait_for`) | n/a | 0.10. |
| Reaction collectors | **No** | Yes | Yes | n/a | Deferred 0.11. |
| Webhooks (execute/manage) | Partial (raw REST only) | Yes (`WebhookClient`) | Yes (`Webhook`) | Yes | 0.10 adds `Webhook` + `Rest` management. |
| Outgoing webhook events (HTTP endpoint) | **No** | No (custom HTTP server) | No (custom HTTP server) | Yes (Ed25519) | Deferred 0.11. |
| Threads | Partial (raw REST/CLI create public thread) | Yes | Yes | Yes | 0.10 adds typed create/edit/join/members/events. |
| Forums / media channels | **No** (raw REST only) | Yes | Yes | Yes | 0.10 adds forum thread creation + tags; full forum management 0.11. |
| Guild/member management | Partial (raw REST/CLI) | Yes | Yes | Yes | 0.10 stretch / 0.11. |
| Role management | Partial (raw REST/CLI) | Yes | Yes | Yes | 0.10 stretch / 0.11. |
| Reactions | Partial (add own only) | Yes | Yes | Yes | 0.10 adds remove/clear/list. |
| Scheduled events | **No** | Yes | Yes | Yes | 0.10 stretch / 0.11. |
| Polls | **No** | Yes | Yes | Yes | 0.10. |
| Multiple embeds / files / replies / forwards / allowed mentions / flags | Partial (one embed, single upload, mention-safe defaults) | Yes | Yes | Yes | 0.10 adds `MessageBuilder` (multiple embeds, files, reply reference, allowed mentions, flags); forwards 0.11. |
| Voice | **No** | External (`@discordjs/voice`) | Yes (PyNaCl + Opus + `davey` for DAVE) | Yes (DAVE mandatory since 2026-03-01) | Blocked in Blood 0.0.22 (no Opus/MLS/DAVE/XChaCha20-Poly1305). |
| Caching | Yes (bounded TTL REST cache, display-name cache) | Yes (Collection caches, sweepers) | Yes (client cache) | n/a | 0.10 benchmarks cache efficiency. |
| Error handling | Yes (`Result`, `CommandFailure`, `ApiError`, `RunReport`) | Exceptions | Exceptions | HTTP errors | 0.10 adds `ApiError` predicates and failure constants. |
| Offline testing | Yes (277 native tests, HTTP stubs, deterministic GatewaySession) | No built-in harness | No built-in harness | n/a | Opportunity: keep offline-first tests. |
| Performance tooling | Partial (`blood bench`/`profile` exist; no SDK benchmarks) | No built-in | No built-in | n/a | 0.10 adds benchmark harness + baselines. |
| Language/runtime constraints | Blood 0.0.22: no closures capturing locals, no async/await, no exceptions, no imports, linear ownership, capability `provide`/`needs`, no package registry | Node.js 24.17+ | Python 3.x + asyncio | n/a | Shapes every proposed API. |

### 3.3 Fully supported in 0.9.0-preview

- REST transport with typed errors, rate-limit book, retries, bounded cache, upload, audit page and cache invalidation.
- Gateway v10 session state machine: identify, resume, heartbeat, missing-ACK guard, reconnect backoff, fatal close classification, graceful close request.
- Sharding: manual shard id/count, discovery, session-start planning, process-local identify gate, bounded retry.
- Slash commands: chat-input commands, text/boolean/integer/attachment options, subcommands, one group level, string autocomplete, permissions, guild registration and non-destructive guild sync.
- Interactions: buttons (styles 1–5), string select (labels), user select, modals (text inputs), Components V2 panel subset, embeds, cards, pagers, typed forms.
- Dispatch: permissions, module guards, cooldowns, observers, single responder, failure handler, interaction scope filtering, duplicate interaction dedupe.
- Modules: atomic mount/unmount/replace, owned reminders, component routes, module guards.
- Models and permissions: Guild, Channel, Member, Role, Message, overwrite resolution, role hierarchy, channel history pagination.
- Reliability: bounded queues/caches, delivery metrics, Gateway metrics, resume diagnostic, Unicode-correct text limits, byte-budget preservation.
- CLI and examples: full `bdiscord` CLI, showcase/workshop/studio examples, offline demos and schemas.

### 3.4 Partially supported in 0.9.0-preview

- Deferred replies (raw kind 5/6; no custom follow-up/edit-original/delete-original).
- Components V2 (subset; no aggregate limits; no action rows inside containers, thumbnails, files, spoiler, collapsible, overflow menu).
- Modals (text inputs only in builders/parsing; validation already accepts more control types).
- Collectors (message/button/select only; no modal/reaction; no callbacks).
- Webhooks (raw REST only; no typed client/management; interaction follow-ups not exposed).
- Threads/forums (raw REST/CLI only; no typed model/members/tags/events).
- Guild/member/role management (raw REST/CLI only; no typed helpers).
- Reactions (add own only).
- Application commands (chat input only; partial option types; no context menus, choices, localization, contexts, integration types, NSFW, global registration/sync, command permissions).
- Message sending (one embed per card/reply; no multiple embeds, files with components, polls, replies/forwards, custom allowed mentions, flags beyond ephemeral/Components V2).

### 3.5 Missing in 0.9.0-preview

- Context menu commands (USER/MESSAGE).
- Modern modal components (string select, file upload, radio group, checkbox group, checkbox, colour picker).
- Follow-up messages, edit/delete original response, first-class deferred helpers.
- Modal and reaction collectors.
- Typed webhook client and webhook management; outgoing webhook events.
- Typed threads/forums (create, edit, archive, members, tags, events).
- Typed guild/member/role management.
- Full reaction operations (remove/clear/list).
- Polls.
- Scheduled events.
- Global application command registration/sync; command permissions; localization/contexts/integration types/NSFW; choices; user/channel/role/mentionable/number options.
- Voice.
- Multiple embeds, files with components, message replies/forwards, custom allowed mentions, message flags beyond ephemeral/Components V2.
- Performance benchmarks and baselines for the SDK.

### 3.6 Limited by Blood 0.0.22

| Constraint | Effect on Discord Blood | Design response |
| --- | --- | --- |
| No closures capturing local variables | Handlers, guards, observers and collectors are named functions or state structs; no inline `(interaction) => { ... }` callbacks like discord.js/discord.py. | Keep `fn(Event) -> Reply` handlers; pass state through `Event`, `Collector`, `CommandModule` and `DispatchState`; propose `Collector.new`/`Client.collect` and typed `Event` accessors rather than callback closures. |
| No async/await | Handlers are synchronous; long work must be deferred and completed by workers. | `Reply` follow-up/edit plan (worker sends callback, edit and follow-ups); bounded queues; no blocking network calls in handlers. |
| No exceptions | Errors are `Result<T, E>` / `fails`; no `try/catch` control flow. | Builders return `Result<_, str>`; REST returns `Result<RestReply, ApiError>`; `CommandFailure` maps errors to safe text. |
| No imports; namespace-qualified paths | API names are long (`bdiscord.EmbedBuilder.new()`). | Keep one `bdiscord` namespace; add constants/helpers; do not introduce many new namespaces. |
| Linear ownership / explicit `move`/clone | Builders are mutable value types; passing data around requires care. | Keep builder pattern (`let e = EmbedBuilder.new(); e.title(...); e.reply()`); additive fields with defaults; avoid hidden clones in hot paths. |
| Capability `provide`/`needs` | `Client.start` requires a fixed provider block; external packages need grants. | Document the standard `provide` block; `ClientConfig` reduces other boilerplate; package install docs list exact grants. |
| No package registry | Packages are installed from Git tags/paths via `blood pkg add`; no central registry. | Publish `bdiscord` as a Git package at a tag; `package.lock` pins commit/hash; document `blood pkg add`. |
| No `String`/substring type | Use `str` and `std.bytes.Bytes`. | Keep `str` APIs; byte budgets explicit. |
| No `Map.iter()`/`Vec.iter()` | Use `for_each`, `view_of()`, index loops. | Keep existing loops; no new iterator abstractions. |
| No dynamic plugin loading/reflection | Modules are compiled into the application. | `CommandModule` remains compile-time; `mount`/`replace_module` before run; no hot reload. |
| TLS/crypto unaudited | Live use requires isolated development apps; no production credentials. | Keep the warning; do not add new crypto dependencies; voice blocked. |
| No Opus/MLS/DAVE/XChaCha20-Poly1305 in std | Voice cannot be implemented in Blood alone. | Defer voice; document readiness checklist (Section 6.15). |
| `blood pkg add` external package checks | Current package layout fails `blood check` (Section 4). | Fix package layout; add install smoke test to CI. |

### 3.7 Opportunities for Discord Blood to provide a better developer experience

- **Compile-time checked builders with explicit Discord limits.** Every builder validates names, lengths, counts and Unicode character limits before producing JSON; errors are returned as `Result<_, str>` instead of failing at the Discord API.
- **Capability/effect declarations.** `needs { http.Client, std.sys.Clock }` makes network and clock use visible in signatures; handlers remain pure `Event -> Reply`.
- **Deterministic offline tests.** HTTP stubs, `GatewaySession` state machine, `DispatchState` with explicit `now_ms`, and `blood test --engine native` make regression tests fast and reproducible.
- **Single native binary, no runtime.** No Node/Python runtime, no package manager lockfile beyond `package.lock`, no hidden global state.
- **Built-in reliability primitives.** Rate book, worker limits, delivery counters, Gateway metrics, resume diagnostic, bounded queues/caches, Unicode-correct limits and mention-safe defaults are part of the SDK, not add-ons.
- **Explicit ownership and lifecycle.** `CommandModule` owns routes and reminders; `Pager` owns panels; `DispatchState` owns cooldowns/views; `InteractionScope` fails closed.
- **No token exposure to handlers.** Interaction tokens stay in the worker; the proposed `Reply` follow-up plan keeps that property while adding follow-ups.
- **Tooling.** `blood check`, `blood lint`, `blood bench`, `blood profile`, `@budget` and `blood pkg lock` give a first-class verification story.
- **Small, auditable API surface.** The SDK is readable Blood; no generated bindings or hidden runtime.

### 3.8 What we will not chase in 0.10.0

- Voice (blocked).
- Full Discord API parity (OAuth2, monetization, activities, RPC, social SDK, auto-moderation, stage instances, soundboard, templates, widgets, welcome screen, vanity URL, invites, emojis/stickers).
- Outgoing webhook events / HTTP interactions server mode (deferred 0.11).
- Command permissions requiring Bearer tokens (deferred 0.11).
- File upload modal component (deferred 0.11).
- Reaction collectors (deferred 0.11).
- Full guild/member/role management and scheduled events (0.10 stretch / 0.11).
- Standalone Studio application.

---

## 4. Priority 1 — Package installation

### 4.1 What was tested (actual commands and results)

The published `v0.9.0-preview` source was tested in a fresh temporary Blood package using Blood 0.0.22 on Windows x86-64. No repository files were modified.

```sh
blood new db-pkg-probe
cd db-pkg-probe
blood pkg add github:ayoubboto/discord-blood@v0.9.0-preview --path apps/bdiscord --allow-ffi --dry-run
```

The dry run refused to modify files and printed the required manifest and grants:

- direct dependency `bdiscord` requires `allow_ffi: true`;
- transitive `http` (via `bdiscord -> http`) requires caps `.Clock, .Env, .Fs, .Net, .Process, .Random, .Scheduler`;
- transitive `schedule` (via `bdiscord -> http -> schedule`) requires `.Clock`;
- transitive `tls` (via `bdiscord -> http -> tls`) requires `.Fs`;
- transitive `tls.io` (via `bdiscord -> http -> tls.io`) requires `.Fs, .Net`.

After adding those grants to `package.blood`, the real command succeeded:

```sh
blood pkg add github:ayoubboto/discord-blood@v0.9.0-preview --path apps/bdiscord --allow-ffi
blood pkg lock
```

Output: `pkg: added bdiscord` and six verified dependencies (`bdiscord`, `html`, `http`, `schedule`, `tls`, `tls.io`) pinned at `c0ced2836e74`. The generated dependency is:

```blood
Dep { name: "bdiscord", source: .Git { url: "https://github.com/ayoubboto/discord-blood.git", tag: "v0.9.0-preview", path: "apps/bdiscord" }, allow_ffi: true }
```

Then `blood check` failed with three errors:

1. `[check] rejected service_wiring: this call needs std.os.Libc, which the enclosing definition does not hold ... at .blood/pkgs/.../main.blood:940:5` — the fetched package's CLI entry `bdiscord.main` provides `std.os.Libc` at its root, which is not allowed when the package is an external dependency.
2. `[check] rejected unsupported_pattern: a bare Some is no variant of the matched type ... (http.TraceContext.to_span_context) at .blood/pkgs/.../algebra.blood:264:5` — the fetched `http` is the repository's vendored `pkg/http` snapshot.
3. `[check] rejected argument_arity_mismatch: expected 4 arguments, got 5 ... (html.Url.with_query) at .blood/pkgs/.../url.blood:170:5` — the fetched `html` is the repository's vendored `pkg/html` snapshot.

### 4.2 Root causes

1. **The `http` dependency has no source.** `apps/bdiscord/package.blood` declares `Dep { name: "http", caps: [...] }` without `source`. When `bdiscord` is fetched from Git, the resolver picks the `pkg/http` snapshot vendored in the same repository (from Blood commit `6e78ffe`), not Blood's official `http` package at the compiler's release tag. The vendored snapshot is incompatible with the 0.0.22 release standard library (`std.log.TraceId`/`SpanId` and `html.Url.with_query` differ).
2. **The CLI entry is part of the library package.** `apps/bdiscord/package.blood` declares `entry: "bdiscord.main"` and `ffi: Ffi {}`. The CLI's `main` provides `std.os.Libc` to read process arguments. That is valid for a root binary but rejected when the package is checked as an external dependency.
3. **The workspace archive hides both problems.** The repository's `workspace.blood` includes the vendored `std` and `pkg` sources, so `blood check apps/bdiscord apps/hello` passes inside the workspace. An independent project does not have that workspace.

### 4.3 Verified fix in a temporary workspace

A temporary workspace containing a copy of the 0.9 library with only the manifest changed was tested:

```blood
Package {
    name: "bdiscord"
    version: "0.9.0"
    src: "."
    deps: [
        Dep { name: "http", source: .Blood, caps: [.Clock, .Fs, .Net, .Process, .Random, .Scheduler] }
    ]
    ffi: Ffi {}
}
```

with workspace grants:

```blood
Grant { via: ["http", "schedule"], caps: [.Clock] }
Grant { via: ["http", "tls"], caps: [.Fs] }
Grant { via: ["http", "tls.io"], caps: [.Fs, .Net] }
```

Results:

- `blood check app` → `ok: check`
- `blood build --dev app -o probe` → `ok: built app.main -> probe.exe`
- running `probe.exe` without `DISCORD_BOT_TOKEN` → `Set DISCORD_BOT_TOKEN`, exit 2 (expected)
- the consumer package did **not** need `std.os.Libc` in its `provide` block, did **not** need `ffi: Ffi {}`, and did **not** need `allow_ffi: true` on the `bdiscord` dependency when the library manifest had no `ffi`/`entry`.

A separate CLI wrapper package was also verified:

```blood
Package {
    name: "bdiscord_cli"
    version: "0.9.0"
    entry: "bdiscord_cli.main"
    deps: [Dep { name: "bdiscord", caps: [.Clock, .Env, .Fs, .Net, .Process, .Random, .Scheduler, .Stdio] }]
    ffi: Ffi {}
}
```

with `main.blood` providing `std.os.Libc` and the standard services, converting `std.os.args_bytes()` to `Vec<str>`, and calling `bdiscord.exec_words(words)`. `blood check cli` passed, `blood build --dev cli -o bdiscord-cli` succeeded, and `bdiscord-cli.exe --version` printed `bdiscord 0.9.0`.

The **full proposed layout** was then verified in a temporary workspace using official `.Blood` packages (no vendored `std`/`pkg`):

- `workspace.blood`: `members: ["apps/*"]` plus the `http -> schedule/tls/tls.io` grants;
- `apps/bdiscord`: library manifest (no `entry`, no `ffi`, `http` source `.Blood`), `main()` removed from `main.blood` (CLI logic kept);
- `apps/bdiscord-cli`: wrapper package (`entry`, `ffi`, dep `bdiscord`);
- `apps/hello`: `http` source `.Blood`, dep `bdiscord`, `ffi: Ffi {}` for its own `std.os.Libc`/args use.

Results:

- `blood pkg lock` → `pkg: 4 verified dependencies`
- `blood check apps/bdiscord apps/bdiscord-cli apps/hello` → `ok: check`
- `blood test --engine native apps/bdiscord apps/hello` → `picked=277 executed=277 passed=277 failed=0 skipped=0 refused=0`
- `blood build --dev apps/bdiscord-cli -o bdiscord-cli` → ok; `bdiscord-cli.exe --version` → `bdiscord 0.9.0`
- `blood build --dev apps/hello -o showcase` → ok

### 4.4 Proposed package layout for 0.10.0

| Package | Path | Role | Manifest |
| --- | --- | --- | --- |
| `bdiscord` | `apps/bdiscord` | Library: SDK, tests, CLI logic (`parse_args`, `exec_words`, `VERSION_TRIPLE`, `channel_type_word`, `showcase_embed_payload`), no `main()` with `provide`. | No `entry`, no `ffi`; `Dep { name: "http", source: .Blood, caps: [.Clock, .Fs, .Net, .Process, .Random, .Scheduler] }`. |
| `bdiscord_cli` | `apps/bdiscord-cli` | Binary: `main()` provides `std.os.Libc` and standard services, reads args, calls `bdiscord.exec_words(words)`. | `entry: "bdiscord_cli.main"`, `ffi: Ffi {}`, `Dep { name: "bdiscord", caps: [.Clock, .Env, .Fs, .Net, .Process, .Random, .Scheduler, .Stdio] }`. |
| `hello` | `apps/hello` | Example consumer. | `Dep { name: "bdiscord", caps: [...] }`; no `allow_ffi` needed if the library has no `ffi`. |

Notes:

- `apps/bdiscord/main.blood` keeps the CLI command implementations and tests; only the `pub fn main() -> u8 { provide { ... } { ... } }` wrapper moves to `apps/bdiscord-cli/main.blood`.
- `VERSION_TRIPLE` stays in the library so `apps/hello` and tests keep working; the CLI wrapper uses `bdiscord.exec_words`.
- **Workspace archive implication:** the current `workspace.blood` lists `std` and `pkg/*` as members. Declaring `Dep { name: "http", source: .Blood }` while `pkg/http` is a workspace member fails `blood pkg lock` with `http exceeds its package.blood edge: unexpected path on workspace dep`. M1 must therefore update the workspace archive to use official `.Blood` packages (recommended; verified in the temporary workspace with 277/277 tests passing): `workspace.blood` members `["apps/*"]` plus the grants, and `apps/hello` declares `http` with `source: .Blood`. The vendored `std`/`pkg` snapshot can remain only as a separate "full source snapshot" archive if still wanted; it is not used for package installation.
- The alternative (keep the workspace archive as-is and publish the library from a separate release manifest) is more fragile and not recommended.
- If the team prefers a single package, the fallback is to keep `apps/bdiscord` as the binary and publish a second library package; the library + CLI wrapper split above is smaller and preserves the existing test locations.

### 4.5 Simplest supported installation workflow (target)

```sh
# 1. Create an independent Blood project
blood new mybot
cd mybot

# 2. Ask Blood what the dependency needs (no files modified)
blood pkg add github:ayoubboto/discord-blood@v0.10.0 --path apps/bdiscord --dry-run

# 3. Paste the printed Grant lines into package.blood (or workspace.blood),
#    then install for real. Use the flags the tool prints (for the proposed
#    library package, --allow-ffi should not be needed).
blood pkg add github:ayoubboto/discord-blood@v0.10.0 --path apps/bdiscord

# 4. Pin the resolved commit and hash
blood pkg lock

# 5. Check, build and run
blood check
blood build --dev mybot.main -o mybot
DISCORD_BOT_TOKEN=... ./mybot
```

Expected `package.blood` after installation (the exact `Grant` lines are printed by `blood pkg add --dry-run`; the shape below is for the proposed package):

```blood
Package {
    name: "mybot"
    version: "0.1.0"
    entry: "mybot.main"
    deps: [
        Dep { name: "bdiscord", source: .Git { url: "https://github.com/ayoubboto/discord-blood.git", tag: "v0.10.0", path: "apps/bdiscord" }, caps: [.Clock, .Env, .Fs, .Net, .Process, .Random, .Scheduler, .Stdio] }
    ]
    grants: [
        Grant { via: ["bdiscord", "http"], caps: [.Clock, .Fs, .Net, .Process, .Random, .Scheduler] }
        Grant { via: ["bdiscord", "http", "schedule"], caps: [.Clock] }
        Grant { via: ["bdiscord", "http", "tls"], caps: [.Fs] }
        Grant { via: ["bdiscord", "http", "tls.io"], caps: [.Fs, .Net] }
    ]
}
```

Why this is the simplest supported workflow:

- No repository clone, no copying `std/` or `pkg/`, no workspace archive extraction.
- `blood pkg add` writes the `Dep` line and `package.lock` pins the commit and content hash.
- `blood pkg update` upgrades to a newer tag; `blood pkg why`/`info` explain the graph.
- The library has no `entry`/`ffi`, so the consumer does not need `allow_ffi` or `std.os.Libc`.
- The CLI remains available as a separate `bdiscord_cli` package/binary for users who want it; it is not required to use the SDK.

### 4.6 Minimal bot example (actual Blood syntax, verified in a temporary workspace)

`package.blood`:

```blood
Package {
    name: "mybot"
    version: "0.1.0"
    entry: "mybot.main"
    deps: [
        Dep { name: "bdiscord", caps: [.Clock, .Env, .Fs, .Net, .Process, .Random, .Scheduler, .Stdio] }
    ]
    grants: [
        Grant { via: ["bdiscord", "http"], caps: [.Clock, .Fs, .Net, .Process, .Random, .Scheduler] }
        Grant { via: ["bdiscord", "http", "schedule"], caps: [.Clock] }
        Grant { via: ["bdiscord", "http", "tls"], caps: [.Fs] }
        Grant { via: ["bdiscord", "http", "tls.io"], caps: [.Fs, .Net] }
    ]
}
```

`main.blood`:

```blood
namespace mybot;

priv fn ping(e: bdiscord.Event) -> bdiscord.Reply {
    bdiscord.reply("Pong!")
}

pub fn main() -> u8 {
    provide {
        std.sys.SystemFs, std.sys.Env.Snapshot, std.sys.SystemStdio,
        std.sys.Clock.Live, std.sys.Net.Live, std.sys.Dns.Live,
        std.sys.Poll.Live, std.sys.Random.Live, std.sys.TlsRoots.Live, http.DnsLookup,
        http.ClientFetch(http.ClientFetchConfig.default()), std.tasks.Tasks = std.tasks.PoolTasks,
    } {
        let client = bdiscord.Client { intents: 1 }
        client.command("ping", "Reply with Pong", ping)
        client.start(86_400, false)
    }
}
```

This exact program was checked and built in the temporary workspace (`ok: check`, `ok: built app.main -> probe.exe`). Without `DISCORD_BOT_TOKEN` it prints `Set DISCORD_BOT_TOKEN` and exits 2. With a token and a registered `/ping` command, `client.start` runs the Gateway loop.

### 4.7 Priority 1 acceptance criteria

- A fresh `blood new` project can install `bdiscord` from the `v0.10.0` tag with `blood pkg add`, `blood pkg lock`, `blood check` and `blood build` on Windows x86-64 and Linux x86-64.
- The installed library has no `entry`/`ffi`; the consumer manifest needs no `allow_ffi` and no `std.os.Libc` in its `provide` block.
- The CLI binary still builds from `apps/bdiscord-cli` and `bdiscord --version` prints the 0.10.0 version.
- The workspace archive (updated to official `.Blood` packages) passes check, lint, 277 tests and both builds; if the vendored snapshot archive is kept, it is documented as a separate full-source layout and not used for package installation.
- CI adds an install smoke test: create a temp package, add the Git dependency at the current commit/tag, check, build, and run without a token (expect exit 2).
- README/docs show the exact workflow, the grants, the minimal bot and the CLI build command.
- No vendored `std`/`pkg` is required by an independent project.

---

## 5. Priority 2 — Developer experience

### 5.1 Current friction points

| Area | Current 0.9 API | Friction | Proposed 0.10 change |
| --- | --- | --- | --- |
| Client init | `Client { intents: 33281 }` | Magic numbers; no named intents; no config validation. | `ClientConfig`, `INTENT_*` constants, `Client.new(config)`, `ClientConfig.guild_bot()`. |
| Command registration | `client.command`, `client.on_command`, `client.slash`, `SlashBuilder` | Only chat-input; partial option types; no choices/localization/contexts; guild-only registration. | Complete `SlashBuilder`; `ContextMenuBuilder`; `Client.register_global`/`sync_global`; `sync_guild` all types. |
| Event handling | `client.on(kind, key, handler)`; flat `Event` | Stringly-typed kinds/keys; raw fields; no typed member/message/role/thread/poll accessors; no multi-value field accessor. | `KIND_*`/`EVENT_*` constants; `Event.values_for`, `Event.member()`, `Event.message()`, `Event.role()`, `Event.thread()`, `Event.poll()`, `Event.target_user()`, `Event.target_message()`. |
| Command modules | `CommandModule` (`guard`, `command`, `component`, `remind`) | No context-menu commands; no per-module failure handler. | `CommandModule.context_menu`, `CommandModule.on_failure`. |
| Interaction responses | `Reply { kind, data }`; builders `.reply()` | No defer/update/follow-up/edit-original/delete-original helpers; raw JSON for kind 7. | `Reply.defer`, `defer_update`, `followup`, `followup_ephemeral`, `edit_original`, `delete_original`; builder `.update()`; `MessageBuilder`. |
| Error handling | `CommandFailure` strings; `ApiError` fields; `Rest.checked` | No failure-kind constants; no `ApiError` predicates; no audit-log reason helper. | `FAILURE_*` constants; `ApiError.is_rate_limit/is_not_found/is_forbidden/is_server_error`; `Rest.request_reason`/`checked_reason`. |
| Configuration | Public `Client` fields; env vars read by `Client.start`/`register` | No typed config; no intent validation; no standard CLI helper. | `ClientConfig.validate()`; `Client.new`; optional `bdiscord.Cli` helper (stretch). |
| Reusable components | `EmbedBuilder`, `RowBuilder`, `ModalBuilder`, `PanelBuilder`, `Card` | Limited component set; labels-only selects; one embed; no `MessageBuilder`. | Extended builders; `SelectOption`; `MessageBuilder`; `PanelBuilder` advanced; `ModalBuilder` modern. |
| Boilerplate | Repeated `provide` block; manual JSON for advanced replies; manual option parsing in examples. | New users copy a lot of code before their first command. | Minimal bot template; `ClientConfig`; `MessageBuilder`; `Reply` helpers; typed event accessors. |

### 5.2 D1 — Client initialization and configuration (Proposed)

```blood
pub const INTENT_GUILDS: u64 = 1u64 << 0;
pub const INTENT_GUILD_MEMBERS: u64 = 1u64 << 1;
pub const INTENT_GUILD_MODERATION: u64 = 1u64 << 2;
pub const INTENT_GUILD_MESSAGES: u64 = 1u64 << 9;
pub const INTENT_DIRECT_MESSAGES: u64 = 1u64 << 12;
pub const INTENT_MESSAGE_CONTENT: u64 = 1u64 << 15;

pub struct ClientConfig {
    pub intents: u64 = INTENT_GUILDS,
    pub prefix: str = "!",
    pub interaction_scope: Option<InteractionScope> = .None,
    pub shard_id: u64 = 0u64,
    pub shard_count: u64 = 1u64,
    pub probe_resume: bool = false,
    pub builtins: bool = false,
}

pub fn ClientConfig.default() -> ClientConfig { ClientConfig {} }
pub fn ClientConfig.guild_bot() -> ClientConfig {
    ClientConfig { intents: INTENT_GUILDS | INTENT_GUILD_MESSAGES | INTENT_MESSAGE_CONTENT }
}
pub fn ClientConfig.validate(c: ClientConfig) -> Result<(), str> { ... }
pub fn Client.new(config: ClientConfig) -> Client { ... }
```

Before (actual 0.9):

```blood
let client = bdiscord.Client { intents: 33281 }
```

After (proposed):

```blood
let client = bdiscord.Client.new(bdiscord.ClientConfig {
    intents: bdiscord.INTENT_GUILDS | bdiscord.INTENT_GUILD_MESSAGES | bdiscord.INTENT_MESSAGE_CONTENT,
})
```

or:

```blood
let client = bdiscord.Client.new(bdiscord.ClientConfig.guild_bot())
```

`Client.new` sets the existing public fields; `Client.start` keeps its signature and validation. `ClientConfig.validate()` rejects `shard_count == 0`, `shard_id >= shard_count`, invalid prefix/scope and unknown intent bits (or warns). No breaking change: `Client { ... }` still works.

### 5.3 D2 — Command registration and application command completeness (Proposed)

New `SlashBuilder` methods (additive; existing methods unchanged):

```blood
pub fn SlashBuilder.user_option(mut s: SlashBuilder, name: str, description: str, required: bool)
pub fn SlashBuilder.channel_option(mut s: SlashBuilder, name: str, description: str, required: bool, channel_types: Vec<u64>)
pub fn SlashBuilder.role_option(mut s: SlashBuilder, name: str, description: str, required: bool)
pub fn SlashBuilder.mentionable_option(mut s: SlashBuilder, name: str, description: str, required: bool)
pub fn SlashBuilder.number_option(mut s: SlashBuilder, name: str, description: str, required: bool, low: f64, high: f64)
pub fn SlashBuilder.choice(mut s: SlashBuilder, option: str, name: str, value: str)
pub fn SlashBuilder.integer_choice(mut s: SlashBuilder, option: str, name: str, value: i64)
pub fn SlashBuilder.number_choice(mut s: SlashBuilder, option: str, name: str, value: f64)
pub fn SlashBuilder.min_length(mut s: SlashBuilder, option: str, min: u64)
pub fn SlashBuilder.localize_name(mut s: SlashBuilder, locale: str, text: str)
pub fn SlashBuilder.localize_description(mut s: SlashBuilder, locale: str, text: str)
pub fn SlashBuilder.contexts(mut s: SlashBuilder, contexts: Vec<u64>)
pub fn SlashBuilder.integration_types(mut s: SlashBuilder, types: Vec<u64>)
pub fn SlashBuilder.nsfw(mut s: SlashBuilder, nsfw: bool)
```

New registration/sync helpers:

```blood
pub fn Client.register_global(bot: Client, mut api: Rest, app: str) -> Result<u64, str> needs { http.Client, std.sys.Clock }
pub fn Client.sync_global(bot: Client, mut api: Rest, app: str, apply: bool) -> Result<CommandChanges, str> needs { http.Client, std.sys.Clock }
```

`Client.sync_guild` and `Client.sync_global` compare all command types (1, 2, 3), not only type 1. `CommandChanges` keeps `create`, `update`, `unchanged`, `written`; names are reported as before. `Client.commands()` emits type 2/3 payloads for context menus.

Before (actual 0.9):

```blood
let spec = bdiscord.SlashBuilder.new("ticket", "Look up a ticket number")
spec.integer_option("number", "Ticket number", true, 1, 9999)
if client.slash(spec, ticket).is_err() { return bdiscord.Client {} }
```

After (proposed):

```blood
let spec = bdiscord.SlashBuilder.new("ticket", "Look up a ticket number")
spec.integer_option("number", "Ticket number", true, 1, 9999)
spec.user_option("assignee", "Assign to", false)
spec.text_option("status", "Ticket status", false, 20)
spec.choice("status", "Open", "open")
spec.choice("status", "Closed", "closed")
spec.contexts([0u64, 1u64])
if client.slash(spec, ticket).is_err() { return bdiscord.Client {} }
```

Limits enforced by the builder: 25 options, 25 choices per option, option name 1–32 (chat input regex), description 1–100, string `min_length` 0–6000, `max_length` 1–6000, integer/number bounds within Discord's safe range, localization keys from Discord's locale list, contexts 0–2, integration types 0–1, NSFW boolean. Required options still must precede optional options.

### 5.4 D3 — Event handling and typed accessors (Proposed)

Constants:

```blood
pub const KIND_SLASH: str = "slash";
pub const KIND_AUTOCOMPLETE: str = "autocomplete";
pub const KIND_BUTTON: str = "button";
pub const KIND_SELECT: str = "select";
pub const KIND_MODAL: str = "modal";
pub const KIND_PREFIX: str = "prefix";
pub const KIND_USER_COMMAND: str = "user_command";
pub const KIND_MESSAGE_COMMAND: str = "message_command";

pub const EVENT_READY: str = "READY";
pub const EVENT_MESSAGE_CREATE: str = "MESSAGE_CREATE";
pub const EVENT_MESSAGE_UPDATE: str = "MESSAGE_UPDATE";
pub const EVENT_MESSAGE_DELETE: str = "MESSAGE_DELETE";
pub const EVENT_GUILD_MEMBER_ADD: str = "GUILD_MEMBER_ADD";
pub const EVENT_GUILD_MEMBER_UPDATE: str = "GUILD_MEMBER_UPDATE";
pub const EVENT_GUILD_MEMBER_REMOVE: str = "GUILD_MEMBER_REMOVE";
pub const EVENT_GUILD_ROLE_CREATE: str = "GUILD_ROLE_CREATE";
pub const EVENT_GUILD_ROLE_UPDATE: str = "GUILD_ROLE_UPDATE";
pub const EVENT_GUILD_ROLE_DELETE: str = "GUILD_ROLE_DELETE";
pub const EVENT_MESSAGE_REACTION_ADD: str = "MESSAGE_REACTION_ADD";
pub const EVENT_MESSAGE_REACTION_REMOVE: str = "MESSAGE_REACTION_REMOVE";
pub const EVENT_THREAD_CREATE: str = "THREAD_CREATE";
pub const EVENT_THREAD_UPDATE: str = "THREAD_UPDATE";
pub const EVENT_THREAD_DELETE: str = "THREAD_DELETE";
```

`Event` additions (all with defaults, additive):

```blood
pub struct Event {
    // ... existing fields ...
    pub command_type: u64 = 1u64,      // 1 chat input, 2 user, 3 message
    pub target_id: str = "",
    pub member_data: Option<Member> = .None,
    pub message_data: Option<Message> = .None,
    pub role_data: Option<Role> = .None,
    pub thread_data: Option<Thread> = .None,
    pub poll_data: Option<Poll> = .None,
}

pub fn Event.values_for(e: Event, key: str) -> Vec<str>
pub fn Event.member(e: Event) -> Option<Member>
pub fn Event.message(e: Event) -> Option<Message>
pub fn Event.role(e: Event) -> Option<Role>
pub fn Event.thread(e: Event) -> Option<Thread>
pub fn Event.poll(e: Event) -> Option<Poll>
pub fn Event.target_user(e: Event) -> Option<UserRef>
pub fn Event.target_message(e: Event) -> Option<Message>
```

`event_from`/`StreamState.ingest` populate the typed fields for the relevant events (member add/update, message create/update, role events, thread events, poll messages, context-menu targets). `Event.option(key)` keeps returning the first value; `Event.values_for(key)` returns every value for multi-select/checkbox-group/file-upload fields. `Event.required_text`/`uint`/`boolean` keep rejecting duplicate keys as ambiguous.

Before (actual 0.9):

```blood
client.on("button", "verify", verify_click)
client.on("MESSAGE_CREATE", "", observe)
client.on("GUILD_MEMBER_ADD", "", welcome)
```

After (proposed):

```blood
client.on(bdiscord.KIND_BUTTON, "verify", verify_click)
client.on(bdiscord.EVENT_MESSAGE_CREATE, "", observe)
client.on(bdiscord.EVENT_GUILD_MEMBER_ADD, "", welcome)
```

```blood
priv fn welcome(e: bdiscord.Event) -> bdiscord.Reply {
    let .Some(member) = e.member() else { return bdiscord.Reply {} }
    bdiscord.announce(e.channel, "Welcome ${member.display()}!")
}
```

### 5.5 D4 — Interaction responses, deferrals and follow-ups (Proposed)

`Reply` additions (additive, defaults preserve existing behavior):

```blood
pub struct Followup {
    pub data: str = "",
    pub ephemeral: bool = false,
}

pub struct Reply {
    // ... existing fields ...
    pub followups: Vec<Followup> = [],
    pub edit_original: Option<str> = .None,
    pub delete_original: bool = false,
}

pub fn Reply.defer() -> Reply { Reply { kind: 5 } }
pub fn Reply.defer_update() -> Reply { Reply { kind: 6 } }
pub fn Reply.followup(mut r: Reply, text: str) -> Reply
pub fn Reply.followup_ephemeral(mut r: Reply, text: str) -> Reply
pub fn Reply.followup_data(mut r: Reply, data: str, ephemeral: bool) -> Reply
pub fn Reply.edit_original(mut r: Reply, text: str) -> Reply
pub fn Reply.edit_original_data(mut r: Reply, data: str) -> Reply
pub fn Reply.delete_original(mut r: Reply) -> Reply
```

Builder update helpers:

```blood
pub fn EmbedBuilder.update(e: EmbedBuilder) -> Reply   // kind 7
pub fn RowBuilder.update(r: RowBuilder) -> Reply       // kind 7
pub fn PanelBuilder.update(p: PanelBuilder) -> Reply   // kind 7
pub fn MessageBuilder.update(m: MessageBuilder) -> Reply
```

Worker behavior (proposed):

1. The callback worker sends the interaction callback as today (type 4/5/6/7/8/9).
2. If `edit_original` is present, it sends `PATCH /webhooks/{application_id}/{token}/messages/@original` after the callback succeeds.
3. If `delete_original` is true, it sends `DELETE /webhooks/{application_id}/{token}/messages/@original` after the callback succeeds.
4. Follow-ups are sent in order with `POST /webhooks/{application_id}/{token}` (`wait=true`), after the callback and edit/delete. If the callback fails, follow-ups/edits are skipped (the token is not usable without an initial response).
5. All requests use the run's worker rate book; no lock is held across HTTP; failures are counted as deliveries (the eight existing `DeliveryMetrics` counters stay unchanged; follow-ups/edits count under `deliveries_succeeded`/`deliveries_failed`).
6. `reply_valid_for` allows follow-ups/edit/delete for interaction kinds 4/5/6/7 (and modal submits), not for autocomplete (8) or modal-open (9); invalid combinations get the existing safe ephemeral fallback and consume no cooldown.
7. Tokens never enter `Event` or handler code; the worker already holds the application ID and token.

Before (actual 0.9): a custom handler can defer with `Reply { kind: 5 }`, but cannot send a follow-up or edit the original; only built-in slow commands get an `@original` edit.

```blood
priv fn slow(e: bdiscord.Event) -> bdiscord.Reply {
    bdiscord.Reply { kind: 5 }
}
```

After (proposed):

```blood
priv fn report(e: bdiscord.Event) -> bdiscord.Reply {
    let r = bdiscord.Reply.defer()
    let embed = bdiscord.EmbedBuilder.new()
    embed.title("Report")
    embed.description("42 rows")
    if embed.build() is .Ok(data) { r.edit_original_data(data) }
    r.followup("Report ready.")
    r.followup_ephemeral("Only you can see this detail.")
    r
}
```

### 5.6 D5 — Error handling (Proposed)

```blood
pub const FAILURE_PERMISSION: str = "permission";
pub const FAILURE_GUARD: str = "guard";
pub const FAILURE_CONTEXT: str = "context";
pub const FAILURE_CAPACITY: str = "capacity";
pub const FAILURE_STATE_REQUIRED: str = "state_required";
pub const FAILURE_COOLDOWN: str = "cooldown";
pub const FAILURE_HANDLER: str = "handler";

pub fn ApiError.is_rate_limit(e: ApiError) -> bool
pub fn ApiError.is_not_found(e: ApiError) -> bool
pub fn ApiError.is_forbidden(e: ApiError) -> bool
pub fn ApiError.is_server_error(e: ApiError) -> bool
pub fn ApiError.retry_after_ms(e: ApiError) -> u64

pub fn Rest.request_reason(mut api: Rest, method: str, path: str, body: str, reason: str) -> Result<RestReply, str> needs { http.Client, std.sys.Clock }
pub fn Rest.checked_reason(mut api: Rest, method: str, path: str, body: str, reason: str) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
```

`request_reason`/`checked_reason` add the `X-Audit-Log-Reason` header (URL-encoded) for moderation endpoints. `CommandFailure` keeps its existing fields; the constants replace string literals.

Before (actual 0.9):

```blood
priv fn fail(f: bdiscord.CommandFailure) -> str {
    if f.kind == "cooldown" { "Slow down (${f.retry_after_ms} ms)" } else { "Something went wrong." }
}
client.on_failure(fail)
```

After (proposed):

```blood
priv fn fail(f: bdiscord.CommandFailure) -> str {
    if f.kind == bdiscord.FAILURE_COOLDOWN { return "Slow down (${f.retry_after_ms} ms)" }
    if f.kind == bdiscord.FAILURE_PERMISSION { return "You need permission for that." }
    "Something went wrong."
}
client.on_failure(fail)
```

```blood
match api.checked_reason("PATCH", "/guilds/${g}/members/${u}", body, "Timeout for spam") {
    .Ok(reply) => ...,
    .Err(err) => {
        if err.is_rate_limit() { ... } else if err.is_not_found() { ... } else { ... }
    },
}
```

### 5.7 D6 — Command modules (Proposed)

```blood
pub fn CommandModule.context_menu(mut m: CommandModule, spec: ContextMenuBuilder, handler: fn(Event) -> Reply) -> Result<(), str>
pub fn CommandModule.on_failure(mut m: CommandModule, handler: fn(CommandFailure) -> str)
```

`CommandModule.context_menu` registers a USER/MESSAGE command route owned by the module; `mount`/`replace_module` validate collisions and the combined schema as today. `CommandModule.on_failure` sets a module-level failure renderer that takes precedence over `Client.on_failure` for routes owned by that module; the client-level handler remains the fallback.

Before (actual 0.9, workshop module):

```blood
let board = bdiscord.CommandModule.new("community")
board.guard(server)
let spec = bdiscord.SlashBuilder.new("notice", "Publish a notice")
spec.permission(bdiscord.PERM_MANAGE_MESSAGES)
spec.text_option("message", "Notice text", true, 1500)
let limit = bdiscord.Cooldown { ms: 30000, scope: "channel" }
if board.command(spec, limit, publish) is .Err(err) { return .Err(err) }
client.mount(board)
```

After (proposed):

```blood
let board = bdiscord.CommandModule.new("community")
board.guard(server)
board.on_failure(board_failure)
let spec = bdiscord.SlashBuilder.new("notice", "Publish a notice")
spec.permission(bdiscord.PERM_MANAGE_MESSAGES)
spec.text_option("message", "Notice text", true, 1500)
let limit = bdiscord.Cooldown { ms: 30000, scope: "channel" }
if board.command(spec, limit, publish) is .Err(err) { return .Err(err) }
let quote = bdiscord.ContextMenuBuilder.new("Quote notice", "message")
if board.context_menu(quote, quote_notice) is .Err(err) { return .Err(err) }
client.mount(board)
```

### 5.8 D7 — Reusable components and `MessageBuilder` (Proposed)

`SelectOption`:

```blood
pub struct SelectOption {
    pub label: str,
    pub value: str = "",
    pub description: str = "",
    pub emoji: str = "",
    pub default: bool = false,
}
```

`RowBuilder` additions (existing `select(id, placeholder, labels)` stays):

```blood
pub fn RowBuilder.select_options(mut r: RowBuilder, id: str, placeholder: str, options: Vec<SelectOption>, min_values: u64, max_values: u64)
pub fn RowBuilder.role_select(mut r: RowBuilder, id: str, placeholder: str)
pub fn RowBuilder.mentionable_select(mut r: RowBuilder, id: str, placeholder: str)
pub fn RowBuilder.channel_select(mut r: RowBuilder, id: str, placeholder: str, channel_types: Vec<u64>)
pub fn RowBuilder.button_emoji(mut r: RowBuilder, id: str, label: str, style: u64, emoji: str, disabled: bool)
pub fn RowBuilder.link_emoji(mut r: RowBuilder, label: str, url: str, emoji: str)
```

`EmbedBuilder` additions: `timestamp(iso: str)`, `footer_icon(text: str, icon_url: str)`, `author_icon(name: str, link: str, icon_url: str)`.

`MessageBuilder`:

```blood
pub struct MessageBuilder {
    pub content: str = "",
    pub embeds: Vec<str> = [],
    pub components: Vec<str> = [],
    pub poll: Option<PollBuilder> = .None,
    pub ephemeral: bool = false,
    pub suppress_notifications: bool = false,
    pub allowed_mentions: AllowedMentions = AllowedMentions.none(),
    pub reply_to: str = "",
    pub files: Vec<FileUpload> = [],
    pub invalid: bool = false,
    pub reason: str = "",
}

pub fn MessageBuilder.new() -> MessageBuilder
pub fn MessageBuilder.content(mut m: MessageBuilder, text: str)
pub fn MessageBuilder.embed(mut m: MessageBuilder, e: EmbedBuilder)
pub fn MessageBuilder.row(mut m: MessageBuilder, r: RowBuilder)
pub fn MessageBuilder.panel(mut m: MessageBuilder, p: PanelBuilder)
pub fn MessageBuilder.poll(mut m: MessageBuilder, p: PollBuilder)
pub fn MessageBuilder.file(mut m: MessageBuilder, name: str, data: [u8])
pub fn MessageBuilder.reply_to(mut m: MessageBuilder, message_id: str)
pub fn MessageBuilder.ephemeral(mut m: MessageBuilder)
pub fn MessageBuilder.suppress_notifications(mut m: MessageBuilder)
pub fn MessageBuilder.allowed_mentions(mut m: MessageBuilder, a: AllowedMentions)
pub fn MessageBuilder.build(m: MessageBuilder) -> Result<str, str>
pub fn MessageBuilder.reply(m: MessageBuilder) -> Reply
pub fn MessageBuilder.update(m: MessageBuilder) -> Reply
pub fn MessageBuilder.send(m: MessageBuilder, mut api: Rest, channel: str) -> Result<RestReply, str> needs { http.Client, std.sys.Clock }
```

`MessageBuilder` validates: content ≤2000 chars; ≤10 embeds; aggregate embed text ≤6000 chars across all embeds in the message (Discord's documented message-level limit); Components V2 cannot be mixed with content, embeds, poll or stickers (Discord rejects that), while files are allowed only when referenced by File/MediaGallery components; files ≤10 MiB each and ASCII basenames; poll limits; reply reference is a valid snowflake; allowed mentions are explicit.

```blood
pub struct FileUpload { pub name: str, pub data: Vec<u8> }
pub struct AllowedMentions {
    pub parse: Vec<str> = [],      // "users", "roles", "everyone"
    pub users: Vec<str> = [],
    pub roles: Vec<str> = [],
    pub replied_user: bool = false,
}
pub fn AllowedMentions.none() -> AllowedMentions
pub fn AllowedMentions.users(ids: Vec<str>) -> AllowedMentions
pub fn AllowedMentions.roles(ids: Vec<str>) -> AllowedMentions
pub fn AllowedMentions.everyone() -> AllowedMentions
```

Before (actual 0.9, one embed + row):

```blood
let embed = bdiscord.EmbedBuilder.new()
embed.title("Status")
embed.description("All systems operational")
embed.reply()
```

After (proposed, multiple embeds + row + reply reference):

```blood
let status = bdiscord.EmbedBuilder.new()
status.title("Status")
status.description("All systems operational")
let msg = bdiscord.MessageBuilder.new()
msg.embed(status)
msg.embed(incident_embed)
msg.row(actions_row)
msg.reply_to(e.id)
msg.send(mut api, e.channel)
```

### 5.9 D8 — Reducing boilerplate: a before/after example

Before (actual 0.9 style, based on `apps/hello/main.blood` and `workshop.blood`):

```blood
priv fn feedback(e: bdiscord.Event) -> bdiscord.Reply {
    let m = bdiscord.ModalBuilder.new("review", "Feedback")
    m.input("text", "What would you change?", 2u64, true, 1800u64)
    m.reply()
}

priv fn confirm(e: bdiscord.Event) -> bdiscord.Reply {
    bdiscord.ephemeral("Preview only • ${e.option("text")}")
}

priv fn bot() -> bdiscord.Client {
    let client = bdiscord.Client { intents: 33281 }
    client.command("ping", "Check if the bot is online", ping)
    client.on("button", "feedback", feedback)
    client.on("modal", "review", confirm)
    client
}
```

After (proposed):

```blood
priv fn feedback(e: bdiscord.Event) -> bdiscord.Reply {
    let m = bdiscord.ModalBuilder.new("review", "Feedback")
    m.input("text", "What would you change?", 2u64, true, 1800u64)
    m.radio("priority", "Priority", [
        bdiscord.SelectOption { label: "Low", value: "low" },
        bdiscord.SelectOption { label: "High", value: "high" },
    ], true)
    m.reply()
}

priv fn confirm(e: bdiscord.Event) -> bdiscord.Reply {
    let .Ok(text) = e.required_text("text", 1800) else { return bdiscord.ephemeral("Missing feedback.") }
    let .Ok(priority) = e.required_text("priority", 100) else { return bdiscord.ephemeral("Missing priority.") }
    bdiscord.ephemeral("Preview only • ${priority} • ${text}")
}

priv fn bot() -> bdiscord.Client {
    let client = bdiscord.Client.new(bdiscord.ClientConfig.guild_bot())
    client.command("ping", "Check if the bot is online", ping)
    client.on(bdiscord.KIND_BUTTON, "feedback", feedback)
    client.on(bdiscord.KIND_MODAL, "review", confirm)
    client
}
```

### 5.10 Priority 2 acceptance criteria

- `ClientConfig`, `INTENT_*`, `Client.new` and `ClientConfig.validate` are implemented and tested; existing `Client { ... }` construction still compiles.
- `SlashBuilder` supports all option types, choices, min length, localization, contexts, integration types and NSFW; `Client.register_global`/`sync_global` work; `sync_guild` handles all command types; tests cover schema JSON and sync diffs.
- `Reply` defer/follow-up/edit-original/delete-original helpers and worker delivery are implemented with offline HTTP-stub tests, including ordering, callback failure, rate-limit suppression, queue saturation and no token exposure.
- `MessageBuilder` supports content, multiple embeds (aggregate 6000 chars), rows, panel, poll, files, reply reference, allowed mentions and flags; tests cover limits and Components V2 mixing rejection.
- `Event` typed accessors and `values_for` are implemented; tests cover member/message/role/thread/poll/context-menu payloads and multi-value modal fields.
- `ApiError` predicates and `Rest.request_reason`/`checked_reason` are implemented and tested.
- `CommandModule.context_menu` and `CommandModule.on_failure` are implemented and tested.
- All 277 existing tests still pass; new tests cover every new public function; `docs/API.md` and examples are updated.

---

## 6. Priority 3 — New Discord capabilities

### 6.1 Prioritization matrix

| Feature | User value | Effort | Risk | Blood 0.0.22 feasibility | Milestone | Decision |
| --- | --- | --- | --- | --- | --- | --- |
| Context menu commands (USER/MESSAGE) | High | S | Low | Yes | 0.10.0 | **Commit** |
| Modern modal components (select/radio/checkbox/colour) | High | M | Medium | Yes | 0.10.0 | **Commit** |
| Follow-ups, deferred responses, edit/delete original | High | M | Medium | Yes (worker plan) | 0.10.0 | **Commit** |
| Modal interaction collectors | Medium | S | Low | Yes | 0.10.0 | **Commit** |
| Webhooks (execute/manage) | High | M | Low | Yes | 0.10.0 | **Commit** |
| Threads and forums (core) | High | M | Medium | Yes | 0.10.0 | **Commit** |
| Polls | Medium | S | Low | Yes | 0.10.0 | **Commit** |
| Reactions (complete) | Medium | S | Low | Yes | 0.10.0 | **Commit** |
| Application command completeness | High | M | Medium | Yes | 0.10.0 | **Commit** |
| Advanced Components V2 (action rows, section accessories, thumbnail, spoiler, aggregate limits) | Medium | M | Low | Yes | 0.10.0 | **Commit** |
| Guild/member management (selected) | High | M | Medium | Yes | 0.10.0 stretch / 0.11.0 | **Stretch** |
| Role management (selected) | High | M | Medium | Yes | 0.10.0 stretch / 0.11.0 | **Stretch** |
| Scheduled events (basic) | Medium | M | Medium | Yes | 0.10.0 stretch / 0.11.0 | **Stretch** |
| File upload modal component | Medium | M | Medium | Yes (resolved attachments) | 0.11.0 | **Defer** |
| Outgoing webhook events (HTTP endpoint) | Medium | L | High | Yes (Ed25519 + HTTP server) | 0.11.0 | **Defer** |
| Reaction collectors | Low | S | Low | Yes | 0.11.0 | **Defer** |
| Command permissions (Bearer token) | Medium | M | Medium | Needs OAuth2/Bearer token | 0.11.0 | **Defer** |
| Full guild settings (welcome, widgets, vanity, templates, auto-mod, emojis/stickers, invites, soundboard) | Medium | L | Medium | Yes | 0.11.0+ | **Defer** |
| Voice | High | XL | Very high | **Blocked** (Opus, DAVE/MLS, XChaCha20-Poly1305, unaudited crypto) | v1.x if runtime supports | **Blocked** |

### 6.2 Context menu commands (Proposed, 0.10.0)

**Discord API:** application command types `USER` (2) and `MESSAGE` (3); names 1–32 characters, mixed case and spaces allowed; `data.target_id` identifies the target user/message; `data.resolved.users`/`data.resolved.messages` carry the resolved objects. Global limits: 15 USER + 15 MESSAGE commands; guild limits are the same per guild.

**Proposed API:**

```blood
pub struct ContextMenuBuilder {
    pub name: str,
    pub kind: str,                 // "user" or "message"
    pub permission: u64 = 0u64,
    pub nsfw: bool = false,
    pub contexts: Vec<u64> = [],
    pub integration_types: Vec<u64> = [],
    pub invalid: bool = false,
    pub reason: str = "",
}

pub fn ContextMenuBuilder.new(name: str, kind: str) -> ContextMenuBuilder
pub fn ContextMenuBuilder.permission(mut c: ContextMenuBuilder, bit: u64)
pub fn ContextMenuBuilder.nsfw(mut c: ContextMenuBuilder, nsfw: bool)
pub fn ContextMenuBuilder.contexts(mut c: ContextMenuBuilder, contexts: Vec<u64>)
pub fn ContextMenuBuilder.integration_types(mut c: ContextMenuBuilder, types: Vec<u64>)
pub fn ContextMenuBuilder.build(c: ContextMenuBuilder) -> Result<str, str>
pub fn Client.context_menu(mut bot: Client, spec: ContextMenuBuilder, handler: fn(Event) -> Reply) -> Result<(), str>
pub fn CommandModule.context_menu(mut m: CommandModule, spec: ContextMenuBuilder, handler: fn(Event) -> Reply) -> Result<(), str>
```

`event_from` changes: for interaction type 2, read `data.type`; type 1 → `kind = "slash"`, type 2 → `kind = "user_command"`, type 3 → `kind = "message_command"`; read `data.target_id`; parse `data.resolved.users[target_id]` into `Event.target_user()` and `data.resolved.messages[target_id]` into `Event.target_message()`. `Client.commands()` emits `{"type":2,"name":...}` / `{"type":3,"name":...}`. `sync_guild`/`sync_global` match `(type, name)` and compare name/permission/nsfw/contexts/integration_types.

**Before (actual 0.9):** not possible; raw REST registration and manual interaction JSON parsing.

**After (proposed):**

```blood
priv fn inspect_user(e: bdiscord.Event) -> bdiscord.Reply {
    let .Some(target) = e.target_user() else { return bdiscord.ephemeral("Missing target.") }
    bdiscord.ephemeral("User ${target.id}")
}

priv fn quote_message(e: bdiscord.Event) -> bdiscord.Reply {
    let .Some(msg) = e.target_message() else { return bdiscord.ephemeral("Missing message.") }
    bdiscord.ephemeral("Message ${msg.id}: ${msg.content}")
}

let user_cmd = bdiscord.ContextMenuBuilder.new("Inspect user", "user")
if client.context_menu(user_cmd, inspect_user).is_err() { return bdiscord.Client {} }
let msg_cmd = bdiscord.ContextMenuBuilder.new("Quote message", "message")
if client.context_menu(msg_cmd, quote_message).is_err() { return bdiscord.Client {} }
```

**Feasibility:** low risk. Changes are confined to `builders.blood`/`client.blood`/`modules.blood`/`sync.blood`/`main.blood` (CLI registration) and tests. Name validation uses `std.text.char_count` (1–32 chars) and rejects control characters; chat-input names keep the strict lowercase regex.

**Tests:** builder limits (name length Unicode, kind, permissions, contexts), schema JSON, event decoding for USER/MESSAGE with resolved data, dispatch, duplicate/collision rejection, sync diff for types 2/3, module mount/replace, Unicode names.

### 6.3 Modern modal components (Proposed, 0.10.0)

**Discord API:** modals have 1–5 top-level components; `Label` (type 18) wraps one control with a label (≤45 chars) and optional description (≤100 chars). Supported controls: Text Input (4), String Select (3), User/Role/Mentionable/Channel Select (5–8), File Upload (19), Radio Group (21), Checkbox Group (22), Checkbox (23), Color Picker (28). Text Input: `custom_id` 1–100, style 1/2, `min_length` 0–4000, `max_length` 1–4000, `required`, `value`, `placeholder`. String Select: 1–25 options, `min_values`/`max_values`, `required`. Radio Group: 2–10 options, `required`. Checkbox Group: 1–10 options, `min_values`/`max_values`, `required`. Checkbox: `default`. Color Picker: `required`, `default` 0–0xFFFFFF. File Upload: `min_values` 0–10, `max_values` 1–10, `required` (deferred to 0.11).

**Proposed API:**

```blood
pub fn ModalBuilder.select(mut m: ModalBuilder, id: str, label: str, placeholder: str, options: Vec<SelectOption>, required: bool, multiple: bool)
pub fn ModalBuilder.user_select(mut m: ModalBuilder, id: str, label: str, required: bool)
pub fn ModalBuilder.role_select(mut m: ModalBuilder, id: str, label: str, required: bool)
pub fn ModalBuilder.mentionable_select(mut m: ModalBuilder, id: str, label: str, required: bool)
pub fn ModalBuilder.channel_select(mut m: ModalBuilder, id: str, label: str, required: bool, channel_types: Vec<u64>)
pub fn ModalBuilder.radio(mut m: ModalBuilder, id: str, label: str, options: Vec<SelectOption>, required: bool)
pub fn ModalBuilder.checkbox_group(mut m: ModalBuilder, id: str, label: str, options: Vec<SelectOption>, min_values: u64, max_values: u64, required: bool)
pub fn ModalBuilder.checkbox(mut m: ModalBuilder, id: str, label: str, default: bool)
pub fn ModalBuilder.color(mut m: ModalBuilder, id: str, label: str, required: bool, default_rgb: Option<u64>)
```

`ModalBuilder` keeps `input` and `build`; `TextForm` remains for text-only forms. `Event` parsing changes in `read_fields`:

- Label (18) → nested `component`:
  - Text Input (4) → key/value from `value`;
  - String Select (3), User/Role/Mentionable/Channel Select (5–8), Checkbox Group (22), File Upload (19) → one key/value pair per entry in `values`;
  - Radio Group (21) → key/value from `value`;
  - Checkbox (23) → key/value `"true"`/`"false"` from boolean `value`;
  - Color Picker (28) → key/value decimal string from integer `value` (empty if null).
- `Event.option(key)` returns the first value; `Event.values_for(key)` returns all values; `Event.required_text`/`uint`/`boolean` keep rejecting duplicate keys.

`reply_valid_for`/`modal_control_ok` validation is extended to check: label/description lengths, option counts (string 1–25, radio 2–10, checkbox group 1–10), option label/value lengths (≤100), `min_values`/`max_values` ranges, `required`, `default` ranges, and the 1–5 top-level component limit. The existing F-001 fallback behavior (one safe ephemeral reply, no cooldown consumed) is preserved.

**Before (actual 0.9):**

```blood
let m = bdiscord.ModalBuilder.new("review", "Feedback")
m.input("text", "What would you change?", 2u64, true, 1800u64)
m.reply()
```

**After (proposed):**

```blood
let m = bdiscord.ModalBuilder.new("review", "Feedback")
m.input("text", "What would you change?", 2u64, true, 1800u64)
m.select("topic", "Topic", "Choose a topic", [
    bdiscord.SelectOption { label: "Commands", value: "commands", description: "Slash commands and options" },
    bdiscord.SelectOption { label: "Components", value: "components" },
], true, false)
m.radio("priority", "Priority", [
    bdiscord.SelectOption { label: "Low", value: "low" },
    bdiscord.SelectOption { label: "High", value: "high" },
], true)
m.checkbox("contact", "Contact me about this feedback", false)
m.color("accent", "Preferred accent colour", false, .None)
m.reply()
```

```blood
priv fn review(e: bdiscord.Event) -> bdiscord.Reply {
    let .Ok(topic) = e.required_text("topic", 100) else { return bdiscord.ephemeral("Missing topic.") }
    let .Ok(priority) = e.required_text("priority", 100) else { return bdiscord.ephemeral("Missing priority.") }
    let contact = e.boolean("contact") ?? false
    let accent = e.option("accent")
    bdiscord.ephemeral("${topic} • ${priority} • contact=${contact} • accent=${accent}")
}
```

**Feasibility:** medium. The main work is `read_fields` nested parsing, builder serialization and validation; no new runtime dependency. File Upload is deferred because it needs `resolved.attachments` parsing and attachment upload integration.

**Tests:** builder limits for each control (Unicode label/option lengths, counts, min/max, required), modal JSON shape, event parsing for single/multi select, radio, checkbox group, checkbox, colour (including null optional colour), validation rejection of malformed modals, F-001 fallback preserved, `TextForm` regression.

### 6.4 Follow-up messages and deferred responses (Proposed, 0.10.0)

Covered in Section 5.5 from the DX angle; the capability details:

- **Deferred message:** `Reply.defer()` → callback type 5; `Reply.defer_update()` → callback type 6.
- **Edit original:** `PATCH /webhooks/{application_id}/{interaction_token}/messages/@original`; `Reply.edit_original(text)` or `edit_original_data(json)`.
- **Delete original:** `DELETE /webhooks/{application_id}/{interaction_token}/messages/@original`; `Reply.delete_original()`.
- **Follow-up:** `POST /webhooks/{application_id}/{interaction_token}` with `wait=true`; `Reply.followup(text)`, `followup_ephemeral(text)`, `followup_data(json, ephemeral)`.
- **Update message:** `Reply { kind: 7 }` via builder `.update()` helpers; existing pager behavior unchanged.
- **Limits:** interaction tokens are valid for 15 minutes; initial response within 3 seconds; user-installed apps not installed in a guild are limited to 5 follow-ups per interaction (Discord API); follow-ups are sent in order; no replay of non-idempotent actions; queue saturation/expiry counted.
- **Low-level REST helpers (proposed):** `Rest.followup(app, token, data)`, `Rest.edit_original(app, token, data)`, `Rest.delete_original(app, token)` for advanced callers; tokens are sensitive and must not be logged. The handler-facing API stays `Reply`-based so tokens never enter `Event`.

**Worker design:** extend `Delivery` with `followups: Vec<Followup>`, `edit_original: Option<str>`, `delete_original: bool`; the work worker executes callback → edit/delete → follow-ups in order; each HTTP call uses the run worker book and updates delivery counters; a failed callback skips the rest; a failed edit/follow-up does not retry non-idempotent POSTs (the existing no-replay rule). Offline tests use the existing HTTP stub; live verification is tracked separately.

**Tests:** callback type 5/6 validation, edit/delete/follow-up ordering, callback failure skips follow-ups, queue saturation, expiry, rate-limit suppression, delivery counters, no token in `Event`/errors, Unicode text limits, follow-up limit validation.

### 6.5 Interaction collectors (Proposed, 0.10.0)

**Current:** `Collector` supports messages, button and select; `Client.collectors` is a public `Vec<Collector>`; `StreamState.ingest` matches events and sets `Event.collected`/`collection_complete`.

**Proposed:**

```blood
pub fn Collector.new(kind: str, key: str, channel: str, author: str, until_ms: u64, limit: u64) -> Collector
pub fn Client.collect(mut bot: Client, c: Collector) -> bool
```

- `kind: "modal"`: match `e.kind == "modal"`, `e.name == key`, `e.channel == channel`, `e.user_id == author`; collect all submitted field values (flattened) into `Event.collected`; `collection_complete` at `limit`. Optional `source_message`/`origin_id` filter if set (for modals opened from a component).
- Existing `kind: ""` (messages), `"button"`, `"select"` behavior unchanged.
- `Client.collect` appends to `client.collectors` and returns false if the collector is invalid (missing IDs, limit 0 or >100, `until_ms == 0`).
- Reaction collectors (`kind: "reaction"`) are deferred to 0.11.0 (needs emoji/message fields and reaction event filters).

**Before (actual 0.9):**

```blood
let c = bdiscord.Collector { kind: "button", custom_id: "confirm", source_message: msg_id, channel: ch, author: uid, until_ms: deadline, limit: 1u64 }
client.collectors.push(c)
```

**After (proposed):**

```blood
let c = bdiscord.Collector.new("modal", "review", e.channel, e.user_id, deadline_ms, 1u64)
client.collect(c)
```

**Tests:** modal collector matching (custom id, author, channel, expiry, limit), multi-value collection, cancellation/sweep, replacement READY cancels, RESUMED keeps, invalid collector rejection, existing collector regressions.

### 6.6 Webhooks (Proposed, 0.10.0)

**Discord API:** incoming webhooks execute without bot auth (`POST /webhooks/{id}/{token}`), support `wait`, `thread_id`, `with_components`, `thread_name`, `applied_tags`, content/embeds/components/poll/files, username/avatar override; webhook management requires `MANAGE_WEBHOOKS` (`POST /channels/{id}/webhooks`, `GET /channels/{id}/webhooks`, `GET /guilds/{id}/webhooks`, `GET/PATCH/DELETE /webhooks/{id}`); webhook messages can be fetched/edited/deleted with the token.

**Proposed API:**

```blood
pub struct Webhook {
    pub id: str,
    pub token: str,
}

pub struct WebhookOptions {
    pub username: str = "",
    pub avatar_url: str = "",
    pub thread_id: str = "",
    pub thread_name: str = "",
    pub applied_tags: Vec<str> = [],
    pub wait: bool = true,
    pub with_components: bool = false,
}

pub fn Webhook.new(id: str, token: str) -> Webhook
pub fn Webhook.from_url(url: str) -> Result<Webhook, str>
pub fn Webhook.execute(w: Webhook, mut api: Rest, message: MessageBuilder, options: WebhookOptions) -> Result<RestReply, str> needs { http.Client, std.sys.Clock }
pub fn Webhook.edit_message(w: Webhook, mut api: Rest, message_id: str, message: MessageBuilder) -> Result<RestReply, str> needs { http.Client, std.sys.Clock }
pub fn Webhook.delete_message(w: Webhook, mut api: Rest, message_id: str) -> Result<RestReply, str> needs { http.Client, std.sys.Clock }
pub fn Webhook.get_message(w: Webhook, mut api: Rest, message_id: str) -> Result<RestReply, str> needs { http.Client, std.sys.Clock }

pub fn Rest.create_webhook(mut api: Rest, channel: str, name: str, avatar: str) -> Result<RestReply, str> needs { http.Client, std.sys.Clock }
pub fn Rest.channel_webhooks(mut api: Rest, channel: str) -> Result<RestReply, str> needs { http.Client, std.sys.Clock }
pub fn Rest.guild_webhooks(mut api: Rest, guild: str) -> Result<RestReply, str> needs { http.Client, std.sys.Clock }
pub fn Rest.webhook(mut api: Rest, id: str) -> Result<RestReply, str> needs { http.Client, std.sys.Clock }
pub fn Rest.modify_webhook(mut api: Rest, id: str, name: str, avatar: str, channel: str) -> Result<RestReply, str> needs { http.Client, std.sys.Clock }
pub fn Rest.delete_webhook(mut api: Rest, id: str) -> Result<RestReply, str> needs { http.Client, std.sys.Clock }
```

**Transport detail:** `Rest.perform` currently rejects an empty token. For webhook execution without a bot token, `Rest.perform` should allow an empty token only for `/webhooks/` paths (the transport already omits `Authorization` for `/webhooks/` and `/interactions/`). `Webhook.execute` validates id/token, `thread_id`/`thread_name` mutual rules, `applied_tags` only with `thread_name`, and `with_components` semantics (application-owned webhooks can always send components; non-application-owned webhooks need `with_components` and can only use non-interactive components). `Rest.create_webhook` validates the name (1–80 chars, must not contain `clyde` or `discord`, case-insensitive). Incoming webhook execution rejects `MessageBuilder.ephemeral` and `MessageBuilder.reply_to` (webhooks cannot send ephemeral messages or reply references); interaction follow-ups may be ephemeral. Webhook files are deferred to 0.11.0; content/embeds/components/poll are supported in 0.10.0.

**Before (actual 0.9):**

```blood
let api = bdiscord.Rest.new(token)
let body = "{\"content\":\"Deploy finished\",\"allowed_mentions\":{\"parse\":[]}}"
let _ = api.request("POST", "/webhooks/${id}/${hook_token}?wait=true", body)
```

**After (proposed):**

```blood
let hook = bdiscord.Webhook.new(id, hook_token)
let msg = bdiscord.MessageBuilder.new()
msg.content("Deploy finished")
let _ = hook.execute(mut api, msg, bdiscord.WebhookOptions { username: "CI", thread_id: thread_id })
```

**Tests:** URL parsing, id/token validation, execute query/body JSON, wait/thread/with_components options, edit/delete/get message, management endpoints, empty-token webhook path, auth header omitted for webhooks, Unicode limits, mention-safe defaults, error statuses.

### 6.7 Threads and forums (Proposed, 0.10.0)

**Discord API:** start thread from message (`POST /channels/{id}/messages/{message_id}/threads`), start thread without message (`POST /channels/{id}/threads`, type 11 public / 12 private), start thread in forum/media (`POST /channels/{id}/threads` with `message` and `applied_tags`), join/leave, add/remove/get/list thread members, list active threads (`GET /guilds/{id}/threads/active`), list archived threads (public/private), edit thread (`PATCH /channels/{id}` with `name`, `archived`, `auto_archive_duration`, `locked`, `rate_limit_per_user`, `applied_tags`), delete thread. Forum/media channels have `available_tags` (id, name, moderated, emoji), `default_auto_archive_duration`, `default_thread_rate_limit_per_user`, `flags` (`REQUIRE_TAG`). Events: `THREAD_CREATE`, `THREAD_UPDATE`, `THREAD_DELETE`, `THREAD_MEMBER_UPDATE`, `THREAD_MEMBERS_UPDATE`, `THREAD_LIST_SYNC`.

**Proposed API:**

```blood
pub struct Thread {
    pub id: str,
    pub guild: str,
    pub parent: str,
    pub name: str,
    pub owner: str,
    pub kind: str,                 // "public", "private", "announcement", "forum"
    pub archived: bool = false,
    pub locked: bool = false,
    pub auto_archive_duration: u64 = 1440u64,
    pub applied_tags: Vec<str> = [],
    pub message_count: u64 = 0u64,
    pub member_count: u64 = 0u64,
}

pub fn Thread.parse(d: std.json.Value) -> Option<Thread>
pub fn Channel.start_thread(mut c: Channel, mut api: Rest, name: str, kind: str, auto_archive_duration: u64) -> Result<Thread, ApiError> needs { http.Client, std.sys.Clock }
pub fn Channel.start_thread_from_message(mut c: Channel, mut api: Rest, message_id: str, name: str, auto_archive_duration: u64) -> Result<Thread, ApiError> needs { http.Client, std.sys.Clock }
pub fn Channel.start_forum_thread(mut c: Channel, mut api: Rest, name: str, content: str, applied_tags: Vec<str>, auto_archive_duration: u64) -> Result<Thread, ApiError> needs { http.Client, std.sys.Clock }
pub fn Thread.edit(mut t: Thread, mut api: Rest, name: str, archived: bool, locked: bool, auto_archive_duration: u64) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
pub fn Thread.join(mut t: Thread, mut api: Rest) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
pub fn Thread.leave(mut t: Thread, mut api: Rest) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
pub fn Thread.add_member(mut t: Thread, mut api: Rest, user: str) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
pub fn Thread.remove_member(mut t: Thread, mut api: Rest, user: str) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
pub fn Channel.active_threads(mut c: Channel, mut api: Rest) -> Result<Vec<Thread>, ApiError> needs { http.Client, std.sys.Clock }
pub fn Channel.archived_threads(mut c: Channel, mut api: Rest, kind: str, before: str, limit: u64) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
```

`Channel` gains additive fields: `topic`, `flags`, `available_tags: Vec<ForumTag>`, `default_auto_archive_duration`, `default_thread_rate_limit_per_user`. `ForumTag { id, name, moderated, emoji }`. `Event.thread()` returns `Option<Thread>` for thread events. `Thread.edit` validates `auto_archive_duration` ∈ {60, 1440, 4320, 10080} and name 1–100 chars; `rate_limit_per_user` and `applied_tags` editing are deferred to 0.11.0. `start_thread` accepts `kind` `"public"` or `"private"`; `start_thread_from_message` creates a public/announcement thread from an existing message; `start_forum_thread` requires a non-empty name (1–100), content ≤2000, valid tag IDs, and respects `REQUIRE_TAG`.

**Before (actual 0.9):**

```blood
let _ = api.request("POST", "/channels/${channel}/threads", "{\"name\":\"Release notes\",\"type\":11}")
```

**After (proposed):**

```blood
let .Ok(thread) = channel.start_thread(mut api, "Release notes", "public", 1440) else { ... }
let .Ok(post) = forum.start_forum_thread(mut api, "Bug report", "Details...", [tag_id], 1440) else { ... }
```

**Tests:** thread/forum JSON parsing, create from message/without message/forum, edit/archive/lock, join/leave/members, active/archived listing, tag validation, event decoding, Unicode name limits, error statuses.

### 6.8 Polls (Proposed, 0.10.0)

**Discord API:** poll create request: question text 1–300 chars, 1–10 answers (text 1–55 chars, optional emoji), `duration` 1–768 hours (default 24), `allow_multiselect` (default false), `layout_type` 1; polls are sent with a message; bots cannot vote; `GET /channels/{id}/polls/{message_id}/answers/{answer_id}` lists voters (1–100, `after`); `POST /channels/{id}/polls/{message_id}/expire` ends a poll; poll results include `is_finalized` and `answer_counts`.

**Proposed API:**

```blood
pub struct PollAnswer { pub text: str, pub emoji: str = "" }

pub struct PollBuilder {
    pub question: str,
    pub answers: Vec<PollAnswer> = [],
    pub duration_hours: u64 = 24u64,
    pub allow_multiselect: bool = false,
    pub invalid: bool = false,
    pub reason: str = "",
}

pub fn PollBuilder.new(question: str) -> PollBuilder
pub fn PollBuilder.answer(mut p: PollBuilder, text: str, emoji: str)
pub fn PollBuilder.duration(mut p: PollBuilder, hours: u64)
pub fn PollBuilder.multiselect(mut p: PollBuilder, allow: bool)
pub fn PollBuilder.build(p: PollBuilder) -> Result<str, str>

pub struct Poll { ... }
pub fn Poll.parse(d: std.json.Value) -> Option<Poll>
pub fn Rest.end_poll(mut api: Rest, channel: str, message: str) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
pub fn Rest.poll_voters(mut api: Rest, channel: str, message: str, answer_id: u64, after: str, limit: u64) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
```

`MessageBuilder.poll(poll)` attaches the poll; `Message.parse` gains `poll: Option<Poll>`; `Event.poll()` returns it for `MESSAGE_CREATE`/`MESSAGE_UPDATE`. Limits: question 1–300 chars, answers 1–10, answer text 1–55 chars, duration 1–768 hours, `answer_id` ≥1, limit 1–100.

**Before (actual 0.9):** raw JSON via `Rest.request`.

**After (proposed):**

```blood
let poll = bdiscord.PollBuilder.new("Lunch?")
poll.answer("Pizza", "")
poll.answer("Tacos", "")
poll.duration(24)
let msg = bdiscord.MessageBuilder.new()
msg.poll(poll)
let _ = msg.send(mut api, channel)
```

**Tests:** builder limits (Unicode question/answer lengths, answer count, duration), JSON shape, message send with poll, poll parsing/results, end poll, voters pagination, event poll accessor, error statuses.

### 6.9 Reactions (Proposed, 0.10.0)

**Discord API:** create own reaction (`PUT .../reactions/{emoji}/@me`), delete own (`DELETE .../@me`), delete user reaction (`DELETE .../{user}`), get reactors (`GET .../reactions/{emoji}?after=&limit=`), delete all reactions (`DELETE .../reactions`), delete all for emoji (`DELETE .../reactions/{emoji}`). Emoji must be URL-encoded or `name:id` for custom emoji.

**Proposed API:**

```blood
pub fn Rest.remove_reaction(mut api: Rest, channel: str, message: str, emoji: str) -> Result<RestReply, str> needs { http.Client, std.sys.Clock }
pub fn Rest.remove_user_reaction(mut api: Rest, channel: str, message: str, emoji: str, user: str) -> Result<RestReply, str> needs { http.Client, std.sys.Clock }
pub fn Rest.clear_reactions(mut api: Rest, channel: str, message: str) -> Result<RestReply, str> needs { http.Client, std.sys.Clock }
pub fn Rest.clear_emoji_reactions(mut api: Rest, channel: str, message: str, emoji: str) -> Result<RestReply, str> needs { http.Client, std.sys.Clock }
pub fn Rest.reaction_users(mut api: Rest, channel: str, message: str, emoji: str, after: str, limit: u64) -> Result<RestReply, str> needs { http.Client, std.sys.Clock }
```

Event decoding adds `MESSAGE_REACTION_REMOVE_ALL` and `MESSAGE_REACTION_REMOVE_EMOJI` (message id, channel, emoji where present). `Message.parse` gains `reactions: Vec<Reaction>` (additive) with `Reaction { emoji, count, me }`.

**Before (actual 0.9):** `api.react(channel, id, emoji)` only.

**After (proposed):**

```blood
let _ = api.remove_reaction(channel, message, "👍")
let _ = api.clear_reactions(channel, message)
let _ = api.reaction_users(channel, message, "👍", "", 100)
```

**Tests:** each endpoint path/method/encoding, validation (IDs, emoji non-empty, limit 1–100, after snowflake), event decoding, Unicode emoji encoding, error statuses.

### 6.10 Application command completeness (Proposed, 0.10.0)

Covered in Section 5.3. Summary of what 0.10.0 adds:

- Option types: USER (6), CHANNEL (7, with `channel_types`), ROLE (8), MENTIONABLE (9), NUMBER (10, with min/max), in addition to existing STRING/INTEGER/BOOLEAN/ATTACHMENT and SUB_COMMAND/SUB_COMMAND_GROUP.
- Choices for STRING/INTEGER/NUMBER (≤25 per option, name 1–100, string value ≤100, integer/number within safe range).
- `min_length` for STRING (0–6000), `max_length` (1–6000).
- Localizations for command/option name and description (Discord locale keys; values follow the same length rules).
- `contexts` (0–2), `integration_types` (0–1), `nsfw`.
- Global registration/sync (`Client.register_global`, `Client.sync_global`) and guild sync for all command types.
- `Client.commands()` emits all types; `sync_guild`/`sync_global` compare all types.
- Command permissions (per-user/role/channel) require a Bearer token with `applications.commands.permissions.update`; deferred to 0.11.0 (OAuth2/Bearer token support is out of scope for 0.10.0).

**Tests:** schema JSON for every option type/choice/localization/context/integration/NSFW, required-before-optional, duplicate option names, 25-option/25-choice limits, Unicode lengths, global/guild sync diffs, event decoding of all option types (values arrive as strings; `Event.option`/`values_for`), permission checks.

### 6.11 Advanced Components V2 (Proposed, 0.10.0)

**Discord API:** Components V2 flag `1 << 15`; messages allow up to 40 total components (nested included); text across all Text Display components ≤4000 characters; content/embeds/poll/stickers are disabled when the flag is set; Container (17) children: Action Row, Text Display, Section, Media Gallery, Separator, File, Collapsible; Section (9) accessory: Button or Thumbnail; Thumbnail (11); File (13); Separator (14); Container `spoiler`; Action Row (1) with buttons/selects; new 2026 components Collapsible (24), Overflow Menu (25), Menu Action Item (26).

**Proposed 0.10.0 additions to `PanelBuilder`:**

```blood
pub fn PanelBuilder.spoiler(mut p: PanelBuilder, spoiler: bool)
pub fn PanelBuilder.action_row(mut p: PanelBuilder, row: RowBuilder)
pub fn PanelBuilder.section_thumbnail(mut p: PanelBuilder, text: str, url: str)
pub fn PanelBuilder.section_link(mut p: PanelBuilder, text: str, label: str, url: str)
```

- Thumbnail (type 11) is only valid as a Section accessory, so it is exposed through `section_thumbnail`, not as a top-level panel item.
- `PanelBuilder.build` enforces 40 total components (counting nested children) and 4000 characters across all Text Display content (Unicode chars), in addition to per-text 4000 and URL validation.
- `PanelBuilder` still emits one Container; multiple containers/top-level components can be added in 0.11 if needed.
- `RowBuilder` additions from Section 5.8 (select options, role/mentionable/channel selects, emoji/disabled buttons) work inside `PanelBuilder.action_row`.
- **Deferred to 0.11.0:** File component (13) and attachment references, Collapsible (24), Overflow Menu (25) / Menu Action Item (26), multiple containers, full 2026 component set.

**Before (actual 0.9):**

```blood
let p = bdiscord.PanelBuilder.new()
p.accent(0xE74C3Cu64)
p.text("**Discord Blood** - choose an option below.")
p.separator(true, 2u64)
p.section("Open a private feedback form", "feedback", "Feedback")
p.gallery(["https://cdn.discordapp.com/embed/avatars/0.png"])
p.reply()
```

**After (proposed):**

```blood
let p = bdiscord.PanelBuilder.new()
p.accent(0xE74C3Cu64)
p.spoiler(false)
p.text("**Discord Blood** - choose an option below.")
p.section_thumbnail("Read the docs", "https://cdn.discordapp.com/embed/avatars/0.png")
p.action_row(actions_row)
p.separator(true, 2u64)
p.gallery(["https://cdn.discordapp.com/embed/avatars/0.png"])
p.reply()
```

**Tests:** component count 40 (nested), aggregate 4000 chars (Unicode), spoiler, action row inside container, section thumbnail/link, invalid URL/empty text, Components V2 mixing rejection in `MessageBuilder`, existing panel regressions.

### 6.12 Guild and member management (Proposed; 0.10.0 stretch / 0.11.0)

**Scope for the first cut (selected high-value operations):**

```blood
pub fn Guild.member(mut g: Guild, mut api: Rest, user: str) -> Result<Member, ApiError> needs { http.Client, std.sys.Clock }
pub fn Guild.members(mut g: Guild, mut api: Rest, limit: u64, after: str) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
pub fn Member.edit(mut m: Member, mut api: Rest, nick: str, roles: Vec<str>, mute: bool, deaf: bool, timeout_until: str, channel: str, reason: str) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
pub fn Member.add_role(mut m: Member, mut api: Rest, role: str, reason: str) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
pub fn Member.remove_role(mut m: Member, mut api: Rest, role: str, reason: str) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
pub fn Member.kick(mut m: Member, mut api: Rest, reason: str) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
pub fn Guild.ban(mut g: Guild, mut api: Rest, user: str, delete_message_seconds: u64, reason: str) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
pub fn Guild.unban(mut g: Guild, mut api: Rest, user: str, reason: str) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
pub fn Guild.bans(mut g: Guild, mut api: Rest, limit: u64, before: str) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
```

**Feasibility:** medium. Endpoints are straightforward; the main work is validation (snowflakes, role hierarchy, timeout ISO8601, ban delete seconds 0–604800, limit 1–1000), audit-log reasons (`X-Audit-Log-Reason`), permission checks and tests. `Member.edit` should not let the bot act above its own highest role; the SDK can validate hierarchy using `Guild.outranks` when the guild/member snapshots are available, and otherwise document that Discord enforces it. `Member.edit` with `roles` replaces the member's roles (Discord semantics); provide `add_role`/`remove_role` for single changes.

**Before (actual 0.9):**

```blood
let _ = api.request("PATCH", "/guilds/${g}/members/${u}", "{\"nick\":\"New nick\"}")
```

**After (proposed):**

```blood
let .Ok(member) = guild.member(mut api, user) else { ... }
let _ = member.edit(mut api, "New nick", [], false, false, "", "", "Nickname cleanup")
let _ = member.add_role(mut api, role_id, "Verified")
```

**Tests:** each endpoint method/path/body, validation, audit reason header, hierarchy checks, error statuses, Unicode nick limits, pagination.

### 6.13 Role management (Proposed; 0.10.0 stretch / 0.11.0)

```blood
pub fn Guild.roles(mut g: Guild, mut api: Rest) -> Result<Vec<Role>, ApiError> needs { http.Client, std.sys.Clock }
pub fn Guild.create_role(mut g: Guild, mut api: Rest, name: str, permissions: u64, color: u64, hoist: bool, mentionable: bool, reason: str) -> Result<Role, ApiError> needs { http.Client, std.sys.Clock }
pub fn Role.edit(mut r: Role, mut api: Rest, name: str, permissions: u64, color: u64, hoist: bool, mentionable: bool, reason: str) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
pub fn Role.delete(mut r: Role, mut api: Rest, reason: str) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
pub fn Guild.set_role_positions(mut g: Guild, mut api: Rest, positions: Vec<RolePosition>, reason: str) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
```

`RolePosition { id: str, position: u64 }`. Validation: name 1–100 chars, colour 0–0xFFFFFF, permissions within Discord's bitfield, role position list ≤ guild roles, audit reason. `Role` model gains `color`, `hoist`, `mentionable`, `managed`, `position` (additive fields with defaults). `Guild.roles` returns typed `Vec<Role>`; `Guild.role(id)` already exists.

**Before (actual 0.9):** raw REST/CLI (`role-create`, `role-delete`, `role-give`, `role-take`).

**After (proposed):**

```blood
let .Ok(role) = guild.create_role(mut api, "Verified", bdiscord.PERM_MANAGE_MESSAGES, 0x2ECC71, false, true, "Verification role") else { ... }
let _ = role.edit(mut api, "Verified", bdiscord.PERM_MANAGE_MESSAGES, 0x2ECC71, true, true, "Hoist verified")
```

**Tests:** create/edit/delete/positions, validation, audit reason, hierarchy (cannot edit/delete roles above the bot), Unicode names, error statuses.

### 6.14 Scheduled events (Proposed; 0.10.0 stretch / 0.11.0)

**Scope for the first cut:** list/create/get/modify/delete events, list subscribed users, status transitions (SCHEDULED → ACTIVE → COMPLETED, SCHEDULED → CANCELED), entity types STAGE_INSTANCE (1), VOICE (2), EXTERNAL (3), privacy GUILD_ONLY (2), name 1–100, description 1–1000, external location 1–100, max 100 active/scheduled events per guild. Recurrence rules are deferred to 0.11.0 (complex iCalendar subset with many Discord restrictions).

```blood
pub struct ScheduledEvent { ... }
pub struct EventBuilder { ... }

pub fn EventBuilder.new(name: str, start_iso: str, entity_type: str) -> EventBuilder
pub fn EventBuilder.description(mut b: EventBuilder, text: str)
pub fn EventBuilder.end(mut b: EventBuilder, iso: str)
pub fn EventBuilder.channel(mut b: EventBuilder, channel: str)
pub fn EventBuilder.location(mut b: EventBuilder, location: str)
pub fn EventBuilder.image(mut b: EventBuilder, data_uri: str)
pub fn EventBuilder.build(b: EventBuilder) -> Result<str, str>

pub fn Guild.scheduled_events(mut g: Guild, mut api: Rest, with_user_count: bool) -> Result<Vec<ScheduledEvent>, ApiError> needs { http.Client, std.sys.Clock }
pub fn Guild.create_event(mut g: Guild, mut api: Rest, spec: EventBuilder) -> Result<ScheduledEvent, ApiError> needs { http.Client, std.sys.Clock }
pub fn ScheduledEvent.edit(mut e: ScheduledEvent, mut api: Rest, spec: EventBuilder) -> Result<ScheduledEvent, ApiError> needs { http.Client, std.sys.Clock }
pub fn ScheduledEvent.delete(mut e: ScheduledEvent, mut api: Rest) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
pub fn ScheduledEvent.users(mut e: ScheduledEvent, mut api: Rest, limit: u64, with_member: bool, before: str, after: str) -> Result<RestReply, ApiError> needs { http.Client, std.sys.Clock }
```

Event decoding: `GUILD_SCHEDULED_EVENT_CREATE`, `GUILD_SCHEDULED_EVENT_UPDATE`, `GUILD_SCHEDULED_EVENT_DELETE`, `GUILD_SCHEDULED_EVENT_USER_ADD`, `GUILD_SCHEDULED_EVENT_USER_REMOVE`; `Event.scheduled_event()` accessor (proposed).

**Before (actual 0.9):** raw REST.

**After (proposed):**

```blood
let spec = bdiscord.EventBuilder.new("Community night", "2026-12-30T20:00:00Z", "external")
spec.location("Voice lounge")
spec.end("2026-12-30T21:00:00Z")
let .Ok(event) = guild.create_event(mut api, spec) else { ... }
```

**Tests:** builder validation per entity type, create/edit/delete/list/users, status transitions, event decoding, error statuses, Unicode limits.

### 6.15 Voice feasibility (Blocked in Blood 0.0.22)

**What Discord voice requires (official docs):**

- Gateway opcode 4 voice state update; wait for `VOICE_STATE_UPDATE` (session id) and `VOICE_SERVER_UPDATE` (token, endpoint).
- Voice WebSocket v8: identify (with `max_dave_protocol_version`), heartbeat with `seq_ack`, resume, session description, speaking, media sink wants.
- UDP connection: IP discovery, Select Protocol, RTP packets (`0x80 0x78`, sequence, timestamp, SSRC) carrying Opus 48 kHz stereo audio.
- Transport encryption: `aead_xchacha20_poly1305_rtpsize` is required; `aead_aes256_gcm_rtpsize` is preferred when available.
- End-to-end encryption (DAVE): MLS (RFC 9420) group, key packages, proposals/commits, transitions, per-sender ratchets, AES-128-GCM frame encryption. Discord's docs state E2EE is the only supported mode for calls starting 2026-03-01, so a voice client without DAVE is not viable today.
- Opus encoding/decoding (Discord expects Opus frames; bots that only receive still need to decode Opus to PCM).

**What Blood 0.0.22 provides:**

- UDP sockets (`std.sys.bind_udp`, `std.sys.dial_udp`, `send_to`, `recv_from`).
- WebSocket framing (`pkg/http/websocket.blood`) and HTTP client/server (`pkg/http`).
- AES-GCM (`std.crypto.aes_gcm`), ChaCha20-Poly1305 (`std.crypto.chacha20_poly1305`), Ed25519, X25519, HKDF, SHA-2.
- **Missing:** XChaCha20-Poly1305/HChaCha20 (required mode), MLS/DAVE, Opus codec, and any voice-specific library. Blood's crypto/TLS are explicitly unaudited.

**Conclusion:** voice is **not feasible in 0.10.0** (or 0.11.0) without external C libraries (libopus, libdave) via FFI, which conflicts with the "all Blood, no unnecessary external dependencies" constraint. It is listed as **Blocked** and revisited in v1.x only if Blood gains Opus/MLS support or the project explicitly approves an optional FFI voice module. No voice API is proposed as working.

**Readiness checklist for a future voice module:**

1. Blood package or std support for Opus encode/decode (or approved FFI binding).
2. XChaCha20-Poly1305 (or a documented supported mode) in `std.crypto`.
3. MLS (RFC 9420) + DAVE protocol implementation in Blood (or approved libdave binding).
4. Security review of the crypto/TLS path; isolated live test bot and voice channel.
5. Voice gateway v8 state machine tests with a deterministic session model (like `GatewaySession`).
6. UDP/IP discovery/RTP tests with a local stub; live verification tracked separately.

### 6.16 Priority 3 acceptance criteria

- Each committed 0.10.0 feature has: proposed API implemented, builder/validation tests, event decoding tests, dispatch/worker tests where applicable, HTTP-stub tests for REST endpoints, Unicode boundary tests, docs in `docs/API.md`, and an example in `apps/hello` or `docs/`.
- Context menus: USER and MESSAGE commands register, sync, dispatch and resolve targets; names with spaces/mixed case work; limits enforced.
- Modern modals: all 0.10.0 controls build, validate, parse and dispatch; F-001 fallback preserved; file upload explicitly deferred.
- Follow-ups/deferred: ordering, failure, rate-limit, saturation, expiry and token-safety tests pass; delivery counters remain consistent.
- Webhooks: execute/manage/message endpoints work with and without a bot token (empty token only for `/webhooks/`); auth headers are omitted for webhook paths.
- Threads/forums: create/edit/archive/join/members/list/tags and thread events work; forum `REQUIRE_TAG` respected.
- Polls/reactions/application commands/Components V2: limits, JSON shapes, event decoding and error paths tested.
- Stretch features (guild/member/role management, scheduled events) are only merged if their tests and docs are complete; otherwise they move to 0.11.0 without blocking 0.10.0.
- Voice remains documented as blocked; no voice code is presented as working.

---

## 7. Priority 4 — Performance and reliability

### 7.1 Principles

- **Measure first.** Record a 0.9 baseline before changing hot paths; compare on the same machine with interleaved runs.
- **Use Blood's tools.** `blood bench` (public `bench_*` functions with `mut b: std.perf.Bencher -> u64`), `blood profile` (`--alloc`, `--heap-live`, `--lines`, `--callers`), `std.perf.now_ns()`, `heap_allocs()`, `heap_bytes()`, `buffer_copies()`, and `@budget(max_steps, max_heap_allocs, max_buffer_copies)`.
- **Deterministic where possible.** Prefer instruction/allocation/copy counts and virtual-clock simulations over wall-clock thresholds; keep wall-clock numbers as recorded baselines with generous tolerances.
- **No flaky CI gates.** PR CI runs benchmarks in report-only mode; release verification compares against the saved baseline and fails only on clear regressions (configurable tolerance, e.g. >10% instructions/allocations or >15% wall-clock on the same runner).
- **No new locks across HTTP; bounded queues/caches; no token leakage.**

### 7.2 Benchmark matrix

| Area | Metric | Method | Baseline / target | Gate |
| --- | --- | --- | --- | --- |
| Memory consumption | Heap bytes and allocations per operation; live heap at exit; RSS at startup and after load | `std.perf.heap_bytes()`/`heap_allocs()` in `bench_*`; `blood profile --alloc --heap-live`; OS RSS tooling for the built binary | Record 0.9 baseline; no unexplained growth >10% per operation; cache entries bounded (128 REST, 256 names, 64 pagers, 4096 dispatch entries) | Report-only on PR; release gate on >10% growth |
| Event dispatch throughput | Events/sec and ns/event for slash, button, select, modal, prefix, message events with 1, 10, 100 routes | `bench_dispatch_*` functions in `bench/`; `Client.dispatch_at` with a reusable `DispatchState`; `black_box` results | Record baseline; linear route scan expected; no allocations per dispatch beyond the reply | Release gate on >10% instructions/allocations |
| Concurrent interactions | Ack latency, queue saturation, delivery counters, duplicate acks for 1/10/100/1000 jobs | Worker stress tests with stub HTTP; `DeliveryMetrics` snapshots; bounded queues | No duplicate acks; saturation counted; no lock held across HTTP; counters exact | Deterministic test gate (must pass) |
| REST request handling | Requests/sec, p50/p95/p99 latency, cache hit ratio, 429 retry behavior, memory per retained `Rest` | Local stub HTTP server; `Rest.request`/`get_cached`/`checked`; rate book hit/miss; `blood bench` where possible | Record baseline; cache hit avoids HTTP; 429 respects deadlines; no unbounded growth | Release gate on >10% regression |
| Gateway recovery | Reconnect/backoff timing, resume success, heartbeat ack, close reason | Deterministic `GatewaySession` tests with virtual clock; `blood bench` for state transitions; live `--resume-check` tracked separately | Existing 0.9 behavior preserved; backoff 1→2→4→8→10 s; RESUME needs no IDENTIFY permit | Deterministic test gate; live verification separate |
| Cache efficiency | Get/put/prune cost, hit rate, eviction, memory per entry | `bench_cache_*` for `Cache` (128/256 caps, TTL, prune); `Rest.get_cached` hit/miss | Record baseline; prune reclaims expired entries; disabled cache stores nothing | Release gate on >10% regression |
| Startup performance | Process start to first dispatch/READY with stub gateway; binary size; dev/release build time | Timed harness around the built binary with a stub gateway; `blood build --dev`/`--release` timing; `blood profile` | Record baseline; no new startup dependencies; binary size within 10% | Report-only; release note |

### 7.3 Harness layout (proposed)

```
bench/
  dispatch_bench.blood     # bench_dispatch_slash_1, _10, _100, bench_dispatch_button, ...
  cache_bench.blood        # bench_cache_get, bench_cache_put, bench_cache_prune
  rest_bench.blood         # bench_rate_book_wait, bench_rate_book_observe, bench_json_parse, ...
  gateway_bench.blood      # bench_gateway_session_step, bench_backoff, ...
  startup_probe.blood      # optional stub-gateway startup harness
docs/PERFORMANCE.md        # methodology, machine, baseline numbers, how to reproduce
```

- `bench_*` functions must be public, take `mut b: std.perf.Bencher`, return `u64`, and have no `needs`/`fails`/`requires`/type params (Blood `blood bench` requirement).
- `blood bench --save 0.9-baseline` and `blood bench --compare 0.9-baseline` record/compare; `--json` for CI.
- `@budget` tests wrap hot paths (e.g., dispatch with no allocations, cache get/put, rate book wait) in private test wrappers.
- CI adds a `bench` job on ubuntu-latest (report-only, `--json` artifact); release verification runs on Windows and Linux and records results in `docs/PERFORMANCE.md`.

### 7.4 Reliability test additions

- Follow-up/edit/delete ordering and failure paths; callback failure skips follow-ups; queue saturation and expiry; rate-limit suppression; delivery counters exact.
- Modal collector expiry/sweep/cancel; replacement READY cancels; RESUMED keeps; multi-value collection.
- Webhook empty-token path; auth header omitted for `/webhooks/`; thread/with_components options; error statuses.
- Thread/forum pagination and tag validation; poll limits; reaction encoding; context-menu target resolution; application command option/choice/localization limits.
- Unicode boundaries for every new text field (char_count) and byte budgets preserved (uploads, URLs, `TextForm`, `truncate_chars`).
- Token safety: no interaction token or bot token in `Event`, error strings, logs or `RunReport`; `DeliveryMetrics` remains eight counters with no ids/tokens/paths.
- Bounded structures: queues, caches, dispatch entries, pagers, collectors; no unbounded growth under load.
- No new locks held across HTTP; no replay of non-idempotent actions.

### 7.5 Known limitations tracked separately

These are **not** 0.10.0 blockers unless they directly affect a new feature; they are recorded so the release notes stay honest.

| Limitation | Current status | 0.10.0 action |
| --- | --- | --- |
| CI platform coverage | `.github/workflows/ci.yml` runs on ubuntu-latest only (check, lint, native tests, builds, offline demo). No Windows CI, no install smoke test, no benchmarks. | Add Windows job (check/lint/tests/builds), install smoke test (Linux + Windows), benchmark job (report-only). |
| Linux 277-test record | 0.9 reviewed tree `3d391c6` passed 250 tests on Linux; F-001/F-002 (277 tests) verified on Windows only. Public probe failed at DNS on Linux. | Re-run full 277+ tests on Linux in 0.10.0 release verification; record in `docs/TESTING.md`. |
| TLS/crypto | `pkg/tls` and Blood crypto/TLS are unaudited. | Keep warning; no new crypto dependencies; voice blocked; live tests use isolated dev apps only. |
| Live verification | 0.9 production recovery passed at `a5824e4`; close handshake unverified; multi-sharding, live worker rate limits, Studio live modes, moderation unverified. | Keep existing records; add a separate live verification checklist for new features (context menus, modals, follow-ups, webhooks, threads, polls, reactions) using an isolated test bot; do not claim unverified features. |
| Windows runtime | Earlier Windows x64 builds required VC++ Redistributable (`VCRUNTIME140.dll`). | Verify runtime dependencies when packaging; document in release notes. |
| Package installation | Broken for independent projects (Section 4). | Fix in 0.10.0; add CI install smoke test. |
| WebSocket test double | `pkg/http` has no WebSocket test double; Gateway loop tested through worker functions/`GatewaySession`. | Keep deterministic tests; no new fake socket dependency. |
| Multi-shard launcher | Process-local coordination; live multi-sharding unverified. | Out of 0.10.0 scope; document. |
| Studio live modes | Only offline Studio modes verified. | Out of 0.10.0 scope (no standalone Studio). |
| Benchmark flakiness | No SDK benchmarks yet. | Use instruction/allocation counts and report-only PR runs; release gates with tolerance. |

### 7.6 Priority 4 acceptance criteria

- `bench/` harness runs with `blood bench` and records a 0.9 baseline and a 0.10.0 result in `docs/PERFORMANCE.md` (machine, compiler version, command, numbers).
- `@budget` tests exist for at least dispatch, cache get/put/prune and rate book wait; they pass.
- No unexplained regression >10% in instructions/allocations/copies or >15% wall-clock on the same machine; any regression is explained in the release notes.
- Worker stress tests prove no duplicate acks, exact delivery counters, bounded queues and no lock across HTTP.
- CI runs benchmarks in report-only mode; release verification runs the comparison.
- Known limitations table is updated; no claim of live verification without a recorded run.

---

## 8. Implementation milestones

Estimates assume one maintainer familiar with the codebase, no live Discord dependency for core work, and the existing 277 tests as a regression gate. Live verification is scheduled separately.

| Milestone | Scope | Deliverables | Exit criteria | Estimate |
| --- | --- | --- | --- | --- |
| **M0 — Baseline & branch** | Freeze 0.9 baseline; create working branch after approval; record 277 tests and benchmark baseline. | Branch, baseline notes, `bench/` skeleton, install smoke test failing first. | Baseline commands pass; install smoke test reproduces the current failure. | 0.5 day |
| **M1 - Packaging (P1)** | Split library/CLI wrapper; `http` source `.Blood`; update workspace archive to official `.Blood` packages (`members: ["apps/*"]` + grants); grants/docs; minimal bot template; CI install smoke test (Linux + Windows). | `apps/bdiscord` library manifest, `apps/bdiscord-cli` wrapper, updated `workspace.blood`/`apps/hello/package.blood`, README/docs, CI jobs. | Fresh `blood new` + `blood pkg add` + `blood pkg lock` + `blood check` + `blood build` + run (exit 2 without token) passes on Windows and Linux; 277 tests pass with official `.Blood` packages; CLI builds and `--version` works. | 2-3 days |
| **M2 — DX foundation (P2)** | `ClientConfig`/intents; `Reply` helpers + worker follow-up/edit/delete; `MessageBuilder`; `Event` typed accessors/constants; `SlashBuilder` completeness; global register/sync; `ApiError` helpers; `CommandModule` additions. | Code, tests, `docs/API.md` updates, before/after examples. | New tests pass; 277 existing tests pass; check/lint/builds pass; no breaking changes. | 4–5 days |
| **M3 — Interactions & components (P3-A)** | Context menus; modern modals (select/radio/checkbox/colour); modal collectors; advanced Components V2; `RowBuilder`/`EmbedBuilder` additions. | Code, tests, docs, example updates. | Builder/validation/event/dispatch tests pass; F-001 fallback preserved; 277+ tests pass. | 4–5 days |
| **M4 — Discord resources (P3-A)** | Webhooks; threads/forums; polls; reactions; application command completeness (if not fully in M2); stretch: selected guild/member/role management and scheduled events. | Code, tests, docs, examples. | REST stub tests, model/event tests, Unicode tests; stretch features only if complete. | 4–5 days |
| **M5 — Performance & reliability (P4)** | Benchmarks, baselines, `@budget` tests, worker stress tests, CI bench job, known-limitations update. | `bench/`, `docs/PERFORMANCE.md`, CI updates, stress tests. | Benchmarks recorded; no unexplained regression; stress tests pass. | 2–3 days |
| **M6 — Docs & release candidate** | API reference, migration notes, changelog, release notes, README, package docs, release artifacts, SHA-256 checksums, Windows/Linux verification, live verification checklist. | Release candidate package + docs. | Check/lint/tests/builds pass; install smoke test passes; docs match implementation; candidate presented for approval. | 2 days |

**Total:** approximately 18–23 working days (3.5–4.5 weeks) for the committed scope; stretch features may add 3–5 days or move to 0.11.0. No commits, pushes, tags or publication until the roadmap is approved; after approval, work proceeds on a dedicated branch with small commits and the 277-test gate.

---

## 9. Acceptance criteria

### 9.1 Global release gates

1. **Existing tests:** all 277 native tests from `c0ced283` pass unchanged (no deletions, no weakened assertions). Any test file move (e.g., CLI wrapper) preserves the same test count and coverage.
2. **New tests:** every new public function/type has at least one native test; target ≥100 new tests across packaging, DX, capabilities and benchmarks.
3. **Compiler:** `blood check apps/bdiscord apps/hello` (and `apps/bdiscord-cli`) passes.
4. **Lint:** `blood lint` reports zero findings.
5. **Native tests:** `blood test --engine native apps/bdiscord apps/hello` (and CLI package) passes with zero failed/skipped/refused.
6. **Builds:** `blood build --dev apps/bdiscord-cli -o bdiscord` and `blood build --dev apps/hello -o showcase` pass; release builds are checked during release verification.
7. **Install smoke test:** fresh `blood new` project + `blood pkg add` from the release tag + `blood pkg lock` + `blood check` + `blood build` + run without token (exit 2) passes on Windows x86-64 and Linux x86-64.
8. **Blood-only:** all SDK and test code is Blood; no new external runtime dependencies; no standalone Studio application; no unrelated refactoring.
9. **Documentation:** `docs/API.md`, `README.md`, `apps/bdiscord/README.md`, `CHANGELOG.md`, release notes and migration notes match the implementation; no API is documented as working before it exists.
10. **Unicode/byte budgets:** every new Discord text limit uses `std.text.char_count`; intentional byte budgets (uploads, URLs, `TextForm`, `truncate_chars`) remain bytes; tests cover multibyte boundaries.
11. **Interaction safety:** invalid replies get one safe ephemeral fallback and consume no cooldown; tokens never enter `Event`, errors, logs or `RunReport`; follow-ups/edits use the worker book; no lock across HTTP.
12. **Backward compatibility:** existing 0.9 applications compile and behave the same; additive fields have defaults; no breaking signature changes (or documented migration).
13. **Performance:** benchmarks recorded; no unexplained regression beyond the agreed tolerance; `@budget` tests pass.
14. **Live verification:** tracked separately; release notes state exactly what was verified live and what remains unverified; known limitations table updated.
15. **Release artifacts:** source archive, Windows x64 package, Linux x64 package, `SHA256SUMS`, changelog, release notes, API docs, migration notes; no binaries/credentials/local stores in the source archive.

### 9.2 Per-feature acceptance criteria

| Feature | Tests required | Docs/example | Live verification |
| --- | --- | --- | --- |
| Package install | Fresh install smoke test (Linux + Windows); CLI wrapper build/version; workspace regression | README + package README + minimal bot | Not required for offline install; optional live `/ping` |
| ClientConfig/Intents | Config validation, defaults, intent bits, `Client.new` | API.md + example | Not required |
| SlashBuilder completeness | Every option type, choices, min length, localization, contexts, integration types, NSFW, limits, Unicode | API.md + example | Optional isolated guild registration |
| Context menus | Builder, schema, event decoding, dispatch, sync, module, Unicode names | API.md + example | Isolated guild USER/MESSAGE command |
| Modern modals | Each control, limits, parsing, validation, F-001 fallback | API.md + example | Isolated guild modal |
| Follow-ups/deferred | Ordering, failure, rate limit, saturation, expiry, counters, token safety | API.md + example | Isolated guild deferred + follow-up |
| Modal collectors | Match/expiry/limit/cancel/sweep/READY/RESUMED | API.md + example | Optional |
| Webhooks | Execute/manage/message endpoints, empty token, auth omission, options, errors | API.md + example | Isolated test webhook |
| Threads/forums | Create/edit/archive/join/members/list/tags/events, limits | API.md + example | Isolated test channel/forum |
| Polls | Builder limits, JSON, send, parse, end, voters, events | API.md + example | Isolated test channel |
| Reactions | Endpoints, encoding, events, limits | API.md + example | Isolated test message |
| Components V2 advanced | 40 components, 4000 aggregate chars, spoiler, action row, section accessories | API.md + example | Optional |
| Guild/member/role (stretch) | Endpoints, validation, hierarchy, audit reason, pagination | API.md + example | Isolated test guild only |
| Scheduled events (stretch) | Builder per entity type, CRUD, users, status, events | API.md + example | Isolated test guild only |
| Benchmarks | `blood bench` runs, baseline saved, `@budget` tests, stress tests | `docs/PERFORMANCE.md` | Not applicable |

---

## 10. Risks and mitigations

| Risk | Likelihood | Impact | Mitigation |
| --- | --- | --- | --- |
| Package split breaks workspace builds/tests | Medium | High | Keep CLI logic/tests in the library; move only `main()` to the wrapper; run full check/lint/test/builds after M1; keep fallback plan (single package + separate library) documented. |
| Workspace archive vs official `.Blood` packages | High | High | Verified in a temp workspace: `members: ["apps/*"]` + grants + `http` source `.Blood` passes check and 277/277 tests; update `workspace.blood`/`apps/hello/package.blood` in M1; keep the vendored snapshot only as a separate full-source archive if wanted. |
| `blood pkg add` still fails due to another manifest detail | Medium | High | Test the actual Git tag install in CI on Linux + Windows; use `--dry-run` output; keep `package.lock`; verify with a fresh temp project before release. |
| Scope creep (management/scheduled events/voice) | High | Medium | Committed 0.10.0 scope is explicit; stretch features only if complete; voice blocked; 0.11.0 list documented. |
| Follow-up worker complexity (ordering, rate limits, failures) | Medium | High | Extend `Delivery` with explicit fields; offline HTTP-stub tests for every path; no replay of non-idempotent POSTs; counters exact; token never leaves worker. |
| Modal parsing/validation regressions (F-001) | Medium | High | Keep existing F-001 tests; add malformed modal cases for every new control; validate before cooldown; one safe fallback. |
| Unicode/byte-budget mistakes in new text fields | Medium | Medium | Use `std.text.char_count` for Discord text limits; keep byte budgets explicit; add multibyte tests per field. |
| API surface growth / inconsistency | Medium | Medium | Additive APIs only; follow existing builder/`Result` patterns; document every public item; no new namespaces; review before merge. |
| Performance benchmark flakiness | Medium | Low | Prefer instruction/allocation/copy counts; report-only PR runs; release gates with tolerance; record machine/compiler. |
| Live verification gaps | High | Medium | Track separately; use isolated test bot; never claim unverified features; release notes list verified/unverified. |
| CI platform gaps (Windows, Linux DNS) | Medium | Medium | Add Windows CI job; re-run Linux 277+ tests; record DNS limitation; do not block release on external network. |
| TLS/crypto unaudited | Known | High | Keep warning; no new crypto dependencies; voice blocked; isolated dev apps only. |
| Token leakage in new APIs (webhooks/follow-ups) | Low | High | Tokens stay in worker/`Webhook` struct; never in `Event`/errors/logs/`RunReport`; tests assert redaction; docs warn. |
| Blood compiler quirks (ownership, closures, capabilities) | Medium | Medium | Prototype risky APIs first (follow-ups, modal parsing, webhooks); use existing patterns; keep `blood check`/`lint` green; no closures capturing locals. |
| Release candidate rejected due to missing feature | Medium | Medium | Present roadmap for approval before implementation; milestones with exit criteria; stretch features clearly separated. |

---

## 11. Proposed v1.0.0 roadmap

### 11.1 v0.10.0 — Developer Experience & API Expansion (this proposal)

Packaging, DX foundation, context menus, modern modals (no file upload), follow-ups/deferred, modal collectors, webhooks (execute/manage), threads/forums (core), polls, reactions, application command completeness, advanced Components V2, benchmarks. Stretch: selected guild/member/role management and scheduled events.

### 11.2 v0.11.0 — Management, Events & HTTP Interactions

- Guild/member management (full selected set: member edit/kick/ban/unban/bans, roles, channels, invites, audit reasons).
- Role management (CRUD, positions, hierarchy checks).
- Scheduled events (full CRUD, users, status transitions, recurrence rule builder with Discord's restrictions).
- File upload modal component (resolved attachments, upload integration).
- Outgoing webhook events / HTTP interactions endpoint: Ed25519 signature verification (`X-Signature-Ed25519`, `X-Signature-Timestamp`), PING acknowledgment, event dispatch, HTTP server integration with `pkg/http`; tests with signed fixtures.
- Command permissions (Bearer token/OAuth2 client-credentials support; per-user/role/channel overwrites).
- Webhook files and multipart webhook execution.
- Reaction collectors.
- Full guild settings: welcome screen, widgets, vanity URL, templates, auto-moderation, emojis/stickers, invites, soundboard, stage instances.
- Localization management and more models/events (presence, voice states, invites, integrations, entitlements).
- Message forwards, stickers, shared client theme, more message flags.
- Performance follow-up: re-run benchmarks, optimize any hot paths found in 0.10.0.

### 11.3 v0.12.0 — Platform & Scale

- Sharding supervisor / multi-process coordination (if Blood runtime supports it; otherwise documented process-local limits). **Status:** process-local coordination and documented limits remain; no multi-process supervisor was added.
- HTTP interactions server mode (stateless deployment) and webhook events. **Status:** deferred; HTTP interaction signature verification remains a separate security-sensitive feasibility milestone.
- Metrics/tracing export (structured, redacted) and optional durable state adapters (no external runtime dependency by default). **Status:** structured, identifier-free `RunReport.diagnostics_json()` added; durable state adapters deferred.
- Plugin/extension loading only if Blood supports it; otherwise keep compile-time modules. **Status:** compile-time modules retained.
- Voice feasibility: only if Blood gains Opus/MLS/DAVE/XChaCha20-Poly1305 or an optional FFI voice module is approved; otherwise remain blocked and documented. **Status:** remains blocked and documented; not claimed as supported.
- Performance hardening: memory/throughput targets, startup optimization, release build tuning (`--lto`, `--opt`, PGO where useful). **Status:** audit parse optimization and lazy Event snapshots completed; benchmarks re-run on Blood 0.0.24; startup measured; no PGO/LTO tuning added.
- **Delivered in 0.12.0 beyond the original 11.3 list:** Blood 0.0.24 migration, injectable Gateway transport, AutoModeration, advanced guild settings, stage instances/soundboard, application expressions, entitlements/SKUs/subscriptions, File Upload modal components, message forwards/stickers/themes, and remaining message/channel API coverage.

### 11.4 v1.0.0 — Stable SDK

**v1.0.0 criteria:**

- Stable public API with semantic versioning and a documented deprecation policy.
- Core Discord bot surface covered: commands (slash + context menus + autocomplete + localization/contexts), components (legacy + Components V2 + modern modals), responses (defer/follow-up/edit/delete/update), collectors, webhooks, threads/forums, guild/member/role management, reactions, polls, scheduled events, application command management.
- All SDK and tests in Blood; no external runtime dependencies; no standalone Studio.
- Cross-platform CI (Linux + Windows) with check, lint, native tests, builds, install smoke test and benchmark report.
- Live verification matrix with recorded results for core features; known limitations documented (TLS unaudited, close handshake, multi-sharding, etc.).
- Performance baselines and regression gates documented in `docs/PERFORMANCE.md`.
- Documentation: API reference, guides, migration notes, examples, release notes, changelog, security notes.
- Release artifacts: source archive, Windows/Linux packages, SHA-256 checksums, verified runtime dependencies.
- Voice either supported (if runtime/ecosystem allows) or explicitly documented as out of scope.

**v1.0.0 non-goals:** full Discord API parity (OAuth2 user flows, monetization, activities, RPC, social SDK, auto-moderation, etc.), standalone Studio, external runtime dependencies.

**Indicative timeline:** 0.10.0 weeks 1–4; 0.11.0 weeks 5–8; 0.12.0 weeks 9–12; v1.0.0 week 13+, subject to approval, live verification and scope changes.

---

## 12. Open questions for approval

1. **Release naming:** should the next tag be `v0.10.0-preview` (consistent with `v0.9.0-preview`) or `v0.10.0`?
2. **Package layout:** approve the library (`apps/bdiscord`, no `entry`/`ffi`, `http` source `.Blood`) + CLI wrapper (`apps/bdiscord-cli`) split? Fallback: single package with a separate library package.
3. **0.10.0 scope:** confirm the committed scope (P1, P2, P3-A) and whether selected guild/member/role management and scheduled events are 0.10.0 stretch or 0.11.0.
4. **Benchmark gates:** report-only on PRs with release gates (recommended), or hard thresholds in every CI run?
5. **Live verification:** approve a separate live verification pass for new features with an isolated test bot (context menus, modals, follow-ups, webhooks, threads, polls, reactions)? Who provides credentials/time?
6. **Compatibility:** confirm additive-only public API for 0.10.0 (recommended) and no breaking changes to 0.9 applications.
7. **Roadmap location:** keep `V0.10.0-ROADMAP.md` at the repository root, or move it to `docs/ROADMAP.md` after approval?
8. **Approval to implement:** after approval, proceed on a dedicated branch with the milestone gates in Section 8; no commits/pushes/tags/publication until the release candidate is approved.

---

## Appendix A — Baseline verification record and known limitations

**Baseline:** `v0.9.0-preview`, commit `c0ced2836e74793aa77954c91db1d0f523afe70a`, tag `v0.9.0-preview`.

| Item | Record |
| --- | --- |
| Native tests | 277/277 passed on Windows x86-64 after F-001/F-002; 250/250 on Linux x86-64 at reviewed tree `3d391c6` |
| Check | `ok: check` |
| Lint | `ok: 0 lint findings` |
| Builds | `bdiscord.exe` 5,052,416 B; `showcase.exe` 4,367,360 B (Windows x86-64) |
| CLI | `bdiscord --version` → `bdiscord 0.9.0`; eight local slash dry-runs JSON; network-capable names refused; missing credentials exit 2 |
| Offline examples | Seven demo/schema outputs parsed as JSON; shard plans `4 2 2`, `4 2 4`, `2 1 1` |
| Public probe | HTTP 200 on Windows; DNS failure on Linux |
| Live recovery | Production loop at `a5824e4`: READY, RESUMED, 2 recovery acks, close requested, exit 0; close handshake unverified |
| Live 0.8 | 16 PASS, 0 FAIL, 1 UNVERIFIED (close handshake); workshop 12 PASS |
| Unverified live | Multi-sharding, live worker rate limits, Studio live modes, moderation, uploads, `--sync`, `--auto-shards` |
| Package install | Broken for independent projects (Section 4); fix proposed for 0.10.0 |

**Known limitations to keep in release notes:** TLS/crypto unaudited; WebSocket close handshake unverified; no live credentials in tests; `pkg/http` has no WebSocket test double; automatic launcher is process-local; `Rest.sync_epoch` requires caller-supplied epoch; collectors release data on sweep but keep entries; Studio live modes pending; Windows runtime may need VC++ Redistributable; CI is Ubuntu-only today.

---

## Appendix B — Blood 0.0.22 constraints cheat sheet (for API design)

| Topic | Constraint / idiom |
| --- | --- |
| Imports | No imports; only `@prelude` items are bare; use full paths (`std.*`, `bdiscord.*`). |
| Ownership | Parameters borrow; `let` is mutable by default; pass `mut`/`move` at call sites; `Vec.get` clones, prefer `view_of()`/`get_view`. |
| Closures | No closures capturing local variables; handlers/guards/observers are named functions (`fn(Event) -> Reply`, `fn(Event) -> bool`, `fn(Event) -> str`). |
| Async | No async/await; handlers are synchronous; long work uses deferred replies and worker queues. |
| Errors | `Result<T, E>` / `fails`; `?`/`??`; no exceptions. |
| Effects | `needs { ... }` declares services; `provide { ... }` at root main/test; external packages need `caps`/`grants`. |
| Strings | `str` (UTF-8) and `std.bytes.Bytes`; no `String`/substring; `std.text.char_count` for Discord character limits; byte budgets explicit. |
| Collections | `Vec`, `Map`, `Set`; no `Map.iter()`/`Vec.iter()`; use `for_each`, `view_of()`, index loops. |
| Packages | `package.blood`, `workspace.blood`; `blood pkg add` (official short name, `github:owner/repo@ref`, Git URL, local path); `package.lock` pins commit/hash; no central registry. |
| Testing | `test "name" { ... }`; `blood test --engine native`; `blood bench` for `bench_*`; `@budget` for allocation/copy/step limits. |
| Tooling | `blood check`, `blood lint`, `blood build --dev`, `blood profile`, `blood bench`, `blood map`, `blood show`. |
| Traps | Checked integer overflow; bounds checks; no tail calls; `Map`/`Set` unseeded can be slowed by hostile keys (`std.SecureMap`); `region`/`recur` are keywords. |

---

## Appendix C — Research sources (accessed 2026-12-27)

**Discord Blood source (published baseline):**

- `apps/bdiscord/*.blood` (api, builders, cache, client, cluster, delivery, discord, forms, gateway, interactions, limits, listeners, main, messages, models, modules, permissions, purge, ratelimit, schedule, session, stream, sync, views, worker_limits, workers)
- `docs/API.md`, `docs/ARCHITECTURE.md`, `docs/TESTING.md`, `docs/WORKSHOP.md`, `docs/STUDIO.md`, `docs/index.md`, `docs/MIGRATION.md`, `CHANGELOG.md`, `README.md`, `apps/bdiscord/README.md`, `apps/hello/*.blood`
- `workspace.blood`, `apps/bdiscord/package.blood`, `apps/hello/package.blood`

**Blood 0.0.22:**

- `blood --version`, `blood --help`, `blood pkg -h`, `blood build -h`, `blood bench -h`, `blood guide` (`overview`, `packages`, `language`, `ownership`, `effects`, `concurrency`, `testing`, `perf`, `traps`)
- Bundled `std/` and `pkg/` sources in the workspace archive

**Discord official documentation:**

- https://docs.discord.com/developers/interactions/receiving-and-responding.md
- https://docs.discord.com/developers/interactions/application-commands.md
- https://docs.discord.com/developers/components/overview.md
- https://docs.discord.com/developers/components/reference.md
- https://docs.discord.com/developers/components/using-modal-components.md
- https://docs.discord.com/developers/resources/message.md
- https://docs.discord.com/developers/resources/webhook.md
- https://docs.discord.com/developers/resources/poll.md
- https://docs.discord.com/developers/resources/guild-scheduled-event.md
- https://docs.discord.com/developers/topics/threads.md
- https://docs.discord.com/developers/topics/voice-connections.md
- https://docs.discord.com/developers/events/webhook-events.md
- https://docs.discord.com/llms.txt

**discord.js:**

- https://discord.js.org/docs/packages/discord.js/main
- https://discord.js.org/docs/packages/builders/main/ModalBuilder:Class
- https://discord.js.org/docs/packages/discord.js/main/LabelBuilder:Class
- https://discordjs.guide/legacy/popular-topics/collectors
- https://discordjs.guide/legacy/popular-topics/webhooks
- https://discordjs.guide/legacy/popular-topics/display-components

**discord.py:**

- https://discordpy.readthedocs.io/en/stable/
- https://discordpy.readthedocs.io/en/stable/interactions/api.html
- https://discordpy.readthedocs.io/en/stable/ext/commands/index.html
- https://discordpy.readthedocs.io/en/stable/whats_new.html (2.7.x: DAVE support, XChaCha20-Poly1305)

---

## Appendix D — Proposed file/module layout for 0.10.0

| File / directory | Change |
| --- | --- |
| `workspace.blood` | Members `["apps/*"]` (no vendored `std`/`pkg` members) plus `http -> schedule/tls/tls.io` grants; `package.lock` pins the official `.Blood` packages. |
| `apps/hello/package.blood` | `http` source `.Blood`; dep `bdiscord`; `ffi: Ffi {}` for its own `std.os.Libc`/args use. |
| `apps/bdiscord/package.blood` | Library manifest: no `entry`, no `ffi`; `http` source `.Blood`; version `0.10.0`. |
| `apps/bdiscord/main.blood` | Keep CLI logic (`parse_args`, `exec_words`, `VERSION_TRIPLE`, `channel_type_word`, `showcase_embed_payload`); move `main()` wrapper to CLI package. |
| `apps/bdiscord-cli/package.blood`, `main.blood` | New binary package: `entry: "bdiscord_cli.main"`, `ffi: Ffi {}`, dep `bdiscord`; provides `std.os.Libc` + standard services; calls `bdiscord.exec_words`. |
| `apps/bdiscord/config.blood` (new) | `ClientConfig`, `INTENT_*`, `Client.new`, `ClientConfig.validate`. |
| `apps/bdiscord/replies.blood` (new) or `client.blood` | `Followup`, `Reply` helpers, `MessageBuilder`, `AllowedMentions`, `FileUpload`. |
| `apps/bdiscord/context_menu.blood` (new) or `builders.blood` | `ContextMenuBuilder`, `Client.context_menu`, `CommandModule.context_menu`. |
| `apps/bdiscord/webhooks.blood` (new) | `Webhook`, `WebhookOptions`, `Rest` webhook management. |
| `apps/bdiscord/threads.blood` (new) | `Thread`, `ForumTag`, `Channel.start_thread*`, `Thread.*`, `Channel.active_threads`/`archived_threads`. |
| `apps/bdiscord/polls.blood` (new) | `PollBuilder`, `PollAnswer`, `Poll`, `Rest.end_poll`, `Rest.poll_voters`. |
| `apps/bdiscord/reactions.blood` (new) or `api.blood` | Reaction REST helpers, `Reaction` model. |
| `apps/bdiscord/management.blood` (new, stretch/0.11) | Guild/member/role management helpers. |
| `apps/bdiscord/scheduled_events.blood` (new, stretch/0.11) | `ScheduledEvent`, `EventBuilder`, `Guild.*_event*`. |
| `apps/bdiscord/builders.blood` | Extended `SlashBuilder`, `RowBuilder`, `EmbedBuilder`, `ModalBuilder`, `PanelBuilder`, `SelectOption`. |
| `apps/bdiscord/client.blood` | `Event` additions, `KIND_*`/`EVENT_*`, `values_for`, typed accessors, context-menu decoding. |
| `apps/bdiscord/modules.blood` | `CommandModule.context_menu`, `CommandModule.on_failure`, modal validation updates. |
| `apps/bdiscord/workers.blood` | Follow-up/edit/delete delivery plan, worker tests. |
| `apps/bdiscord/sync.blood` | Sync all command types. |
| `apps/bdiscord/stream.blood` | Modal collectors, typed event population. |
| `apps/bdiscord/*_tests.blood` | New tests per feature; existing 277 tests preserved. |
| `bench/*.blood` | `bench_*` functions for dispatch, cache, REST/rate book, Gateway session. |
| `docs/PERFORMANCE.md` (new) | Benchmark methodology, baseline, results, reproduction commands. |
| `docs/API.md`, `README.md`, `apps/bdiscord/README.md`, `CHANGELOG.md`, `docs/release-notes-0.10.0.md` | Updated documentation and release notes. |
| `.github/workflows/ci.yml` | Windows job, install smoke test, benchmark report-only job. |

---

## Appendix E — Glossary

| Term | Meaning |
| --- | --- |
| Components V2 | Discord's component-driven message system enabled by flag `1 << 15` (32768); content/embeds/poll/stickers are disabled; up to 40 components and 4000 text characters. |
| DAVE | Discord Audio/Video End-to-End Encryption protocol (MLS-based); required for calls starting 2026-03-01. |
| MLS | Messaging Layer Security (RFC 9420), used by DAVE for group key agreement. |
| Opus | Audio codec used by Discord voice (48 kHz stereo). |
| Interaction token | Short-lived token (15 minutes) used to respond to an interaction; initial response within 3 seconds. |
| Follow-up | A message sent after an interaction response via the interaction webhook. |
| Deferred response | Interaction callback type 5 (deferred message) or 6 (deferred update) that acknowledges and allows a later edit. |
| `Reply` | Discord Blood's handler return type: callback kind, JSON data, optional channel/pager, and (proposed) follow-up/edit/delete plan. |
| `CommandModule` | Named set of routes, guards, cooldowns and reminders mounted atomically on a `Client`. |
| `DispatchState` | Per-run dispatch state holding cooldowns and pager panels. |
| `RateBook` | Per-client observed rate-limit deadlines (route, bucket, global). |
| `WorkerLimits` | Per-run shared cooldown book for the two Gateway HTTP workers. |
| `DeliveryMetrics` | Eight bounded counters on `RunReport.delivery` (acks/deliveries succeeded/failed, rate-limited, queue saturated, expired jobs, duplicate interactions). |
| `RunReport` | Structured Gateway run outcome (ok, fatal, invalid, fatal_code, transcript, completion, close, established, delivery, metrics). |
| `blood pkg add` | Blood 0.0.22 dependency command; supports official short names, `github:owner/repo@ref`, Git URLs and local paths; writes `package.lock`. |
| `@budget` | Blood annotation limiting steps/heap allocations/buffer copies in a function/test. |

---

*End of proposal. Awaiting approval before any implementation, commit, push, tag or publication.*
