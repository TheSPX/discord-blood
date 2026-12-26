# Discord Blood v0.9.0-preview — Framework Evolution

Discord Blood is a Discord SDK and bot CLI written entirely in Blood. Version 0.9.0-preview adds
the application-facing pieces needed for interactive sessions: owner-bound pagers, typed modal
forms, atomic module replacement with owned reminders, shared worker rate limits, structured
delivery counters, interaction scope filtering, cache expiry pruning and a production Gateway
recovery diagnostic. All SDK code and every regression test remain Blood; there is no new runtime
dependency.

## Highlights

- **Interactive pagination and view lifecycle** — `Pager` (`apps/bdiscord/views.blood`) renders
  2–12 text pages (titles up to 200 bytes, pages up to 2,000 UTF-8 bytes, lifetime up to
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
  values. Limits are UTF-8 byte budgets enforced by the server; these helpers validate the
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
  counted once; `rate_limited` counts local suppression only, while a real HTTP 429 is counted as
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

## Verification

- **Windows x86-64, code candidate `5f4f94e`** (branch `review/0.9.0`, Blood 0.0.22, native
  engine): `blood check apps/bdiscord apps/hello` → `ok: check`; `blood lint apps/bdiscord
  apps/hello` → `ok: 0 lint findings`; `blood test --engine native apps/bdiscord apps/hello` →
  `picked=245 executed=245 passed=245 failed=0 skipped=0 refused=0` (206 preserved from 0.8.0
  plus 39 in 0.9.0). Both development builds succeeded (`bdiscord.exe` 5,037,568 bytes,
  `showcase.exe` 4,357,632 bytes), `bdiscord --version` reported `bdiscord 0.9.0`, the offline
  Studio, extension, demo, workshop and schedule outputs parsed as JSON, and shard plans 4 2 2,
  4 2 4 and 2 1 1 produced 2, 4 and 1 rows. CLI dry runs: `slash ping` returned the `pong from
  Blood` message data with exit 0; `slash channel` and `slash nope` refused on stderr with exit
  1; `slash ping` without a token exited 2.
- **Historical Linux verification**: the 0.9.0 candidate was verified on Linux x86-64 with
  **226 native tests** (check and lint clean, both development builds succeeded). That record is
  preserved in `docs/TESTING.md`; the Linux suite was not re-run for the final candidate, and no
  Linux 245-test claim is made.
- **Live production recovery record — tested commit `a5824e4`** (Windows x86-64, Blood 0.0.22,
  isolated test bot, no other listener, local hidden-input launcher running `showcase.exe
  --resume-check`, shipped `listen_loop`). Sanitized counters:

```
connections=2 ready=1 acks=4 interrupted=true resume_sent=1 resumed=1 recovery_acks=2 close=close_requested completion=completed
exit=0
```

  The diagnostic established `READY`, acknowledged heartbeat frames, interrupted its own socket
  once, wrote the `RESUME` frame, received `RESUMED` on that connection (not a fresh `READY`),
  acknowledged post-recovery heartbeats and completed with a requested normal close. This is a
  historical record: the latest candidate `5f4f94e` has not been live re-verified for recovery.
  Later commits add delivery counters, the public `slash_answer` wrapper, the offline CLI
  allowlist and regression tests; this documentation pass does not substitute for a live run.
- **WebSocket close handshake: UNVERIFIED** — `http.WsConn.close` returns no status, so
  `close=close_requested` records only that a 1000 close frame was requested, not that the peer
  confirmed the handshake.
- **Studio live testing: pending** — `--studio` and `--studio-plan` are implemented but have not
  been live-tested. Live multi-sharding, live worker rate limits and moderation paths are also
  unverified.
- Full records: `docs/TESTING.md` and `docs/API.md` (Live verification sections).
