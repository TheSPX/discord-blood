# Historical API verification records (0.7–0.9)

> **Historical document:** Preserved from [docs/API.md](../API.md). Current API reference is in [API.md](../API.md).

## 0.7.0 reliability details

- `GatewaySession` (`apps/bdiscord/session.blood`) holds the Gateway protocol state; the socket
  loop in `gateway.blood` only does I/O. `begin(now)` resets per-connection timers and keeps the
  resumable session; `due(now)` returns `"timeout"`, `"lost"`, `"beat"` or `""`; `beat(now)` and
  `hello(token, now)` return the frame to send; `on_frame(root, now)` returns `"identify"`,
  `"resume"`, `"dispatch"`, `"send"`, `"reconnect"`, `"ok"` or `"ignore"`; `on_close(code)`
  returns `"fatal"` or `"reconnect"`; `clear_session()` drops the resumable state;
  `next_backoff(ms)` doubles 1 s → 2 s → 4 s → 8 s, then holds 10 s. RESUME never needs an
  IDENTIFY permit.
- Zero concurrency is one bucket: `SessionStartLimit.parse` maps `max_concurrency` 0 to 1, the same
  value `StartGate.new` and `session_start_plan` use, and `Discovery.parse` therefore accepts it.
- Safe budget refresh: `StartGate.refresh(shard_count, body)` updates `remaining` only when a
  fresh discovery payload matches the shard count and concurrency width (invalid payloads leave
  the gate untouched; a budget below the shard count is accepted because a retry needs one
  session). `refresh_gate(gate, shard_count, body)` does this on the shared gate channel.
  `StartGate.may_retry(attempts)` is true for fewer than `MAX_SHARD_ATTEMPTS` (2) attempts while
  a session remains; `gate_may_retry` applies it on the channel. `--auto-shards` refreshes the
  budget and retries a failed shard at most once.
- Shared rate-limit coordination is by snapshot merge: `Rest.book(api)` copies a client's
  `RateBook`, `RateBook.absorb(a, b)` keeps the latest route mapping, the later deadline per
  bucket and the later global 429 deadline, and `Rest.adopt(api, book)` installs it.
  `RateBook.global_waiting(book, now)` reports an active global 429 deadline. A linear
  `Shared<Mutex<RateBook>>` inside `Rest` was rejected because it would change `Rest`'s value
  semantics.
- Stability bounds: the GET cache holds at most 128 entries (expired entries are dropped on put),
  the Gateway display-name cache at most 256, the interaction dedupe window at most `cap` ids, and
  `try_send` on the worker queues reports saturation without blocking. `StreamState.sweep(now)`
  releases expired collector data without another event.

## 0.7.0 review fixes

- Disconnect semantics: `GW_DISCONNECT_GRACEFUL`, `GW_DISCONNECT_MISSED_ACK`,
  `GW_DISCONNECT_RECONNECT`, `GW_DISCONNECT_TRANSPORT`, `GW_DISCONNECT_INVALID_SESSION`,
  `GW_DISCONNECT_FATAL`; `GatewaySession.close_reason` records why the connection ended and
  `closes_normally(reason)` is true only for a graceful shutdown. The loop sends a normal (1000)
  Close frame only then; every other exit aborts the socket (`WsConn.abort`, peer sees 1006), so
  Discord keeps the session resumable. A 1000/1001 close from the server drops the resumable state
  like 4007/4009.
- Structured run outcome: `RunReport { ok, fatal, invalid, fatal_code, transcript }` and
  `RunReport.retryable()` (false for ok, fatal or invalid); `Client.run_report` returns it while
  `Client.run_managed` keeps its `Result<str, str>` shape. `should_retry(report, ready, gate,
  attempts)` and `gate_should_retry(...)` are the launcher decision: a fatal close (4004,
  4010-4014), invalid configuration, a cancelled delayed launch or an exhausted budget is never
  retried. Classification uses these flags, never the log text.
- Race-safe budget refresh: `StartGate.generation` is bumped by every reservation and accepted
  refresh; `StartGate.refresh(shard_count, body, expected_generation)` applies a discovery payload
  only when the generation captured before the request (`gate_generation(gate)`) is unchanged, so a
  stale or out-of-order response cannot restore consumed permits. Bucket cooldowns are kept; a
  reset-window renewal is accepted at the current generation.
- Rate book merge: `RateBook.absorb(a, b, now_ms)` keeps the later global and per-bucket
  deadlines, never overwrites a live local route mapping, and fills a missing route mapping only
  when no local direct cooldown sits under that key (so a merge can never shorten a wait).
  `Rest.adopt(api, book)` merges the book into the client's own limits and needs `std.sys.Clock`.
  Coordinated across merged books: global 429 deadline, per-bucket deadlines, missing route-bucket
  mappings. Independent per client until merged: everything else; merging is a snapshot, not a
  lock. From 0.9 onward, Gateway workers share a separate per-run provider.

## 0.7.0 second review pass

- Run completion: `RunReport` gains `established` (a usable Gateway session — READY or RESUMED —
  was reached during the run) and `completion` (one of `RUN_COMPLETED`, `RUN_STARTUP_FAILED`,
  `RUN_TRANSPORT_EXHAUSTED`, `RUN_CANCELLED`, `RUN_FATAL`, `RUN_WORKER_FAILED`). `ok` is true
  only for `completed`, so a bot that never established a session can never report success.
  `run_completion(RunSignals { fatal, established, stopping, transport_exhausted })` is the
  classification: fatal wins; never established is a startup failure; an established run that
  stopped early (reconnect backoff past the deadline or the IDENTIFY budget running out) is
  transport exhaustion; otherwise completed. `outcome_report(...)` builds the report with `ok`
  derived; `RunReport.cancelled()` is the report of a cancelled launch (not retryable).
  `GatewaySession.established` is set by a READY or RESUMED dispatch and survives reconnects.
- Worker failure merge: `merge_worker_failure(outcome, WorkerStatus { acks_failed, sends_failed })`
  returns the outcome unchanged when both workers joined; otherwise it keeps `fatal`,
  `fatal_code`, `invalid`, `established` and `completion` (a completed run becomes
  `RUN_WORKER_FAILED`), sets `ok` false and appends the failing workers to the transcript. A
  simultaneous worker failure therefore never makes a fatal Gateway failure retryable.
- `RateBook.absorb(a, b, now_ms)` expiration rules: incoming route mappings whose TTL expired at
  `now_ms` (`now_ms >= expires_ms`) are dropped, never renewed; elapsed deadlines
  (`deadline <= now_ms`) and an elapsed global deadline are skipped; a full local route or
  deadline cache keeps its active entries instead of evicting them for snapshot entries.

## 0.7.0 final stabilization pass

- Disconnect classification: `exit_disconnect(cause)` maps a loop exit cause to a disconnect
  reason. Only the empty cause (the loop reached its time budget with no failure) and `"graceful"`
  are graceful; `heartbeat_send_failed`, `identify_budget`, `transport`, `timeout`,
  `missed_ack`, `server_reconnect`, `invalid_session` and `fatal` map to non-graceful reasons so
  the loop aborts the socket (`WsConn.abort`, peer sees 1006). `listen_loop` records an exit cause
  on every break (including a failed outgoing heartbeat frame and an exhausted IDENTIFY budget)
  and maps it once at the close decision; only intentional completion closes with 1000.
- IDENTIFY cooldown exhaustion: when the 5.1 s IDENTIFY cooldown does not fit before the run
  deadline (`identify_after >= deadline`), the loop sets `transport_exhausted` before breaking:
  an established session is `RUN_TRANSPORT_EXHAUSTED`, a run that never established a session is
  `RUN_STARTUP_FAILED`, and an intentional completion is `RUN_COMPLETED`.
- Local rate-limit deadline expiration: `RateBook.deadlines` uses `ttl_ms: 0`, so a deadline's
  expiry is its value, not `expires_ms`. `RateBook.absorb` prunes elapsed local deadlines
  (`prune_deadlines`) and counts active deadlines by value (`live_deadlines`) before its capacity
  checks: expired local deadlines free capacity, mixed active/expired caches preserve every
  active cooldown, an expired direct-route cooldown no longer blocks a valid incoming route
  mapping, and active cooldowns are never shortened or evicted.

## Live verification (0.7.0)

Verified against Discord with a dedicated test bot and server (Windows x86-64, Blood 0.0.22): bot
authentication (`GET /users/@me`), read-only guild access (`GET /users/@me/guilds`), Gateway
WebSocket connection and HELLO, IDENTIFY with the GUILDS intent only, READY, session
establishment, two heartbeat acknowledgements in 120 seconds, graceful shutdown (normal close at
the time budget) and `RunReport` `completion=completed`. Still unverified live: reconnection and
RESUME, live multi-sharding, uploads, moderation, `--sync`, `--upload-demo`, `--audit-count` and
`--auto-shards`.

## 0.8.0 review fixes

- Interaction callback compatibility (`dispatch_at`, `reply_valid_for`): an interaction reply is
  validated against the interaction that produced it before any cooldown slot is written.
  Slash commands may answer with 4 (message), 5 (deferred message) or 9 (modal). Update callbacks
  6 and 7 edit the source message, so they are valid only for button/select components and for
  modal submissions that carry a source message; a modal submission cannot open another modal (9).
  Autocomplete answers only 8 with a `choices` array of at most 25 entries, each with a non-empty
  name and a string or number value. Callback data must be one JSON object; malformed JSON is
  rejected. Deferred callbacks 5 and 6 may omit `data`. An invalid interaction reply becomes one
  safe ephemeral fallback through the failure hook (`handler`/`empty_reply`), consumes no cooldown
  and is acknowledged at most once per interaction id. Silent non-interaction handlers are
  unchanged.
- `RunReport.close`: how the last Gateway socket was released — `CLOSE_NONE`, `CLOSE_ABORTED` (no
  close frame, so the session stays resumable) or `CLOSE_REQUESTED` (a 1000 close frame was sent
  through `http.WsConn.close`). That call returns no status, so a graceful run records only that
  the close was requested: `completion=completed` never implies a confirmed close handshake.
  `merge_worker_failure` preserves `close`.

## Live verification (0.8.0)

Automated live run on Windows x86-64 (Blood 0.0.22, dedicated test bot and guild, temporary
Blood-only harness outside the repository): 16 PASS, 0 FAIL, 1 UNVERIFIED, exit code 0.

- Production Gateway loop (`Client.run_report`): HELLO, IDENTIFY, READY, 3 heartbeat
  acknowledgements in 110 s and `RunReport` `ok=true` `established=true` `completion=completed`.
- Separate test loop (`GatewaySession` + `http.WsConn`): controlled socket interruption and a
  `RESUMED` dispatch after reconnect. Production-loop reconnection and RESUME were not verified
  live; this loop is not the shipped `listen_loop`.
- REST: bot identity and application id, guild/channel isolation, embed create/read/edit,
  dry-run guild sync with zero writes (`create=1 update=0 unchanged=0 written=0`), scheduled
  reminder delivered and cancelled reminder absent.
- Offline dispatch: private permission denial, channel cooldown wait and expiry.
- UNVERIFIED: the WebSocket close handshake. `http.WsConn.close` returns no status, so a graceful
  run records only `RunReport.close = close_requested`.

Interactive workshop run on the same day (temporary launcher outside the repository, hidden token
input, ids not recorded): 12 PASS, 0 FAIL. Preflight identity and scope, single-command
registration of `/notice` only, live `/notice` publication, embed rendering, the **Got it** button,
the private acknowledgement, the 30 s channel cooldown and its expiry, a listener restart, the
previously created button answering after the restart, mention suppression and cleanup of only the
created command. Interactions outside the authorised guild and channel were dropped before
dispatch.

Still unverified live: production-loop reconnection and RESUME, multi-sharding, the repository
showcase registration path (`--workshop-register`), moderation and upload paths.

## Live verification (0.9.0)

Windows x86-64, Blood 0.0.22, isolated test bot with no other listener, local hidden-input
launcher running `showcase.exe --resume-check` (shipped `listen_loop`, commit `a5824e4`).
Sanitized counters:

```
connections=2 ready=1 acks=4 interrupted=true resume_sent=1 resumed=1 recovery_acks=2 close=close_requested completion=completed
exit=0
```

- Production Gateway loop: READY, four acknowledged heartbeats, the diagnostic interrupted its own
  socket once, the RESUME frame was written, `RESUMED` was received on that connection (not a fresh
  READY), two post-recovery heartbeat acknowledgements followed and the run completed. Exit 0.
- This is the production loop, not the separate reconnection test loop used in 0.8.0 (that loop
  drove `GatewaySession` + `http.WsConn` directly and applies to 0.8.0 only).
- UNVERIFIED: the WebSocket close handshake. `close=close_requested` means a 1000 close frame was
  requested; `http.WsConn.close` returns no status.

Still unverified live in 0.9: multi-sharding, live worker rate limits, the Studio live modes
(`--studio`, `--studio-plan`) and moderation paths.
