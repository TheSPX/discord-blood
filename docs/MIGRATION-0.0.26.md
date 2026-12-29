# Blood 0.0.26 compatibility migration and verification

Date: 2026-12-29. Branch: `migration/blood-0.0.26` (isolated worktree from `dee7c6a`). Baseline preserved on `develop/0.16.0` at `dee7c6a` with Blood 0.0.25. No authenticated Discord operations, publication, pushes, release tags, billing changes or upstream compiler changes were performed. This is a migration verification checkpoint; it has not been integrated into `develop/0.16.0` and M6 has not started.

## 1. Toolchain migration

- Downloaded official `blood-0.0.26-windows-x86_64.zip`, `UPGRADE.md`, `api-diff.txt` and `SHA256SUMS.txt` from the `v0.0.26` GitHub release.
- SHA-256 verification matched the release notes and `SHA256SUMS.txt`:
  - `blood-0.0.26-windows-x86_64.zip`: `99ce754484151e748bb0a02d67c5e2889c25ba56f1b1a805a28bc4d96d3f3cbb`
  - `UPGRADE.md`: `0b8aa0b5bac3c93c7c3550a361444dba860bc60936816bb17f07aaf27b014502`
  - `api-diff.txt`: `18cadcf90bf281d384d3d525e2fe5a5cbe29308ec6c487a2bd3aa9a9fef6b2ae`
  - `SHA256SUMS.txt`: `52d9e93dadad7a858957e3ec37fc831cbd6251f8b777c04eb5026dcd41285f61`
- Preserved Blood 0.0.25 at `C:\Users\PC\AppData\Local\Temp\blood-0.0.25` for baseline comparisons; 0.0.26 extracted at `C:\Users\PC\AppData\Local\Temp\blood-0.0.26\extracted`.
- Read the complete release notes, `UPGRADE.md`, `api-diff.txt` (1,752 lines: 544 removed, 197 changed, 807 added) and the installed `to-0.0.26.blood` migration rules.
- Ran `blood pkg update` with 0.0.26: updated 6 locked dependencies (`html`, `http`, `schedule`, `tls`, `tls.io`, `verify`) from `427981f4d5a5` to `5e39bf1df33b` and `http`/`verify` refs to `refs/tags/v0.0.26`. `blood pkg lock` reports `6 verified dependencies`.
- `blood rewrite --to 0.0.26 --from 0.0.25` could not run on this host: the tool requires Linux or macOS on a live filesystem. The migration rules were reviewed manually instead; no source rewrite was required because `blood check`, `blood lint` and the full test suite passed after the lock update.

## 2. Critical compatibility review

| Area | Finding | Evidence / action |
| --- | --- | --- |
| Silent pattern change (`{ CONST }` binds a local) | No SDK code relies on the old shorthand. Audited `match`/`is`/`let`/`catch`/`quote` patterns; all struct/variant patterns use lowercase field bindings or explicit `Variant { field }`. | `blood check`/`lint` clean; full suite passes. |
| HTTP `ClientReactor` and pooling | Existing `http.Client.Reactor` and `http.ClientReactorCtrl` remain compatible; `HttpPoolMetrics.Reactor` still reads `dials`/`reuses`/`idle`/`active`. 0.0.26 adds `ClientReactorConfig.max_in_flight`, `http.Client.ReactorWithTls`, `http.ClientTls.Native`, and changes `ClientReactorCore.submit_{open,read,close}` to fail `ClientError` with `CloseMode`/`Close`/`Cancel`; the SDK does not call `ClientReactorCore` directly. | Existing pooled transport test passes; no SDK change needed. |
| Gateway transport / WebSocket | `http.WsConn` connect/next_event/send_text API remains compatible. `WsDialConfig`/`WsClientConfig` expose no WebSocket compression negotiation field; compression remains unsupported. Gateway reliability, heartbeat priority, RESUME, session budgets and rate limiting are unchanged. | Existing transport/session tests pass; `docs/GATEWAY-EVENT-COVERAGE.md` updated for partial message updates. |
| TLS provider changes | `std.sys.TlsRoots` still works for existing `http.Client.Reactor`/`ClientFetch` paths. 0.0.26 adds `tls.Tls`, `crypto.Crypto`, `tls.openssl.Live`, `crypto.openssl.Live`, `http.ClientTls.Native` and `http.Client.ReactorWithTls`; these are additive and not required by the SDK. | Existing TLS-root/stub tests pass; no live TLS verification performed. |
| JSON parsing/serialization | `decode_json` uses `std.json.decode_value_bytes`; 0.0.26 `Pull` rejects fused tails. Existing JSON/model tests pass; added consumer regression asserting `decode_json("{\"a\":1} trailing").is_err()`. | Full suite and consumer tests pass. |
| Journal persistence and hashing | State backend uses `std.hash.crc32`, not `wyhash`/`WyHash`, so the 0.0.26 wyhash digest change does not affect persisted state. Synthetic state created by a 0.0.25 writer (journal snapshot + manifest + v1 file) was loaded, read, updated and re-read under 0.0.26. | Added `migration v0.0.25 persisted state loads and updates under 0.0.26` with exact 0.0.25 bytes; also verified with an external 0.0.25 writer/0.0.26 reader pair. |
| Async logging, workers and cancellation | Existing async logging/worker tests pass. 0.0.26 adds `Task.is_finished` and adds `std.Storable` bounds to 13 generic functions; `std.Storable` excludes capture-free `fn(...)` pointers, `CancelToken`, `ScopeFrame`, `Task` and `BorrowedFd`. | Full suite passes; no SDK source change needed. |
| Credentials and redaction | Existing redaction tests pass. 0.0.26 adds redacted `std.crypto` JSON/`Show`; SDK redaction remains unchanged. Doctor/consumer tests confirm secrets are not printed. | Full suite and consumer tests pass. |
| CLI simulator, collectors, event dispatch | All simulator/collector/dispatch tests pass. Found and fixed a cache consistency gap: partial `MESSAGE_UPDATE` payloads previously replaced the cached message snapshot and lost omitted fields. The cache now shallow-merges updates into the existing snapshot. | Added `migration partial gateway updates preserve cached fields`; full suite passes. |
| Package capabilities/dependencies | 0.0.26 rejects undeclared package references. The SDK, CLI and workspace examples already declare their direct deps. The separate standalone bot copy referenced `http` directly without declaring it; the migration copy added `Dep { name: "http", source: .Blood, caps: [...] }` and removed the conflicting `Grant { via: ["bdiscord", "http"], ... }`. | Bot copy check/lint/tests/build pass after manifest update. |
| Dependency `entry` is not a root | 0.0.26 no longer treats a dependency's `entry` as a program root. Consumer package now runs its own 4 tests (plus 4 new consumer-owned tests = 8/8); the 4 dependency tests previously counted in its 8 are covered by the SDK suite. Standalone bot runs its 67 own tests; the 4 dependency tests previously counted in its 71 are covered by the SDK suite. | SDK suite 713/713 includes those dependency tests. |

## 3. M4-M5.1 follow-up review

Added `apps/bdiscord/migration_v016_tests.blood` (6 tests):

- `migration v0.0.25 persisted state loads and updates under 0.0.26` — exact 0.0.25 journal snapshot/manifest and v1 file bytes load, update and rehydrate under 0.0.26.
- `migration partial gateway updates preserve cached fields` — partial `GUILD_UPDATE` preserves cached channels/roles/members; partial `MESSAGE_UPDATE` merges content while preserving author/timestamp; delete removes the cached message.
- `migration malformed and unknown gateway events fail safely` — unknown events retain payload; malformed interaction returns `None`; malformed message/chunk/guild events do not poison caches.
- `migration collector idle expiry cleanup and selective cancellation` — idle expiry, `sweep` release, selective `cancel_collectors` and cancel-all cleanup.
- `migration interaction session rejects wrong channel and expired access` — user/guild/channel binding and expiry.
- `migration simulator stays offline and credential-safe` — slash/script simulation without network services and doctor output without secret values.

The partial `MESSAGE_UPDATE` cache merge is the only functional SDK change required by this migration review.

## 4. New toolchain opportunities (evidence-backed)

- **Derive-based command declarations:** the isolated 0.0.25 experiment was rerun under 0.0.26 and passed `1/1`. Struct and function `@deriver` declarations still emit metadata functions (`Trait_for_<name>`); 0.0.26 adds `Field.may_borrow`, requires `NameAttrs.text`, and rejects phantom-generic derives, but adds no command-specific derive. Still feasible, still requires a new attribute schema/compiler-coupled deriver; not implemented.
- **Handler ergonomics and effectful callbacks:** 0.0.26 adds `Task.is_finished` and `std.Storable` bounds on generic callback/trait functions. No new callback/effectful-handler feature was added; the new bounds are more restrictive for generic callbacks.
- **Portable and shareable function pointers:** no new portable function-pointer feature. `std.Storable` explicitly excludes capture-free `fn(...)` pointers, `CancelToken`, `ScopeFrame`, `Task` and `BorrowedFd`, so portable/shareable function-pointer support is more constrained, not improved.
- **HTTP connection pooling and cancellation:** `ClientReactorConfig.max_in_flight` (with `with_max_in_flight`), `http.Client.ReactorWithTls`, `http.ClientTls.Native`, and `ClientReactorCore` `CloseMode`/`Close`/`Cancel` are new. Existing `http.Client.Reactor`/`ClientReactorCtrl` compatibility is preserved; these are future opportunities, not adopted in this migration.
- **Gateway compression:** 0.0.26 adds `brotli` and keeps deflate/gzip, but `http.WsConn`, `WsDialConfig` and `WsClientConfig` expose no WebSocket compression negotiation. Gateway compression remains unsupported.
- **Generated documentation:** `blood map --sig --docs --json` works in both 0.0.25 and 0.0.26. 0.0.26 output adds a `module` field and fully qualified names (for example `bdiscord.Client.register`), which is useful for a generated API reference. No docs-site generator was added.
- **Optional voice integration:** 0.0.26 adds `crypto.Crypto` (AES-GCM, Ed25519, Argon2, HMAC, PBKDF2), `tls.Tls`, and OpenSSL-backed layers. There is still no Opus/DAVE/MLS or voice transport in the SDK; optional voice remains a separate package/FFI effort.

## 5. Verification

| Check | Result |
| --- | --- |
| `blood check` SDK/CLI/hello/bench packages + `examples/commands-tour` | `ok: check` |
| `blood lint` same packages | `0 lint findings` |
| `blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello` | `picked=713 executed=713 passed=713 failed=0 skipped=0 refused=0` (707 baseline preserved + 6 migration/follow-up tests) |
| CLI/showcase builds | `bdiscord 0.15.0`; `showcase --demo` exit 0 |
| Simulator/CLI | `try ping/echo/button`, `try --script-file`, `inspect`, `doctor` verified; no credential values printed |
| Offline example | `examples/commands-tour` check/run exit 0 |
| Independent consumer | Candidate tag `v0.16.0-migration-0.0.26-candidate`: check ok, lint 0, **8/8** consumer tests, build ok, run ok, `try`/`inspect`/`doctor` verified |
| Standalone bot | Copy against candidate tag with direct `http` dep: check ok, lint 0, **67/67** bot-owned tests, build ok; the 4 dependency tests previously counted in 71 are in the SDK 713 suite |
| Benchmarks | **55/55 preserved**; alternating 3-pair comparison: pair medians **-0.28%**, **+3.22%**, **+2.67%**; 3-run per-benchmark median **+5.51%** (17 faster, 38 slower) with host variance visible; allocations and heap bytes unchanged on all 55; targeted reruns of outliers did not reproduce a consistent regression |
| Memory | Benchmark median RSS 4,411,392 -> 4,444,160 bytes (+0.7%); max RSS 12,218,368 -> 12,234,752 (+0.1%); max peak RSS 26,091,520 -> 26,116,096 (+0.1%) |
| Executable sizes | `bdiscord.exe` 6,161,408 -> 5,745,152 (-6.76%); `showcase.exe` 5,121,536 -> 4,738,048 (-7.49%); consumer 2,036,736 -> 1,964,544 (-3.54%); bot 7,093,248 -> 6,695,936 (-5.60%) |
| Build times (3-run median, incremental) | CLI 1,841.0 -> 1,961.3 ms (+6.53%); showcase 4,462.1 -> 2,981.9 ms (-33.17%); host variance visible, no reproducible regression |
| Live verification | Not performed; no authenticated Discord operations |
| Linux verification | Not possible in this environment; live Linux networking remains unverified |

Raw benchmark JSON: [`performance-baseline-0.16.0-migration-0.0.25-baseline.json`](performance-baseline-0.16.0-migration-0.0.25-baseline.json) and [`performance-baseline-0.16.0-migration-0.0.26-candidate.json`](performance-baseline-0.16.0-migration-0.0.26-candidate.json).

## 6. Limitations and status

- `blood rewrite` is unavailable on Windows; migration rules were reviewed manually.
- No Linux, live Discord, authenticated, publication, push, release-tag, billing or upstream compiler work was performed.
- The migration branch is isolated and committed locally; it has not been integrated into `develop/0.16.0` and M6 has not started.
