# Testing

## 0.13.1 preview candidate — security and repository quality hotfix (Windows x86-64)

Windows x86-64, Blood 0.0.24, branch `hotfix/0.13.1-preview` from the published `v0.13.0-preview` commit (`994db5047b5d31a2521bdf562dfb47188ba02a83`). This hotfix is offline-verified only; no new live Discord verification, pushed tag, release or publication was performed. Local candidate archives and a temporary local clone tag were prepared for verification.

| Check | Result |
| --- | --- |
| `blood check apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: check` |
| `blood lint apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: 0 lint findings` |
| `blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello` | `picked=507 executed=507 passed=507 failed=0 skipped=0 refused=0` |
| `blood build --dev apps/bdiscord-cli -o bdiscord` | `ok`; `bdiscord --version` → `bdiscord 0.13.1` |
| `blood build --dev apps/hello -o showcase` | `ok`; `showcase --demo` exit 0; `showcase --plan 4 2 4` printed four shard rows |
| Baseline preservation | All 492 v0.13.0-preview tests remain present; 15 new Blood-native security regression tests added |
| Fresh consumer from local candidate tag | 6 verified dependencies; check ok; lint 0 findings; tests 5/5; build ok; run without token exits 2 |
| Fresh consumer lock | `bdiscord 0.13.1`, tag `v0.13.1-preview`, content hash `blake3:215f1e5b5bf9e35fff29dd07d1aed0d9a59ce8b82f275353a8a57fada47bd7c4` |
| Source and Windows archives | fresh extraction verified; SHA-256 checksums verified |
| CI configuration | Workflow updated to Blood 0.0.24 and pinned action commits; GitHub Actions remains blocked by the billing restriction and was not run |
| README presentation | GitHub GFM render reviewed in a browser at 1280×900; relative links, logo path and external badge URLs checked |
| Live verification | Not run; focused 0.13.1 checklist prepared in [LIVE-VERIFICATION.md](LIVE-VERIFICATION.md); requires separate authorization |

The 15 security regression tests cover: module guards on component routes; module middleware and failure handlers on component routes (including preservation of route-level guards and middleware); autocomplete parent checks; autocomplete parent middleware; sticker multipart CR/LF and boundary injection rejection; sticker audit reason header; structured log redaction for key/session/bearer/auth/webhook fields; `RestReply` Show body redaction and bucket sanitization; terminal sanitizer C1/bidi/zero-width/format handling; compacted live transport slot lookup; REST path traversal/control validation (including C1 controls); webhook token character validation; `Rest.get_cached` token-path bypass; bounded collector registration; and observation of every REST rate-limit attempt.

**Not verified for 0.13.1:** live Discord Gateway/REST/interaction behavior, live Linux networking, GitHub Actions execution, voice/DAVE, OAuth2 command permissions, HTTP interaction signature verification and TLS/crypto audit. The 0.13.0-preview live verification record below remains historical; the focused 0.13.1 live verification checklist is prepared in [LIVE-VERIFICATION.md](LIVE-VERIFICATION.md) and requires separate authorization.

## 0.13.0 preview candidate — authorized live verification (Windows x86-64)

Windows x86-64, Blood 0.0.24, `v0.13.0-preview` candidate package code at `9a9fe818ad9bb554a3cb2fa8eef06a8d101d7cc79` (workspace docs HEAD `803fda2`). Authorized 60-minute soak used a previously authorized private test category (identifier redacted); the rotated token was read from a restricted local file and was not printed.

| Check | Result |
| --- | --- |
| 60-minute Gateway soak | `connections=1 ready=1 acks=87 interrupted=false resume_sent=0 resumed=0 close=close_requested completion=stopped` |
| Unexpected reconnections | 0 |
| Delivery counters | `acknowledgements_succeeded=10 acknowledgements_failed=0 deliveries_succeeded=64 deliveries_failed=0 rate_limited=0 queue_saturated=0 expired_jobs=0 duplicate_interactions=0` |
| Unfinished work | `unfinished_jobs=0 unfinished_acks=0` |
| Task counters | `due=60 enqueued=60 skipped=0 saturated=0 cancelled=1 finished=0 timed_out=0` |
| RSS (120 samples, 30 s) | first 11.80 MiB; max 12.27 MiB; at 10 min 12.25 MiB; final 11.00 MiB; 10–60 min growth **-1.25 MiB** |
| Callback request-start latency | min 666 ms; median 690 ms; **p95 718 ms**; max 718 ms across 10 callbacks |
| Original latency target | **MISSED** — 718 ms p95 vs 500 ms target (218 ms over) |
| Callback `http.Client.open` duration | 399–532 ms (separate post-start phase) |
| Controlled RESUME diagnostic | `connections=2 ready=1 acks=6 interrupted=true resume_sent=1 resumed=1 recovery_acks=4 close=close_requested completion=completed` — PASS |
| Cleanup | temporary channel and `/bloodverify` command deleted; token hits in live logs: 0 |

**Latency measurement distinction:** the 718 ms p95 is **interaction snowflake creation → callback request start** (`http.Client.open` start), using OS boot time plus the monotonic clock. It is **not** Discord-confirmed acknowledgement latency. The `http.Client.open` duration (399–532 ms) is a separate phase after request start; total to response headers was approximately 1065–1205 ms. Existing logs do not timestamp interaction receipt, so the pre-open split between Discord Gateway delivery, SDK dispatch/handler, acknowledgement queue/worker scheduling and HTTP client setup cannot be isolated without new instrumentation. No rate-limit suppression, queue saturation, expiry or duplicate interactions occurred. No production code change or broad optimization rewrite was made.

**Manual observations:** real `/bloodverify` slash command, button, select menu, modal open and modal submission were performed by the user. Deferred-plan edits/actions were observed (`Verified note=hello mw=1 count=1`, `Deferred action: hello`, `Verified note=cooldown1 mw=2 count=2`, `Deferred action: cooldown1`); a second invocation within 5 seconds showed the private cooldown message. The callback log recorded 10 requests total (8 during the guided interaction window and 2 later); the exact types of the two later callbacks were not independently identified.

**Not live-verified:** live mid-run per-task cancellation (pre-run cancellation and shutdown stop were verified), component `owner_param` binding (live routes used `Check.guild_only()`), structured log sink output, live Linux networking, GitHub Actions, voice/DAVE, OAuth2 command permissions, HTTP interaction signature verification and TLS/crypto audit.

## 0.13.0 preview candidate — M7/M8 offline verification (Windows x86-64)

Windows x86-64, Blood 0.0.24, branch `develop/0.13.0` at `9a9fe818ad9bb554a3cb2fa8eef06a8d101d7cc79` (candidate tag `v0.13.0-preview` created only in a temporary local clone; not pushed or published). At the time of the M7/M8 offline checkpoint, no authenticated live testing had been performed; the authorized live results are recorded above.

| Check | Result |
| --- | --- |
| `blood check apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: check` |
| `blood lint apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: 0 lint findings` |
| `blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello` | `picked=492 executed=492 passed=492 failed=0 skipped=0 refused=0` |
| `blood bench apps/bdiscord-bench --samples 10 --min-ms 200 --json` | 35 benchmarks, exit 0; raw results in `docs/performance-baseline-0.13.0-m6.json` |
| `blood build --dev apps/bdiscord-cli -o bdiscord` | ok; `bdiscord 0.13.0` |
| `blood build --dev apps/hello -o showcase` | ok; `showcase --demo` exit 0 |
| Fresh consumer from local candidate tag | 6 verified dependencies; check ok; lint 0 findings; tests 4/4; build ok; run without token exits 2 |
| Fresh consumer lock | `bdiscord 0.13.0`, commit `9a9fe818ad9bb554a3cb2fa8eef06a8d101d7cc79`, hash `blake3:14b723f36a95625dd557cb93fe98685b057aa6823ab578c29350badf01b871bc` |
| `examples/dx-tour` fresh consumer | check ok; lint 0 findings; build ok; offline run exit 0 |
| Existing examples (`minimal-bot`, `feature-tour`, `management-tour`) | 6 verified dependencies each; check ok; build ok; offline exits 2/0/0 |
| Package integrity | lock pins exact commit and content hash; no token stored in repository; fresh consumer without token exits 2 |
| Live 60-minute soak | **Not run**; checklist in `docs/LIVE-VERIFICATION.md`; requires separate authorization |

The 485 M5–M6 checkpoint tests remain present (0 missing); 7 new M7/M8 regression tests bring the total to 492. New tests cover the 32-task bound and cancellation recovery, `max_runs`, bounded `catch_up`, saturation recovery on the next interval, caller-provided log messages not being auto-sanitized, diagnostics counts, and task timeout/initial-delay validation.

**Offline vs live:** the M7/M8 checks above are offline. At that checkpoint no authenticated live testing, live soak, push, tag publication, release, billing change or v0.14.0 work had been performed; the authorized live soak is recorded above. Live Linux networking, GitHub Actions, voice/DAVE, OAuth2 command permissions, HTTP interaction signature verification and TLS/crypto audit remain unverified/separate.

## 0.12.1 preview candidate — Gateway Reliability Hotfix (Windows x86-64)

Windows x86-64, Blood 0.0.24, branch `hotfix/0.12.1` from `v0.12.0-preview` (`b41192a395d3c021d53d526b97250522f778d5b1`). This focused hotfix corrects the published v0.12.0 Gateway timeout-classification defect: read timeouts are now structured `GatewayTransportErrorKind.Timeout` errors and never trigger reconnects.

| Check | Result |
| --- | --- |
| `blood check apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: check` |
| `blood lint apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: 0 lint findings` |
| `blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello` | `picked=441 executed=441 passed=441 failed=0 skipped=0 refused=0` |
| Gateway benchmarks (`-k gateway`) | `bench_gateway_backoff` 0.42 ns, `bench_gateway_due` 0.41 ns, 0 allocations |
| `blood build --dev apps/bdiscord-cli -o bdiscord` | ok; `bdiscord 0.12.1` |
| `blood build --dev apps/hello -o showcase` | ok; `showcase --demo` exit 0 |
| Independent Git-package consumer | local candidate tag; 6 verified dependencies; check ok; lint 0 findings; tests 4/4; build ok; run without token exits 2 |
| Live Windows 5-minute Gateway session | PASS — `connections=1 ready=1 acks=7 interrupted=false resume_sent=0 resumed=0 close=close_requested completion=completed` |
| Live Windows controlled RESUME diagnostic | PASS — `connections=2 ready=1 acks=4 interrupted=true resume_sent=1 resumed=1 recovery_acks=2 close=close_requested completion=completed` |
| Live Windows guided interactions | PASS — button click, select menu, modal open, modal submission; temporary channel cleaned up |
| Source and Windows archives | fresh extraction verified; SHA-256 checksums verified |

The 435 v0.12.0 tests remain present (0 missing); 6 new deterministic Gateway regression tests bring the total to 441. The new tests cover repeated healthy read timeouts, timeout followed by READY, timeout followed by heartbeat acknowledgement, transport failure reconnect + RESUME, controlled probe-resume recovery acknowledgements, startup deadline exhaustion, fatal transport errors and sensitive error-detail redaction.

**Offline vs live:** Offline checks/tests/builds/benchmarks passed on Windows x86-64. Live Windows verification passed for the 5-minute production Gateway session, controlled RESUME diagnostic and guided button/select/modal interactions. Live Linux networking remains unverified (independent Linux review confirmed 435/435 tests, zero lint findings, Linux builds, 23 benchmarks and authenticated REST HTTP 200, but DNS resolution failed for native live networking). GitHub Actions remains blocked by the billing restriction.

**Not verified:** live Linux networking, GitHub Actions, live voice/DAVE (unsupported), OAuth2 command permissions, HTTP interaction signature verification and upstream TLS/crypto audit. No live Discord operations outside the isolated test category were performed.

## 0.12.0 preview candidate — Platform & Scale (Windows x86-64)

Windows x86-64, Blood 0.0.24, branch `develop/0.12.0` from `c62ad6042b7962c41b9926c817c9385c77670738` (`v0.11.0-preview`). This pass adds Blood 0.0.24 compatibility, an injectable Gateway transport, AutoModeration, advanced guild settings, stage instances/soundboard, application expressions, entitlements/SKUs/subscriptions, File Upload modal components, message forwards/stickers/themes, remaining message/channel API coverage and performance work.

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
| Independent Git-package consumer | local Git repo tagged `v0.12.0-preview-candidate`; 6 verified dependencies; check ok; lint `ok: 0 lint findings`; test 4/4; build ok; run without token exits 2 |
| Management tour | check ok; build ok; offline run exit 0 |

The 393 v0.11.0 baseline tests remain present (0 missing); 42 new tests bring the total to 435. The 23 benchmarks were re-run on Blood 0.0.24; the recorded baseline is in `docs/performance-baseline.json` and `docs/PERFORMANCE.md`, with the 0.11.0 raw baseline preserved as `docs/performance-baseline-0.11.0.json`. `bench_audit_parse` improved from ~1.49 µs / 48 allocations to ~0.26 µs / 7 allocations; dispatch allocations are unchanged and wall-clock deltas are within the documented tolerance.

Final engineering review fixes (6 new regression tests): `GroupDmRecipient` Show redacts `access_token`; `FileUpload` Show reports metadata only and excludes uploaded bytes; AutoModeration keyword-preset parsing reads numeric presets and rule edits validate action metadata; raw modal validation enforces File Upload required/min-values and `file_types` rules; `GatewayTransport.Live` rejects id `0` without underflow and redacts WebSocket error details; `MessageSnapshot.parse` rejects non-object payloads and null `referenced_message` stays empty. Discord's File Upload `file_types` filters by file extension only and does not establish file-content safety.

**Not verified:** Linux x86-64 and GitHub Actions. The GitHub Actions billing restriction is unresolved; CI workflows were preserved but not executed. Live Discord operations were not performed. Do not treat Windows results as cross-platform verification.

**Deferred / separate feasibility milestones:** OAuth2 command permissions, HTTP interaction signature verification and voice/DAVE remain separate security-sensitive feasibility milestones and are not claimed as supported. Live multi-sharding, live worker rate limits, Studio live modes and moderation remain unverified.

## 0.11.0 preview candidate · Management, Events & Attachments (Windows x86-64)

Windows x86-64, Blood 0.0.22, branch `develop/0.11.0` from `741e28dbab3924e29b8c471fe17984b1a2c7253b` (`v0.10.0-preview`). This pass adds permissions/hierarchy helpers, guild/channel/member/role management, moderation and audit logs, scheduled events, expanded event models, reaction collectors, multi-file attachments, invites, emojis/stickers, channel/message utilities and thread members.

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
| Independent Git-package consumer | local Git repo tagged `v0.11.0-preview`; 5 verified dependencies; check ok; lint exit 0 (28 upstream `http`/`tls` advice lines, 0 `bdiscord` findings); test 4/4; build ok; run without token exits 2 |
| Management tour | check ok; build ok; offline run exit 0 (8 output lines) |

The 344 v0.10.0 baseline tests remain present (0 missing); 49 new tests bring the total to 393. The 23 benchmarks include 7 new management/collector/attachment benchmarks with `black_box` guards; the recorded baseline is in `docs/performance-baseline.json` and `docs/PERFORMANCE.md`.

**Not verified:** Linux x86-64 and GitHub Actions. The GitHub Actions billing restriction is unresolved; CI workflows were preserved but not executed. Live Discord operations were not performed. Do not treat Windows results as cross-platform verification.

**Deferred:** scheduled-event recurrence rules, File Upload modal component, AutoMod, advanced guild settings, soundboard, stage instances, entitlements, HTTP interaction servers, command permissions requiring Bearer/OAuth2, and voice/DAVE.

## 0.10.0 preview candidate · Final release gate (Windows x86-64)

Final review of the release candidate found one webhook authorization defect: the transport treated every `/webhooks/` path as a token execution path, so webhook management endpoints (`GET`/`PATCH`/`DELETE /webhooks/{id}`) omitted the bot `Authorization` header. Fixed with a shared `webhook_token_path` check: only `/webhooks/{id}/{token}...` execution paths omit Authorization and accept an empty-token `Rest`; management endpoints require a bot token and send Authorization. Regression assertions were added to the existing webhook tests, so the test count remains **344**.

| Check | Result |
| --- | --- |
| `blood check apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: check` |
| `blood lint apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: 0 lint findings` |
| `blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello` | `picked=344 executed=344 passed=344 failed=0 skipped=0 refused=0` |
| `blood bench apps/bdiscord-bench --samples 10 --min-ms 200 --json` | 16 benchmarks, exit 0 |
| `blood build --dev apps/bdiscord-cli -o bdiscord` | ok |
| `blood build --dev apps/hello -o showcase` | ok |
| `./bdiscord.exe --version` | `bdiscord 0.10.0` |
| `./showcase.exe --demo` | Components V2 panel JSON, exit 0 |
| Fresh source ZIP extraction | check ok, lint 0 findings, 344/344 tests, both builds ok |
| Fresh Windows ZIP extraction | `bdiscord --version` 0.10.0, `showcase --demo` exit 0, `--plan 4 2 2` exit 0 |

Benchmark review: IR inspection confirmed the measured calls remain in the benchmark loop. `black_box` guards were added to `bench_dispatch_empty_handler`, `bench_cache_get_miss`, `bench_gateway_backoff` and `bench_gateway_due` where the compiler could otherwise constant-fold or eliminate the measured helper; the baseline in `docs/performance-baseline.json` and `docs/PERFORMANCE.md` was re-recorded from the guarded run.

**Not verified:** Linux x86-64, GitHub Actions and live Discord operations. See the milestone sections below and `docs/release-notes-0.10.0-preview.md`.

## 0.10.0 preview candidate · Milestone 1 packaging (Windows x86-64)

Windows x86-64, Blood 0.0.22, branch `develop/0.10.0` from `c0ced2836e74793aa77954c91db1d0f523afe70a`. This pass separates the library (`apps/bdiscord`) from the CLI entry point (`apps/bdiscord-cli`), switches `http` to the official `.Blood` package, pins dependencies in `package.lock`, and moves the historical vendored `std`/`pkg` snapshot to `vendor/blood-6e78ffe/` (not part of the workspace build).

| Check | Result |
| --- | --- |
| `blood pkg lock` | `pkg: 4 verified dependencies` (`http`, `schedule`, `tls`, `tls.io` at Blood `0d07ddcf8972`) |
| `blood check apps/bdiscord apps/bdiscord-cli apps/hello` | `ok: check` |
| `blood lint apps/bdiscord apps/bdiscord-cli apps/hello` | `ok: 0 lint findings` |
| `blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello` | `picked=277 executed=277 passed=277 failed=0 skipped=0 refused=0` |
| `blood build --dev apps/bdiscord-cli -o bdiscord` | ok (`bdiscord.exe`) |
| `blood build --dev apps/hello -o showcase` | ok (`showcase.exe`) |
| `./bdiscord.exe --version` | `bdiscord 0.10.0` |
| `./showcase.exe --demo` | Components V2 panel JSON |

**Independent Git-package consumer (outside the development workspace):** a temporary local Git repository containing the working tree was tagged `v0.10.0-preview`; a fresh `blood new` project installed `bdiscord` with `blood pkg add file:///... --tag v0.10.0-preview --path apps/bdiscord` (no workspace dependency, no local path override). Results:

| Check | Result |
| --- | --- |
| `blood pkg add ...` | `pkg: added bdiscord` + `bdiscord 0.10.0`, `http`, `schedule`, `tls`, `tls.io` |
| `blood pkg lock` | `pkg: 5 verified dependencies` |
| Consumer manifest | `caps` on the `bdiscord` dep + four `Grant` lines; no `allow_ffi`, no `ffi: Ffi {}`, no `std.os.Libc` |
| `blood check` | `ok: check` |
| `blood build --dev -o mybot` | ok |
| `./mybot.exe` without `DISCORD_BOT_TOKEN` | `Set DISCORD_BOT_TOKEN`, exit 2 |

**Not verified in this pass:** Linux x86-64 and GitHub Actions. The workflow was updated for the new package structure and the independent consumer smoke test, but it has not been executed here. Do not treat the Windows results as cross-platform verification.

## 0.10.0 preview candidate · Milestone 2 developer experience (Windows x86-64)

Windows x86-64, Blood 0.0.22, branch `develop/0.10.0`. This pass adds typed client configuration/intents, deferred/follow-up/edit/delete reply helpers with worker delivery, `MessageBuilder`/`AllowedMentions`, typed `Event` accessors, complete slash option types and choices, global registration/sync, `ApiError` predicates and `CommandModule.on_failure`.

| Check | Result |
| --- | --- |
| `blood check apps/bdiscord apps/bdiscord-cli apps/hello` | `ok: check` |
| `blood lint apps/bdiscord apps/bdiscord-cli apps/hello` | `ok: 0 lint findings` |
| `blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello` | `picked=303 executed=303 passed=303 failed=0 skipped=0 refused=0` |
| `blood build --dev apps/bdiscord-cli -o bdiscord` | ok |
| `blood build --dev apps/hello -o showcase` | ok |
| `./bdiscord.exe --version` | `bdiscord 0.10.0` |
| `./showcase.exe --demo` | Components V2 panel JSON |

New tests: `dx_tests.blood` (5), `slash_options_tests.blood` (5), `message_builder_tests.blood` (6), `reply_followup_tests.blood` (7), `global_sync_tests.blood` (3) — 26 new tests, 303 total. The 277 baseline tests remain unchanged and pass.

**Not verified in this pass:** Linux x86-64 and GitHub Actions. No live Discord operations were performed.

## 0.10.0 preview candidate · Milestone 3 Discord API expansion (Windows x86-64)

Windows x86-64, Blood 0.0.22, branch `develop/0.10.0`. This pass adds context menu commands, modern modal controls and modal collectors, extended selects/buttons, advanced Components V2, webhooks, threads/forums, polls, reactions and application-command metadata/localization.

| Check | Result |
| --- | --- |
| `blood check apps/bdiscord apps/bdiscord-cli apps/hello` | `ok: check` |
| `blood lint apps/bdiscord apps/bdiscord-cli apps/hello` | `ok: 0 lint findings` |
| `blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello` | `picked=340 executed=340 passed=340 failed=0 skipped=0 refused=0` |
| `blood build --dev apps/bdiscord-cli -o bdiscord` | ok |
| `blood build --dev apps/hello -o showcase` | ok |
| `./bdiscord.exe --version` | `bdiscord 0.10.0` |
| `./showcase.exe --demo` | Components V2 panel JSON |

New tests: `context_menu_tests.blood` (4), `command_metadata_tests.blood` (3), `modal_components_tests.blood` (6), `modal_collector_tests.blood` (4), `panel_v2_tests.blood` (3), `webhooks_tests.blood` (5), `threads_tests.blood` (6), `polls_tests.blood` (4), `reactions_tests.blood` (2) — 37 new tests, 340 total. The 277 baseline tests and the 26 Milestone 2 tests remain passing.

**Not verified in this pass:** Linux x86-64 and GitHub Actions. No live Discord operations were performed. Guild/member/role management and scheduled events are deferred to 0.11.0.

## 0.10.0 preview candidate · Milestone 4 performance and reliability (Windows x86-64)

Windows x86-64, Blood 0.0.22, branch `develop/0.10.0`. This pass adds native Blood benchmarks, a recorded baseline and `@budget` regression tests.

| Check | Result |
| --- | --- |
| `blood check apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: check` |
| `blood lint apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: 0 lint findings` |
| `blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello` | `picked=344 executed=344 passed=344 failed=0 skipped=0 refused=0` |
| `blood bench apps/bdiscord-bench --samples 10 --min-ms 200 --json` | 16 benchmarks, saved to `docs/performance-baseline.json` |
| `blood build --dev apps/bdiscord-cli -o bdiscord` | ok |
| `blood build --dev apps/hello -o showcase` | ok |
| Independent Git-package consumer (final tree) | `blood pkg add` from tagged local Git repo; 5 verified dependencies; `blood check` ok; `blood build` ok; run without token → `Set DISCORD_BOT_TOKEN`, exit 2 |
| Feature tour example (final tree) | `blood check` ok; `blood build` ok; offline run exit 0 (8 output lines) |

Benchmark environment: AMD Ryzen 7 7800X3D, Windows NT 10.0.26300.0, Blood 0.0.22, `-O3`. See [PERFORMANCE.md](PERFORMANCE.md) for the full table and reproduction commands. Highlights: deferred dispatch ~127 ns/iter with 0 allocations; `reply("ok")` dispatch ~282 ns/iter with 6 allocations / 904 bytes; 100-route scan ~775 ns/iter; cache hit ~126 ns/iter allocation-free; cache miss ~59 ns/iter allocation-free; `RateBook.wait_ms` ~127 ns/iter; `json_string` ~11 ns/iter; `next_backoff` ~0.46 ns/iter; `GatewaySession.due` ~0.52 ns/iter; benchmark peak RSS ~4 MiB. Startup medians: `showcase --demo` 5.30 ms, `bdiscord --version` 5.41 ms (10 runs, process wall clock). The benchmark functions use `black_box` where the compiler could otherwise constant-fold the measured helper; the IR was inspected to confirm the measured calls remain in the loop.

The benchmark functions live in the separate `apps/bdiscord-bench` package. During final consumer verification, keeping `bench.blood` inside `apps/bdiscord` caused the consumer's `blood check` to reject `std.perf.Bencher.step` (it requires the root machine capability, which a dependency cannot be granted). Moving the benchmarks to `apps/bdiscord-bench` fixed the consumer check while keeping `blood bench apps/bdiscord-bench` working. The `@budget` tests stay in `apps/bdiscord/bench_budget_tests.blood` because they do not use `Bencher`.

New tests: `bench_budget_tests.blood` (4 `@budget` tests) — 344 total. The 277 baseline tests, 26 Milestone 2 tests and 37 Milestone 3 tests remain passing.

**Not verified in this pass:** Linux x86-64 and GitHub Actions. No live Discord operations were performed.

## 0.9.0 preview candidate · F-001/F-002 fixes (Windows x86-64)

Windows x86-64, Blood 0.0.22, branch `review/0.9.0` worktree on top of `dbfc66f` (reviewed tree `25a6abcec41eccb4728305fc9cbd19b028e5f33d`). This pass applies the F-001 raw modal reply validation and the F-002 Unicode character-limit fixes, plus 17 focused Unicode regression tests in `apps/bdiscord/unicode_limits_tests.blood` (27 tests added in total since the reviewed tree).

| Check | Result |
| --- | --- |
| `blood check apps/bdiscord apps/hello` | `ok: check` |
| `blood lint apps/bdiscord apps/hello` | `ok: 0 lint findings` |
| `blood test --engine native apps/bdiscord apps/hello` | `picked=277 executed=277 passed=277 failed=0 skipped=0 refused=0` |
| `blood build --dev apps/bdiscord -o bdiscord` | ok (`bdiscord.exe` 5,052,416 B) |
| `blood build --dev apps/hello -o showcase` | ok (`showcase.exe` 4,367,360 B) |
| `./bdiscord.exe --version` | `bdiscord 0.9.0` |
| `./showcase.exe --probe` | `Gateway probe HTTP 200` |
| CLI dry runs | Eight local names returned JSON (exit 0); `channel` and `CHANNEL` exited 1; eight credential-requiring showcase modes exited 2 |
| Offline examples | Seven demo and schema outputs parsed as JSON |
| Shard plans | `4 2 2`, `4 2 4` and `2 1 1` produced 2, 4 and 1 rows |

The F-001/F-002 changes are covered by `callback_audit_tests.blood` (4 tests), `modal_validation_tests.blood` (6 tests) and `unicode_limits_tests.blood` (17 tests). Character limits use `std.text.char_count`; intentional byte budgets (`Event.required_text` / `TextForm`, upload filenames, URLs, `truncate_chars`) remain byte-based and are asserted as such.

## 0.9.0 reviewed source · Linux x86-64

The uploaded workspace based on `5f4f94e` passed 245 native tests before this review. Four additional assertions failed on that implementation. Two exposed missing outcomes for queue-full edits, one reproduced a late bucket assignment hiding 980 ms of remaining cooldown, and one caught a deferred deadline wrapping near the clock ceiling. A fifth test checks HTTP 429 accounting.

With the fixes, Blood 0.0.22 passed the following checks from the workspace root.

```sh
blood check apps/bdiscord apps/hello
blood lint apps/bdiscord apps/hello
blood test --engine native apps/bdiscord apps/hello
blood build --dev apps/bdiscord -o bdiscord
blood build --dev apps/hello -o showcase
```

- Check passed, lint had zero findings and both builds succeeded. All 250 tests passed with zero skipped or refused.
- Version and help worked. Eight allowed slash names returned JSON and eight refused names exited 1. Missing credentials for `slash ping` and eight live showcase modes produced exit 2.
- Seven offline demos and schemas parsed as JSON. The three shard plans produced 2, 4 and 1 rows.
- The public `--probe` exited 1 at DNS resolution before an HTTP response. No authenticated calls ran.

The Windows checks below used the same source tree. An earlier Windows run at `5f4f94e` passed check, lint and 245 native tests.

## 0.9.0 reviewed source · Windows x86-64

Blood 0.0.22, commit `3d391c6`, tree `406be7360dcdafc6e45ca4dc63112a7c160a3cab`. The check, lint, native test and development build commands above also passed on Windows.

| Check | Windows result |
| --- | --- |
| Native tests | 250 executed and passed, zero failed, skipped or refused |
| Lint | Zero findings |
| Development builds | `bdiscord.exe` 5,038,592 bytes and `showcase.exe` 4,359,168 bytes |
| CLI | `--version` printed `bdiscord 0.9.0` and `--help` listed `slash` |
| Offline examples | All seven demo and schema outputs parsed as JSON |
| Shard plans | `4 2 2`, `4 2 4` and `2 1 1` produced 2, 4 and 1 rows respectively |
| Public probe | `--probe` returned HTTP 200 without authentication |

The CLI checks used an offline placeholder for the first two groups and removed it for the third.

- Exit 0 and valid JSON for `ping`, `help`, `echo`, `embed`, `whoami`, `server`, `category` and `button`.
- Exit 1 with a dry-run refusal for `channel`, `role`, `member`, `user`, `thread`, `purge`, `nope` and `CHANNEL`.
- Exit 2 without credentials for `bdiscord slash ping` and the showcase modes `--studio`, `--studio-plan`, `--resume-check`, `--smoke`, `--workshop`, `--workshop-register`, `--sync-plan` and `--sync-changes`.

The public probe checks HTTPS reachability. Live Studio and production recovery remain pending on this revision. The successful live recovery record below applies to `a5824e4`. Peer confirmation of the close handshake remains unverified.

## 0.9.0 preview candidate · review pass 2 (Windows x86-64)

Blood 0.0.22, Windows x64, branch `review/0.9.0` on top of the candidate (`7c71112`), the review
fix (`a5824e4`) and the live-recovery record (`99205a0`). This pass restores the public
`slash_answer(token, call)` wrapper, adds bounded delivery counters to `RunReport.delivery`,
defines and documents pager observer behaviour, and adds the regression tests for all three.
`blood check` passed, `blood lint` reported 0 findings and the native suite executed 241 tests
with 241 passes (227 preserved plus 14 new). Both development builds succeeded (`bdiscord.exe`
5,036,032 B, `showcase.exe` 4,357,632 B) and `bdiscord --version` reports 0.9.0.

| Command | Result |
| --- | --- |
| `blood check apps/bdiscord apps/hello` | `ok: check` |
| `blood lint apps/bdiscord apps/hello` | `ok: 0 lint findings` |
| `blood test --engine native apps/bdiscord apps/hello` | `picked=241 executed=241 passed=241 failed=0 skipped=0 refused=0` |
| `blood build --dev apps/bdiscord -o bdiscord` | ok (`bdiscord.exe` 5,036,032 B) |
| `blood build --dev apps/hello -o showcase` | ok (`showcase.exe` 4,357,632 B) |
| `./showcase.exe --studio-demo`, `--studio-schema`, `--extension-demo`, `--demo`, `--workshop-demo`, `--workshop-schema`, `--schedule-demo` | every output parsed as JSON |
| `./showcase.exe --plan 4 2 2` / `4 2 4` / `2 1 1` | 2 / 4 / 1 rows |
| `./showcase.exe --probe` | `Gateway probe HTTP 200` |
| `--studio`, `--studio-plan`, `--resume-check`, `--smoke`, `--workshop`, `--workshop-register`, `--sync-plan`, `--sync-changes` without credentials | exit 2 |
| `./bdiscord.exe slash ping` (dry run, stub token) | `pong from Blood` message data |

New coverage in this pass:

- Public `slash_answer` with the 0.8.0 signature, called from another package (`apps/hello`)
  with only `Env`, `http.Client` and `Clock` provided.
- Deferred built-in commands use the run's shared worker book; a bot-wide cooldown does not
  suppress interaction callbacks; duplicate interactions are counted once and answered once.
- Every `RunReport.delivery` counter (`acknowledgements_*`, `deliveries_*`, `rate_limited`,
  `queue_saturated`, `expired_jobs`, `duplicate_interactions`), the local-suppression versus
  HTTP 429 distinction, preservation through `merge_worker_failure` and the absence of ids,
  tokens or payloads in the snapshot.
- Pager buttons are handled before module routes and observers are not notified; an expired
  panel answers privately; panels outlive module removal and RESUMED but not a replacement
  READY; capacity recycles expired slots; interleaved owner and stranger clicks stay consistent.

The live production recovery record below was produced on `a5824e4`. Gateway reconnect code and
recovery metrics are unchanged since then; the changes here only add counters, the restored
public wrapper and a CLI dry-run command.

## 0.9.0 preview candidate · Windows x86-64 and live production recovery

Blood 0.0.22, Windows x64, branch `review/0.9.0` (candidate `7c71112` plus the review fix
`a5824e4`). `blood check` passed, `blood lint` reported 0 findings and the native suite executed
227 tests with 227 passes (226 from the candidate plus 1 regression test for the review fix; the
206 cases from 0.8.0 remain). Both development builds succeeded (`bdiscord.exe` 5,002,240 B,
`showcase.exe` 4,341,760 B). `bdiscord --version` reports 0.9.0.

| Command | Result |
| --- | --- |
| `blood check apps/bdiscord apps/hello` | `ok: check` |
| `blood lint apps/bdiscord apps/hello` | `ok: 0 lint findings` |
| `blood test --engine native apps/bdiscord apps/hello` | `picked=227 executed=227 passed=227 failed=0 skipped=0 refused=0` |
| `./showcase.exe --studio-demo` | valid JSON: `first`, `next` (Previous revealed), `denied` (private), `form` (2 inputs), `thanks` (private score) |
| `./showcase.exe --studio-schema` | valid JSON: `handbook` with optional `brief`, `feedback` |
| `./showcase.exe --extension-demo` | valid JSON, only the replacement reminder |
| `./showcase.exe --demo`, `--workshop-demo`, `--workshop-schema`, `--schedule-demo` | valid JSON |
| `./showcase.exe --plan 4 2 2` / `4 2 4` / `2 1 1` | 2 / 4 / 1 rows |
| `./showcase.exe --probe` | `Gateway probe HTTP 200` |
| `--studio`, `--studio-plan`, `--resume-check` without credentials | exit 2 |

### Live production recovery (RESUME) — PASS

Run with an isolated test bot and no other listener through a local hidden-input launcher
(`showcase.exe --resume-check`, shipped `listen_loop`, commit `a5824e4`). Sanitized counters:

```
connections=2 ready=1 acks=4 interrupted=true resume_sent=1 resumed=1 recovery_acks=2 close=close_requested completion=completed
exit=0
```

| Check | Result |
| --- | --- |
| Gateway READY before the interruption | PASS (`ready=1`) |
| Two or more acknowledged heartbeats before the interruption | PASS (`acks=4`) |
| The diagnostic interrupted its own socket once | PASS (`interrupted=true`) |
| RESUME frame written on the reconnect | PASS (`resume_sent=1`) |
| `RESUMED` received on that connection (not a fresh READY) | PASS (`resumed=1`) |
| Post-recovery heartbeat acknowledgement | PASS (`recovery_acks=2`) |
| Run completed | PASS (`completion=completed`) |
| Exit status | PASS (`exit=0`) |
| WebSocket close handshake | UNVERIFIED |

This is the **production** Gateway loop (`listen_loop`, the code shipped in `bdiscord`), not the
separate reconnection test loop used in 0.8.0. The 0.8.0 record (controlled socket interruption and
RESUMED through a test loop over `GatewaySession` + `http.WsConn`) applies to 0.8.0 only.

`close=close_requested` means a 1000 close frame was requested. The WebSocket close handshake
remains **UNVERIFIED**: `http.WsConn.close` returns no status.

Not verified live in 0.9: multi-sharding, live worker rate limits, the Studio live modes
(`--studio`, `--studio-plan`) and moderation paths.

## 0.9.0 candidate · Linux x86-64

Blood 0.0.22 on fresh source copies. Check passed, lint reported zero findings, and the native suite executed 226 tests with 226 passes, zero skips, refusals or failures. The previous 206 cases remain, with the worker test fixtures updated for the shared provider. Both development builds succeeded. The CLI reports 0.9.0.

```sh
blood check apps/bdiscord apps/hello
blood lint apps/bdiscord apps/hello
blood test --engine native apps/bdiscord apps/hello
blood build --dev apps/bdiscord -o bdiscord
blood build --dev apps/hello -o showcase
./bdiscord --version
./showcase --studio-demo
./showcase --studio-schema
./showcase --extension-demo
```

Studio, extension, workshop, schedule and original showcase demo outputs parsed as JSON. Shard plans produced 2, 4 and 1 rows for the previous three scenarios. Studio, Studio plan, resume check, smoke, workshop, workshop registration, sync plan and sync changes exited 2 without credentials.

The public probe failed at DNS before HTTP. This Linux record claims no authenticated tests, Windows builds or production-loop reconnect results; see the Windows and live production recovery record above. All Windows and Discord records below refer to earlier versions. See [how to verify recovery](STUDIO.md).


## 0.8.0 preview candidate · Windows x86-64 (review verification)

Blood 0.0.22, Windows x64, branch `review/0.8.0`. Check passed, zero lint findings, 206 native
tests passed with zero failed, skipped or refused (150 from 0.7.0, 21 from the 0.8.0 candidate,
12 review regression tests, 3 independent-review regression tests, 19 interaction-callback
regression tests and 1 close-reporting regression test). Both development builds succeeded.

| Command | Result |
| --- | --- |
| `blood check apps/bdiscord apps/hello` | `ok: check` |
| `blood lint apps/bdiscord apps/hello` | `ok: 0 lint findings` |
| `blood test --engine native apps/bdiscord apps/hello` | `picked=206 executed=206 passed=206 failed=0 skipped=0 refused=0` |
| `blood build --dev apps/bdiscord -o bdiscord` | ok (`bdiscord.exe` 4943872 B) |
| `blood build --dev apps/hello -o showcase` | ok (`showcase.exe` 4240384 B) |
| `./bdiscord.exe --help` | usage text, exit 0 |
| `./showcase.exe --demo` | valid Components V2 JSON (`flags` 32768), exit 0 |
| `./showcase.exe --workshop-schema` | one command `notice` with `default_member_permissions` `8192` and a required `message` option (type 3, `max_length` 1500) |
| `./showcase.exe --workshop-demo` | five keys: private denial, embed with author and `notice:read:v1` button, 25-second private wait, private acknowledgement, reopened payload equal to the published one, mentions suppressed |
| `./showcase.exe --schedule-demo` | reminder message data with `allowed_mentions` `{"parse":[]}`, exit 0 |
| `./showcase.exe --plan 4 2 2` | 2 rows on stderr, exit 0 |
| `./showcase.exe --plan 4 2 4` | 4 rows on stderr, exit 0 |
| `./showcase.exe --plan 2 1 1` | 1 row on stderr, exit 0 |
| `./showcase.exe --probe` | `Gateway probe HTTP 200`, exit 0 |
| `./showcase.exe --sync-plan` and `--sync-changes` without credentials | exit 2 |
| `./showcase.exe --workshop` and `--workshop-register` without credentials | exit 2 |
| `./showcase.exe --smoke` without credentials | exit 2 |

Defects found during review and fixed:

- `Schedule.tick` used `due_ms == std.u64.MAX` as the removal marker for a fired one-shot reminder
  and then dropped every reminder carrying that value. A reminder configured with a deadline of
  `u64.MAX` was therefore deleted as soon as any other reminder fired. The tick now records the
  finished indices in a list and rebuilds the schedule without them, so a configured deadline is
  never used as a sentinel.
- `Client.sync_guild` treated a remote command whose `options` value was malformed (a string
  instead of an array, or a malformed nested option) as a schema difference and wrote an update.
  `valid_remote_options` now validates the remote option tree (array shape, at most 25 options,
  nesting depth, non-empty name and description, numeric type, boolean `required`/`autocomplete`,
  array `choices`/`channel_types`) before planning any write and returns `malformed remote
  command` without issuing a POST. This is structural validation, not a full Discord schema
  validator.
- The sequential HTTP test provider kept its last default reply when the queue emptied, so an
  unexpected extra request silently returned the previous reply. `SeqHttpClient` now installs a
  transport error for unscripted requests in `open` and `execute_all` (test fixture only).
- An interaction handler returning an empty `Reply {}` reached the empty-data early return in
  `enqueue`: the interaction got no acknowledgement while the cooldown slot had already been
  written. `dispatch_at` now validates an interaction reply against the interaction that produced
  it before committing a cooldown slot (`reply_valid_for`). Discord callback compatibility:
  callback types 4 and 5 answer any interaction; update callbacks 6 and 7 edit the source message,
  so they need a component interaction or a modal submission that carries a source message; 9
  opens a modal and cannot answer a modal submission; autocomplete answers only 8 with a valid
  `choices` array of at most 25 entries (each with a name and a string or number value); callback
  data must be one JSON object, so malformed JSON is rejected. An invalid reply returns one safe
  ephemeral fallback through the failure hook (`handler`/`empty_reply`) and consumes no cooldown;
  deferred 5 and 6 may omit `data`; intentional silent non-interaction handlers still send
  nothing; an invalid reply is acknowledged once across duplicate deliveries.
- `RunReport` gained `close` (`CLOSE_NONE`, `CLOSE_ABORTED`, `CLOSE_REQUESTED`) so a completed run
  is never confused with a confirmed WebSocket close handshake: `http.WsConn.close` returns no
  status, so a graceful run records only that a 1000 close frame was requested. `merge_worker_failure`
  preserves it.

Review regression tests (43): far-future reminder survives another reminder firing; the default
dispatch table bounds at 4,096 active keys and recovers at expiry; a backwards timestamp cannot
bypass an active cooldown; slash and component routes may share a key; parent command permission
denies autocomplete until granted; the gateway queue denies a module command before the handler
and replies privately once; sync detects reordered options; a re-plan after a failed apply lists
only the remaining differences; sequential sync writes stop at the first failed POST with one
confirmed write, no third POST and a re-plan that lists only the remaining commands; a transport
failure after a confirmed write stops sync and reports it; a stable button route answers again
after the client is recreated; channel cooldown is shared by the channel and isolated across
channels and guilds; malformed remote options cause no write; an exhausted sequential reply queue
answers with a transport error instead of replaying success; a malformed nested remote option
blocks every pending write; empty interaction replies get one safe ephemeral fallback without
consuming a cooldown; deferred callbacks 5 and 6 may omit data; silent non-interaction handlers
stay silent; autocomplete keeps its choices requirement; an invalid reply is acknowledged once
across duplicate deliveries; slash accepts 4, 5 and 9 but rejects 6 and 7 with or without data;
slash rejects modal callbacks without data and unknown callback kinds; component interactions
accept 4, 5, 6, 7 and 9 and reject 8; modal submissions cannot open another modal; modal
submission updates need a source message (4 and 5 always allowed); autocomplete accepts 8 with
choices up to 25 entries and rejects 26 entries, non-array choices and malformed entries;
malformed JSON callback data is rejected; deferred callbacks omit data only where the context
allows it; an invalid callback kind consumes no cooldown; a deferred component acknowledgement is
queued without a data field; an invalid slash update callback is queued as a private fallback;
a completed run never implies a confirmed close handshake (close field, worker merge).

Sequential HTTP responses for the sync tests come from a project-local, test-only provider in the
test batch (`apps/bdiscord/seq_http_tests.blood`: the `SeqHttpCtrl` queue plus `SeqHttpClient`, a
one-hop `http.Client` layer over `http.Client.Stub`, every declaration `priv`). `*_tests.blood`
files are not part of a production build: `blood build` ignores them while `blood check` and
`blood test` cover them. The vendored `pkg/http` is unchanged.

## 0.8.0 preview candidate · Windows x86-64 live verification (automated)

Run 2026-12-25 with a dedicated test bot in a dedicated test guild through a temporary Blood-only
harness kept outside the repository (hidden token input, token never stored; guild, category and
channel ids not recorded here). Sanitized results: 16 PASS, 0 FAIL, 1 UNVERIFIED, exit code 0.

| Area | Check | Result |
| --- | --- | --- |
| REST | Bot authentication and application id (`GET /users/@me`, bot flag, id equals the app id) | PASS |
| REST | Guild access and channel isolation (channel `guild_id`/`parent_id`, guild channel list) | PASS |
| REST | Embed create, read back and edit in the authorised channel | PASS |
| REST | Dry-run guild sync `create=1 update=0 unchanged=0 written=0` | PASS |
| Production Gateway loop (`Client.run_report`, shipped `listen_loop`) | HELLO, IDENTIFY, READY | PASS |
| Production Gateway loop | 3 heartbeat acknowledgements in 110 seconds | PASS |
| Production Gateway loop | `RunReport` `ok=true`, `established=true`, `completion=completed` | PASS |
| Production Gateway loop | WebSocket close handshake | UNVERIFIED |
| Separate test loop (`GatewaySession` + `http.WsConn`, not the production loop) | Controlled socket interruption | PASS |
| Separate test loop | `RESUMED` dispatch after reconnect (RESUME sent) | PASS |
| Production run | Scheduled reminder delivered, cancelled reminder absent (unique per-run marker) | PASS |
| Offline dispatch | Permission denial is private; channel cooldown wait and expiry | PASS |

Distinctions that matter:

- Production Gateway results: HELLO, IDENTIFY, READY, three heartbeat acknowledgements and
  `RunReport` completion came from the shipped `listen_loop` (`Client.run_report`).
- Production-loop reconnection and RESUME were **not** verified live. The interruption and
  `RESUMED` result came from a separate test loop that drives the production `GatewaySession`
  state machine and `http.WsConn` directly, because the SDK has no transport injection seam.
- Permission and cooldown results are deterministic offline dispatch tests, not live Discord
  permission checks.
- The close handshake stays UNVERIFIED: `http.WsConn.close` returns no status, so the run records
  only that a 1000 close frame was requested (`RunReport.close = close_requested`). Exit code 0
  covers the required checks; the UNVERIFIED line is an optional diagnostic.

## 0.8.0 preview candidate · Windows x86-64 interactive workshop verification

Run 2026-12-25 after the automated run, with the same dedicated test bot and guild, through the
temporary workshop launcher kept outside the repository (hidden token input, token never stored;
ids, usernames and message content not recorded here). Sanitized report: 12 PASS, 0 FAIL, 0 SKIP.

| Check | Result |
| --- | --- |
| Preflight: bot identity and application id, guild/category/channel membership, existing guild commands, `/notice` absent | PASS |
| Single-command registration (`POST` for `/notice` only, no other command touched) | PASS |
| Publish a notice with `/notice message:<text>` | PASS |
| Embed appearance (red Server notice, author, **Got it** button) | PASS |
| Click **Got it** | PASS |
| Private acknowledgement shown only to the clicking user | PASS |
| Second `/notice` inside 30 s answered with the cooldown wait message | PASS |
| `/notice` after the 30 s cooldown publishes | PASS |
| Listener restart | PASS |
| Previously created **Got it** button still answers after the restart | PASS |
| Mentions remain suppressed in the published notice | PASS |
| Cleanup: only the `/notice` command created by the launcher was removed | PASS |

The harness listener dropped interactions outside the authorised guild and channel before
dispatch, so nothing was sent outside the test scope. The harness copies of the workshop guard and
the pre-dispatch filter are not part of the repository.

Not verified live: production-loop reconnection and RESUME, multi-sharding, the repository
showcase registration path (`--workshop-register`), moderation and upload paths.

## 0.8.0 preview candidate · Linux x86-64 (independent review)

Blood 0.0.22 and Clang 19. The reviewed source at `d41a1e4` passed 183 native tests on that host;
after the two fixes it passed 186. Check and lint passed. The original Linux applications built
and the revised showcase built. The native public probe failed at DNS resolution on that host. A
separate HTTPS client verified a scoped bot identity, guild and category, created one
demo-derived embed, read it back, edited it and verified the edit. No authenticated native
Gateway session, command registration, moderation action, live scheduler, button interaction or
reconnect test took place.

## 0.8.0 preview candidate · Linux x86-64

Blood 0.0.22, Clang 19. Check passed, zero lint findings, 171 native tests passed including the original 150. Both development builds succeeded. CLI help and the JSON output from --demo, --workshop-schema, --workshop-demo and --schedule-demo were checked. Shard plans 4 2 2, 4 2 4 and 2 1 1 produced two, four and one row respectively. Without credentials --sync-plan, --sync-changes, --workshop, --workshop-register and --smoke exited with code 2.

The new tests cover module collisions, observer removal, permissions, autocomplete denial, error redaction, actor and channel isolation, capacity recovery, exact expiry, worker delivery deduplication, scheduling under queue pressure and stubbed sync requests. HTTP stubs exercise reads and writes locally.

The public probe stopped at DNS resolution on that host. Windows, authenticated interactions, actual guild writes, reconnect and RESUME remained unverified on that host; the Windows live record above applies to the named run only. The earlier results below apply only to their named versions.

## 0.7.0 · Windows x86-64 (release verification)

Blood 0.0.22, Windows x64, branch `review/0.7.0`.

| Command | Result |
| --- | --- |
| `blood check apps/bdiscord apps/hello` | `ok: check` |
| `blood lint apps/bdiscord apps/hello` | `ok: 0 lint findings` |
| `blood test --engine native apps/bdiscord apps/hello` | 150 picked, 150 executed, 150 passed, 0 failed, 0 skipped, 0 refused |
| `blood build --dev apps/bdiscord -o bdiscord` | ok |
| `blood build --dev apps/hello -o showcase` | ok |
| `./bdiscord.exe --help` | usage lists the CLI commands |
| `./showcase.exe --demo` | valid Components V2 JSON (`flags` 32768, one component) |
| `./showcase.exe --plan 4 2 2` | 2 rows (shards 0-1, bucket 0-1 at 0 ms) |
| `./showcase.exe --plan 4 2 4` | 4 rows (shards 2-3 at 5000 ms) |
| `./showcase.exe --plan 2 1 1` | 1 row (shard 0 at 0 ms) |
| `./showcase.exe --probe` | `Gateway probe HTTP 200` |
| `./bdiscord.exe whoami` without a token | `bdiscord: DISCORD_BOT_TOKEN is not set` (fails closed) |

### Authenticated live verification - PASS

Run with a dedicated test bot in a dedicated test server (Windows x86-64, Blood 0.0.22, native
client; token entered through hidden input and kept only in process memory). No commands were
registered, no messages sent, no uploads, no channel or moderation changes. Bot id, guild id and
credentials are intentionally not recorded here.

| Live check | Result |
| --- | --- |
| Bot authentication (`GET /users/@me`) | PASS |
| Authenticated identity is a bot user | PASS |
| Read-only guild access (`GET /users/@me/guilds` lists the test guild) | PASS |
| Gateway WebSocket connection and HELLO received | PASS |
| IDENTIFY sent (GUILDS intent only) | PASS |
| READY received | PASS |
| Session established (`GatewaySession.established`) | PASS |
| Two heartbeat acknowledgements in 120 seconds | PASS |
| Graceful shutdown (normal close at the time budget) | PASS |
| `RunReport` `completion=completed`, `ok=true`, `fatal=false` | PASS |

The 120 second Gateway run used a minimal Blood-only client: no command handlers, no built-in
responses, GUILDS intent only (`intents` 1).

Still unverified against Discord: reconnection and RESUME after a disconnect, live multi-sharding,
`--sync`, `--upload-demo`, `--audit-count`, `--auto-shards`, file uploads and moderation actions.
Those paths are covered only by the offline state-machine, wire-framing and simulated-HTTP tests
below.

GitHub Actions did not run for this commit (account billing lock); the same commands pass locally
as recorded above.

## 0.7.0 · Windows x86-64 (review fixes)

Blood 0.0.22, Windows x64. `blood check` passed, `blood lint` reported 0 findings, `blood test
--engine native` executed 140 tests with 140 passed and zero failed, skipped or refused (131 from
the maintenance pass plus 9 review regression tests). Both development builds succeeded; `--help`,
JSON `--demo`, `--plan 4 2 2` (2 rows), `--plan 4 2 4` (4 rows) and `--probe` HTTP 200 ran.

Review fixes covered by new tests (9):

- Disconnect semantics: `conn.close(normal)` (1000) is used only for an intentional graceful
  shutdown; missed heartbeat ACK, server-requested reconnect, transport failure, invalid session
  and fatal close all abort the socket without a Close frame (`WsConn.abort`, peer sees 1006), so
  Discord keeps the session resumable. `GatewaySession.close_reason` records the reason and
  `closes_normally(reason)` is the production decision. A 1000/1001 close from the server now
  invalidates the resumable session like 4007/4009.
- Fatal shard retry classification: fatal close codes (4004, 4010-4014) set `fatal`/`fatal_code`
  on `GatewaySession` and `RunReport`; `RunReport.retryable()`, `should_retry` and
  `gate_should_retry` decide retries from structured flags (never from log text); local
  configuration errors are `invalid` and not retried.
- Budget refresh race: `StartGate.generation` is bumped by every reservation and accepted refresh;
  `refresh(shard_count, body, expected_generation)` refuses stale or out-of-order responses;
  `gate_generation(gate)` captures the generation before the discovery request.
- Rate book merge: `RateBook.absorb(a, b, now_ms)` keeps the later global and per-bucket
  deadlines, never overwrites a live local route mapping, and only fills a missing route mapping
  when no local direct deadline would be shadowed; `Rest.adopt` merges instead of replacing and
  needs the clock.

## 0.7.0 · Windows x86-64 (final stabilization pass)

Blood 0.0.22, Windows x64. `blood check` passed, `blood lint` reported 0 findings, `blood test
--engine native` executed 150 tests: 150 passed, zero failed, skipped or refused (146 from the
earlier passes plus 4 regression tests). Both development builds succeeded; `--help`, JSON
`--demo`, `--plan 4 2 2` (2 rows), `--plan 4 2 4` (4 rows) and `--probe` HTTP 200 ran.

Final stabilization fixes covered by new tests (4):

- Disconnect classification: `exit_disconnect(cause)` maps a loop exit cause to a disconnect
  reason. Only the empty cause (the loop reached its time budget with no failure) is graceful;
  `heartbeat_send_failed`, `identify_budget`, `transport`, `timeout`, `missed_ack`,
  `server_reconnect`, `invalid_session` and `fatal` all abort the socket. Every break in
  `listen_loop` now records a cause before the close decision (the server-requested heartbeat
  send failure and the IDENTIFY budget exhaustion previously left it empty and closed 1000).
- IDENTIFY cooldown exhaustion: when `identify_after >= deadline` the loop sets
  `transport_exhausted` before breaking, so an established session classifies as
  `transport_exhausted`, a run that never established stays `startup_failed`, and intentional
  completion remains `completed` (tested separately).
- Local deadline expiration: `RateBook.deadlines` uses `ttl_ms: 0`, so the expiry is the entry
  value. `absorb` prunes elapsed local deadlines (`prune_deadlines`) and counts active deadlines
  by value (`live_deadlines`) before capacity checks: 256 expired local deadlines free capacity
  for a valid incoming cooldown, mixed active/expired caches keep every active cooldown and drop
  the expired ones, an expired direct-route cooldown no longer blocks a valid incoming route
  mapping, and genuinely active cooldowns are preserved (later incoming deadline wins, shorter is
  ignored).

## 0.7.0 · Windows x86-64 (second review pass)

Blood 0.0.22, Windows x64. `blood check` passed, `blood lint` reported 0 findings, `blood test
--engine native` executed 146 tests: 146 passed, zero failed, skipped or refused (140 from the
earlier passes plus 6 regression tests). Both development builds succeeded; `--help`, JSON
`--demo`, `--plan 4 2 2` (2 rows), `--plan 4 2 4` (4 rows) and `--probe` HTTP 200 ran.

Second review fixes covered by new tests (6):

- Run completion semantics: `GatewaySession.established` is set only when a READY or RESUMED
  dispatch arrives. `run_completion(RunSignals)` classifies a run as `completed` (the time budget
  elapsed with an established session), `startup_failed` (never established: repeated dial or
  HELLO failures, or an IDENTIFY permit never obtained), `transport_exhausted` (established, but
  reconnect backoff or the IDENTIFY budget ran out before the deadline), `cancelled` or `fatal`.
  `outcome_report` derives `ok` from the completion, so a run that never reached READY cannot
  report success. The launcher reports a cancelled start delay as `RunReport.cancelled()`.
- Worker failure merge: `merge_worker_failure(outcome, WorkerStatus { acks_failed, sends_failed })`
  preserves `fatal`, `fatal_code`, `invalid`, `established` and `completion` (a completed run
  becomes `worker_failed`), appends the worker diagnostics to the transcript and keeps `ok` false,
  so a simultaneous worker failure cannot turn a fatal Gateway failure into a retryable one.
- Rate book expiration: `RateBook.absorb` drops incoming route mappings that are expired at
  `now_ms` (exact TTL boundary: live at `expires_ms - 1`, expired at `expires_ms`), skips elapsed
  deadlines and elapsed global deadlines, and never evicts an active local mapping or cooldown
  from a full cache.

## 0.7.0 · Windows x86-64 (maintenance pass)

Blood 0.0.22, Windows x64. `blood check` passed, `blood lint` reported 0 findings, `blood test
--engine native` executed 131 tests with 131 passed and zero failed, skipped or refused (109
candidate + 2 earlier regression tests + 20 new: 7 Gateway session, 5 shard coordination,
2 shared rate books, 6 stability). Both development builds succeeded.

| Command | Result |
| --- | --- |
| `./bdiscord.exe --help` | usage text, exit 0 |
| `./showcase.exe --demo` | valid Components V2 JSON, exit 0 |
| `./showcase.exe --plan 4 2 2` | 2 rows, exit 0 |
| `./showcase.exe --plan 4 2 4` | 4 rows, exit 0 |
| `./showcase.exe --probe` | `Gateway probe HTTP 200`, exit 0 |

Changes in this pass:

- `GatewaySession` (session.blood) now holds all Gateway protocol state; `listen_loop` only does
  WebSocket I/O. Deterministic tests drive HELLO timeout, duplicate/invalid HELLO, IDENTIFY vs
  RESUME (no permit on resume), missing heartbeat ACK, server-requested heartbeat, sequence and
  duplicate dispatch rejection, invalid session, close codes 4007/4009/fatal, backoff schedule
  and per-connection reset.
- Zero-concurrency is normalized to one bucket in `SessionStartLimit.parse`, consistent with
  `StartGate.new`, `session_start_plan` and `Discovery.parse`.
- Safe budget refresh (`StartGate.refresh`, `refresh_gate`) and bounded failed-shard recovery
  (`StartGate.may_retry`, `gate_may_retry`, `MAX_SHARD_ATTEMPTS = 2`); `--auto-shards` refreshes
  the budget from a fresh discovery payload before one recovery attempt.
- Shared rate-limit coordination by snapshot merge: `Rest.book`, `RateBook.absorb`, `Rest.adopt`,
  `RateBook.global_waiting`. `Rest` keeps its value semantics (a linear `Shared<Mutex<...>>`
  inside `Rest` would change its copy behaviour).
- Stability: bounded caches (GET cache cap 128, display-name cache cap 256, eviction of the oldest
  entry), `StreamState.sweep` releases 200 expired collectors without another event, bounded
  interaction dedupe window (cap), non-blocking `try_send` saturation for the work queues.
- Measurements on this host: 200 000 `MESSAGE_CREATE` ingests took ~222 ms more than an empty
  loop (~1.1 us/event including JSON event extraction, cache lookups and collector matching).

Not verified: no authenticated Gateway session, registration, upload or moderation; the loop's
WebSocket transport is still exercised only by the wire tests; blocking channel helpers
(`acquire_identify`, `refresh_gate`, `gate_may_retry`) need VM fibers and are covered only through
their pure `StartGate` counterparts.

## 0.7.0 · Linux x86-64

Blood 0.0.22 and Clang 19. Check passed, lint reported zero findings, and 109 native tests passed with no skips or refusals. Both development builds succeeded. The CLI help, JSON demo and offline plans for 4 shards with budgets of 2 and 4 succeeded. The automatic launcher rejected a missing token.

The public HTTPS probe stopped at DNS resolution in the build environment. No authenticated sessions were started. The wire test sends an HTTP upgrade and fragmented frames through the native WebSocket parser in memory. It does not run the live socket loop. Windows builds, actual Discord command registration, multi-shard operation, uploads and audit access still require separate verification.

## 0.7.0 · Windows x86-64

Blood 0.0.22, Windows x64. `blood check apps/bdiscord apps/hello` passed, `blood lint` reported zero
findings, `blood test --engine native apps/bdiscord apps/hello` executed 111 tests with 111 passed and
zero failed, skipped or refused (109 from the candidate plus 2 regression tests for the fix below).
Both development builds succeeded (`bdiscord.exe`, `showcase.exe`).

| Command | Result |
| --- | --- |
| `./bdiscord.exe --help` | usage text, exit 0 |
| `./showcase.exe --demo` | valid Components V2 JSON (`flags` 32768, 1 component), exit 0 |
| `./showcase.exe --plan 4 2 2` | 2 rows: shards 0-1 at 0 ms, exit 0 |
| `./showcase.exe --plan 4 2 4` | 4 rows: shards 0-1 at 0 ms, shards 2-3 at 5000 ms, exit 0 |
| `./showcase.exe --probe` | `Gateway probe HTTP 200`, exit 0 (native DNS, TLS with certificate validation, HTTP) |

`--probe` returning HTTP 200 only shows the public Gateway endpoint is reachable; no authenticated
session was started and no live Discord credentials were used.

Defect found during review and fixed: `StartGate.new` built zero concurrency slots when
`max_concurrency` was 0, so no shard could ever acquire an IDENTIFY permit (while
`session_start_plan` and `SessionStartLimit.parse` treat 0 as 1). `StartGate.new` now clamps to at
least one bucket; `start gate treats zero concurrency as one bucket` and
`gateway opcodes reject strings and negative numbers` are the two regression tests.

## 0.6.1 preview candidate · Linux x86-64

Blood 0.0.22 and Clang 19. Type check passed, lint reported zero findings, and all 98 native tests passed with none skipped or refused. Both development builds succeeded. CLI help, the offline Components V2 demo and the 4/2/2 shard plan ran. The previous source passed 89 tests. Nine new tests cover interaction validation, permission context, expiration, cache refresh and retry behavior. Two previous tests now expect cache invalidation on new messages and READY.

The native public Gateway probe reported a DNS failure. Host name resolution also failed in the test environment. A separate REST client verified bot identity, channel scope, cursor pagination and sending, editing and reading back a version of the demo panel with disabled buttons. This does not establish live native Gateway or interaction behavior.

## 0.6.1 preview candidate · Windows x86-64

Blood 0.0.22, Windows x64. `blood check apps/bdiscord apps/hello` passed, `blood lint` reported zero
findings, `blood test --engine native apps/bdiscord apps/hello` executed 98 tests with 98 passed and
zero failed, skipped or refused (89 from 0.6.0 plus the nine 0.6.1 tests). Both development builds
succeeded (`bdiscord.exe`, `showcase.exe`).

| Command | Result |
| --- | --- |
| `./showcase.exe --demo` | Components V2 panel JSON, exit 0 |
| `./showcase.exe --probe` | `Gateway probe HTTP 200`, exit 0 (native DNS, TLS with certificate validation, HTTP) |
| `./showcase.exe --plan 4 2 2` | `shard 0 bucket 0 at 0 ms` / `shard 1 bucket 1 at 0 ms`, exit 0 |

Cache invalidation cost on this host: `invalidates_rest_cache` is a short string comparison chain; a
100M-call loop took about 0.8 s more than an empty loop (~8 ns per event), and the epoch bump is one
integer increment. `Rest.sync_epoch` clears the local cache only when the epoch changed, so any
number of gateway events between two syncs costs one clear (at most 128 entries). The tradeoff is
cache lifetime, not CPU: a client that syncs before each cached read in a busy channel will miss more
often (documented in MIGRATION.md).


## 0.6.0 preview · Windows x86-64

Blood 0.0.22, Windows x64. `blood check apps/bdiscord apps/hello` passed, `blood lint` reported
zero findings, `blood test --engine native apps/bdiscord apps/hello` executed 89 tests with 89
passed and zero failed, skipped or refused. Both development builds succeeded
(`bdiscord.exe`, `showcase.exe`).

Runtime checks after the final edits:

| Command | Result |
| --- | --- |
| `./showcase.exe --demo` | Components V2 panel JSON, exit 0 |
| `./showcase.exe --probe` | `Gateway probe HTTP 200`, exit 0 (native DNS, TLS with certificate validation, HTTP) |
| `./showcase.exe --plan 4 2 2` | two shard starts within the remaining-session budget, exit 0 |

Four further regression tests (89 total) cover the permission overwrite algorithm (conflicting role
overwrites, role-order independence, member deny over role allow, Administrator bypass,
mismatched guild/member contexts failing closed) and the collector session lifecycle (initial READY
keeps configured collectors, RESUMED keeps them, a replacement READY cancels them, idle sweep
releases expired data without a new event).

The 17 tests added since 0.5.0 cover transport stage labels and a stubbed DNS failure through
`Rest.checked`, permission resolution (@everyone, roles, owner, role hierarchy, channel
overwrites), session-start plan (buckets, 5 s cooldown, session budget, clamping), pagination
(duplicates, stalled cursor, loop guard), collector cancel/complete/sweep without another
message, the Gateway-to-REST cache epoch bridge, expired and saturated work queues, duplicate
interaction delivery, nowait 429 and the retry cap, malformed payloads, autocomplete limits and
READY cache clearing.

Known limitations: no live Discord credentials were used, so Gateway interactions, command
registration and moderation paths remain covered by offline fixtures and HTTP stubs only. There
is no WebSocket test double in `pkg/http`; the Gateway loop is exercised through its real worker
functions (`enqueue`, `respond`, `work`, `callbacks`, `rest_call_nowait`) rather than a fake
socket. Shard session-start coordination is a deterministic planner; each process still runs one
shard and the operator schedules them.

## 0.5.0 preview · Linux x86-64

## 0.4.0 preview verification

Linux x86-64, Blood 0.0.22 and Clang 19. Local check passed. Lint returned zero findings. Native tests executed 51, passed 51, failed 0, skipped 0, refused 0. Both development builds succeeded. The CLI printed help and showcase --demo rendered a Components V2 panel. No live credentials or remote CI used.

The nine additional tests cover the Verify response, actor versus selection, empty selection, observer order, built-in registration, cache invalidation, wire parsing, typed command dispatch and private preview.

All tests are offline and deterministic: payloads, JSON, permissions, purge planning, builders,
cache and dispatch. HTTP-level tests use Blood's HTTP stub; nothing contacts Discord.

```sh
blood test --engine native apps/bdiscord apps/hello
```

Previous 0.3.0 result on Windows x86-64, Blood 0.0.22: **42 passed, 0 failed, 0 skipped, 0 refused**.

- `bdiscord_tests.blood` — payloads, JSON helpers, rate limits, permissions, purge, gateway
  decisions, slash commands.
- `client_tests.blood` — dispatch, events, registration metadata, prefix parsing.
- `builders_tests.blood` — embed/row/modal/panel/slash builders and the cache.
- `apps/hello/main.blood` — the example's modal dispatch.

Tests that touch workers/channels need the native engine (`--engine native`).

## Earlier maintenance record

### Maintenance record - 0.4.0 preview

Compiler: Blood 0.0.22 (blood.exe), Windows x86-64 (Git Bash). Date: 2026-12-25.

### Baseline reproduced before changes

    blood check apps/bdiscord apps/hello                          -> ok: check
    blood lint apps/bdiscord apps/hello                           -> ok: 0 lint findings
    blood test --engine native apps/bdiscord apps/hello           -> picked=51 passed=51 failed=0
    blood build --dev apps/bdiscord -o bdiscord                   -> ok
    blood build --dev apps/hello -o showcase                      -> ok
    ./showcase --demo                                             -> Components V2 panel JSON, exit 0

### Reviewed against the handoff list

1. Verify / Who / selections: `verify_click` returns one private acknowledgement (`flags: 64`) and
   changes no roles; `selected_member` reports the selected snowflake separately from `actor()`;
   `selected_user()` requires exactly one valid snowflake (empty, malformed and multi-value
   selections give `.None`). Wire JSON parsing through `event_from` is covered by tests.
2. Typed slash registration: duplicates, invalid names/descriptions, integer bounds (low > high,
   > 2^53-1), boolean `false` parsing, `default_member_permissions` and runtime denial are tested.
   **Defect found and fixed:** a required option after an optional one was accepted, although
   Discord requires required options first. `SlashBuilder.option_start` now marks the command
   invalid ("required option must come before optional options") and `Client.slash` refuses it.
   Purge: integer option 1..=100, single DELETE for one eligible id, no bulk request for zero,
   ids at or past 14 days excluded (`bulk_eligible`), thread permission `1<<35` registered and
   checked.
3. Gateway worker path: `respond` checks expiry and acknowledgement acceptance before a job is
   admitted to the delivery queue; `work` re-checks expiry and the queue deadline; a failed or
   rejected deferral schedules nothing (stub test). Duplicate interaction ids are tracked
   (bounded, 512, 5 min); queues are bounded at 64 with an explicit "queue full" path; heartbeat
   ACK loss reconnects; backoff is jittered and capped at 10 s; close codes 4007/4009 and a
   non-resumable op 9 clear session, resume URL and sequence so the next hello identifies fresh.
   These are offline fixtures and helper tests - live Gateway behaviour was not exercised.
4. Observers run in registration order before a permitted responder and append to `Event.notes`;
   denied routes return a private error before observers run; unmatched events still reach
   observers. One initial response per interaction is preserved.
5. Rest: cache is per instance (no global state), GET-only, TTL 60 s, cap 128, cleared before any
   write even if the write fails. Tested: reuse, write invalidation, per-instance isolation,
   TTL expiry with stubbed HTTP.
6. Public API addition: `Event.guild_ref()`, `Event.channel_ref()`, `Event.message_ref()` ->
   `Option<GuildRef | ChannelRef | MessageRef>` (listeners.blood), used by `/verify` and the new
   prefix command `!quote` in apps/hello, with invalid-id tests.

### Files changed

- apps/bdiscord/builders.blood - required-before-optional validation
- apps/bdiscord/listeners.blood - GuildRef, ChannelRef, MessageRef and accessors
- apps/bdiscord/client_tests.blood - 4 new tests
- apps/hello/main.blood - refs in verify_click, new `quote` prefix handler and test
- CHANGELOG.md, MIGRATION.md, API.md, API.md, TESTING.md

### Final verification (after changes)

    blood check apps/bdiscord apps/hello                          -> ok: check
    blood lint apps/bdiscord apps/hello                           -> ok: 0 lint findings
    blood test --engine native apps/bdiscord apps/hello           -> picked=55 passed=55 failed=0
    blood build --dev apps/bdiscord -o bdiscord                   -> ok
    blood build --dev apps/hello -o showcase                      -> ok
    ./showcase --demo                                             -> exit 0

### Untested / remaining

- No live Discord connection (no tokens used, no network calls made).
- Windows only; Linux/macOS not run here.
- GitHub Actions not run (account billing lock reported earlier); workflow unchanged.
- Still no sharding, voice, presence, autocomplete, subcommand groups, per-bucket REST scheduler
  or event-driven cache invalidation (see TESTING.md).
