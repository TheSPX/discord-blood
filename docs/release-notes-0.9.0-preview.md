# Discord Blood v0.9.0-preview — Framework Evolution

Discord Blood is a Discord SDK and bot CLI written entirely in Blood. Version 0.9.0-preview adds
the application-facing pieces needed for interactive sessions: owner-bound pagers, typed modal
forms, atomic module replacement with owned reminders, shared worker rate limits, structured
delivery counters, interaction scope filtering, cache expiry pruning and a production Gateway
recovery diagnostic. All SDK code and every regression test remain Blood; there is no new runtime
dependency.

## Highlights

- **Interactive pagination and view lifecycle** — `Pager` (`apps/bdiscord/views.blood`) renders
  2–12 text pages (titles up to 200 Unicode characters, pages up to 2,000 Unicode characters, lifetime up to
  900,000 ms) with Previous, Next and Close controls using the reserved `db:p:` prefix. Controls
  encode an absolute page destination, so repeated clicks on the same rendered button are
  idempotent. Every click must match the opener's actor, guild, channel, original interaction ID
  and source message ID. Panels live in `DispatchState` (at most 64, expired slots recycled),
  are pruned by `DispatchState.prune_views` / `StreamState.sweep`, outlive module removal and
  `RESUMED`, and are lost on a replacement `READY`, shutdown or restart. Pager clicks are handled
  by the SDK before module routes, permissions, cooldowns and observers; no observer or component
  route receives them. A closed or expired panel answers privately and retains no page data.
- **Typed modal forms and argument validation** — `TextForm.new` declares up to five required
  fields (`field(key, label, max_bytes, paragraph)`, 1–4,000 bytes each), produces the modal with
  `open()` and validates submissions with `accepts(e)`. `Event.required_text`, `Event.uint` and
  `Event.boolean` read one named field and reject missing, duplicate, malformed or out-of-range
  values. Field input limits are UTF-8 byte budgets enforced by the server; these helpers validate the
  normalized payload shape and do not replace actor, permission or one-use session checks.
- **Module replacement and reminder ownership** — `CommandModule.remind(reminder)` attaches an
  in-memory reminder to a module and sets `Reminder.owner`; leave the owner at its default when
  constructing the reminder. `Client.replace_module(module)` stages the module's routes and
  reminders together, preserving the original module on a collision. `Client.unmount(name)`
  removes the module's routes and its configured reminders. Changes apply before a run and do not
  retract already queued deliveries or hot-swap running code.
- **Shared worker rate-limit coordination** — the two Gateway HTTP workers in one run share
  observed cooldowns through `WorkerLimits` (`apps/bdiscord/worker_limits.blood`). Interaction
  callback routes and bot endpoints use separate books. The mutex covers only lookup and
  observation, never HTTP; a known wait returns a local 429 immediately so delivery can be
  skipped, and non-idempotent actions are never replayed. Independent shards, separate processes
  and retained `Rest` clients do not share these books.
- **Eight structured delivery counters** — `RunReport.delivery` (`DeliveryMetrics` in
  `apps/bdiscord/delivery.blood`) contains exactly eight `u64` counters:
  `acknowledgements_succeeded`, `acknowledgements_failed`, `deliveries_succeeded`,
  `deliveries_failed`, `rate_limited`, `queue_saturated`, `expired_jobs` and
  `duplicate_interactions`. They hold no interaction ids, tokens, request bodies or paths, never
  hold a lock across HTTP, and are preserved through `merge_worker_failure`. Each outcome is
  counted once; `rate_limited` counts local suppression only, while an HTTP 429 on a callback or delivery counts as
  a failed acknowledgement or delivery.
- **Public `slash_answer` compatibility and offline slash dry runs** — `slash_answer(token, call)`
  is restored as a public standalone wrapper with its 0.8.0 signature, `needs { std.sys.Env,
  http.Client, std.sys.Clock }`, and its own fresh worker book. Gateway workers keep the shared
  per-run book through the private worker-aware entry. `local_command(name)` is a strict,
  case-sensitive allowlist of the eight local built-ins (`ping`, `help`, `echo`, `embed`,
  `whoami`, `server`, `category`, `button`). `slash_dry_run(token, call)` refuses every other
  name before calling `slash_answer`; network-capable built-ins (`channel`, `role`, `member`,
  `user`, `thread`, `purge`) and unknown names return an error with no HTTP call. The CLI
  `slash` command uses `slash_dry_run` (the global CLI token check still requires
  `DISCORD_BOT_TOKEN` to be set; a placeholder is sufficient for local dry runs).
- **Interaction scope filtering** — `Client.interaction_scope = .Some(InteractionScope {guild,
  channel})` drops inbound interactions outside the configured guild and channel before
  ingestion and dispatch. Both ids must be valid; an invalid configured scope fails closed.
  Other event types, message sends and command registration are unaffected.
- **Cache expiration improvements** — `Cache.put` saturates expiry arithmetic at `std.u64.MAX`
  instead of overflowing. `Cache.prune(now_ms)` and `Rest.prune_cache(now_ms)` reclaim expired
  snapshots using the caller's monotonic millisecond clock, and cached reads prune before
  lookup. Disabled caches still store nothing.
- **Production Gateway recovery diagnostics** — `GatewayMetrics` records `connections`, `ready`,
  `acks`, `resume_sent`, `resumed`, `interrupted`, `recovered` and `recovery_acks` without tokens,
  user ids or session ids. `Client.probe_resume` enables the one-shot diagnostic in the shipped
  `listen_loop`, and `RunReport.resume_verified()` requires a completed established run with a
  requested normal close, an intentional interruption, a `RESUMED` dispatch on the recovered
  connection (not a replacement `READY`) and at least one post-recovery heartbeat
  acknowledgement. `--resume-check` runs this diagnostic with an isolated test bot for up to
  180 seconds; exit 2 means missing credentials, 1 means recovery was not proven, and 0 means all
  criteria passed.

## Reliability fixes

Queue-full edits now contribute to delivery outcomes. Late responses that reveal a bucket respect any remaining direct cooldown. Deferred expiry checks avoid adding a grace period to an already large timestamp.

### Audit fixes F-001 and F-002

- **F-001 — raw modal replies:** a type 9 callback returned by a custom handler is structurally validated (custom id, title, 1–5 components, supported label/control shapes and choices) before a cooldown slot is committed. A malformed modal gets one private fallback and leaves the next attempt available. Valid builder forms, deferrals and update clearing keep working.
- **F-002 — Unicode limits:** Discord text limits count Unicode characters, not UTF-8 bytes. `Card.button`, `Card.select`, `Card.build`, `modal()`, `RowBuilder`, `ModalBuilder`, `PanelBuilder`, `EmbedBuilder` (including the 6,000-character aggregate), `SlashBuilder`, autocomplete choices, component route keys, command descriptions, message text, reminders and pagers now use `std.text.char_count`. Intentional byte budgets remain bytes: `TextForm` / `Event.required_text` input, upload filenames, URLs and `truncate_chars`.
- 17 new Unicode regression tests cover modal and builder boundaries, interaction dispatch, the embed aggregate and byte-budget preservation.

## Verification

Blood 0.0.22 passed check, lint, 250 native tests and both development builds on Linux and Windows x86-64 at `3d391c6`. Seven JSON modes, three shard plans and 25 CLI cases passed on both platforms. The public probe returned HTTP 200 on Windows and stopped at DNS resolution on Linux. The earlier Windows run at `5f4f94e` covered 245 tests.

After the F-001 and F-002 fixes, Windows x86-64 passed check, zero lint findings, **277/277 native tests** and both development builds. The Linux record remains the reviewed tree at `3d391c6`.

On Windows, `a5824e4` recovered a live session in the production Gateway loop. The diagnostic saw one READY, one RESUMED and two heartbeat acknowledgements after recovery. A normal close was requested. Peer confirmation remains unknown.

Live recovery on this revision, Studio, multi-sharding, worker rate limits and moderation remain unverified. See [testing](TESTING.md) and [migration](MIGRATION.md).
