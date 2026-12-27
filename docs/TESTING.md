# Testing

## v0.13.1-preview — security and repository quality hotfix (Windows x86-64)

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
| Fresh consumer lock | `bdiscord 0.13.1`, tag `v0.13.1-preview`, content hash `blake3:52527d13d19392e09c5b8b50b57bc2a66d6074920dfbd4710e666ee8cf948389` |
| Source and Windows archives | fresh extraction verified; SHA-256 checksums verified |
| CI configuration | Workflow updated to Blood 0.0.24 and pinned action commits; GitHub Actions is not currently running for this repository and was not run |
| README presentation | GitHub GFM render reviewed in a browser at 1280×900; relative links, logo path and external badge URLs checked |
| Documentation hygiene | Valid UTF-8, no mojibake or broken relative links; historical reports organized under `docs/history/` |
| Credential hygiene | Current tree and release artifacts scanned for tokens, private identifiers, personal paths and local stores; none found |
| Live verification | Not run; focused 0.13.1 checklist prepared in [LIVE-VERIFICATION.md](LIVE-VERIFICATION.md); requires separate authorization |

The 15 security regression tests cover: module guards on component routes; module middleware and failure handlers on component routes (including preservation of route-level guards and middleware); autocomplete parent checks; autocomplete parent middleware; sticker multipart CR/LF and boundary injection rejection; sticker audit reason header; structured log redaction for key/session/bearer/auth/webhook fields; `RestReply` Show body redaction and bucket sanitization; terminal sanitizer C1/bidi/zero-width/format handling; compacted live transport slot lookup; REST path traversal/control validation (including C1 controls); webhook token character validation; `Rest.get_cached` token-path bypass; bounded collector registration; and observation of every REST rate-limit attempt.

**Not verified for 0.13.1:** live Discord Gateway/REST/interaction behavior, live Linux networking, GitHub Actions execution, voice/DAVE, OAuth2 command permissions, HTTP interaction signature verification and TLS/crypto audit. The 0.13.0-preview live verification record below remains historical; the focused 0.13.1 live verification checklist is prepared in [LIVE-VERIFICATION.md](LIVE-VERIFICATION.md) and requires separate authorization.

## v0.13.0-preview — authorized live verification (Windows x86-64)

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

## v0.13.0-preview — M7/M8 offline verification (Windows x86-64)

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

## Historical verification records

Verification records for 0.12.1 and earlier are preserved in [docs/history/testing-0.4-to-0.12.md](history/testing-0.4-to-0.12.md).
