# Discord Blood v0.13.2-preview — Blood 0.0.25 Toolchain Compatibility

> **Status:** published as the `v0.13.2-preview` GitHub pre-release on top of `v0.13.1-preview`. Focused live verification passed on Windows x86-64 with Blood 0.0.25. See [Verification](#verification) and [Known limitations](#known-limitations).

Discord Blood is a Discord SDK and bot CLI written entirely in Blood. Version 0.13.2-preview is a focused toolchain compatibility release on top of `v0.13.1-preview`.

## Toolchain compatibility

- Upgraded the workspace dependency lock to Blood 0.0.25 (`#02fef4fd`, store vintage `#e480e909`).
- `blood pkg update` updated six dependency commits and two refs to the v0.0.25 release commit `427981f4d5a53da52eaa1f70b75170bd23c2de46`; all official package content hashes are unchanged.
- Updated current toolchain requirements and CI download references from Blood 0.0.24 to Blood 0.0.25.
- Blood 0.0.24 remains available for comparison.
- No SDK source/API changes, no new features, no dependency content changes and no standalone bot changes.

## Compatibility findings

- Blood 0.0.25 release notes describe a targeted patch release with no new breaking changes; `api-diff.txt` reports 0 removed, 0 changed and 0 added APIs.
- Blood 0.0.25 rejects the old v0.0.24 workspace lock before compilation (`package.lock` ref-pin rule); `blood pkg update` is required.
- The unchanged SDK source passes all 507 tests under Blood 0.0.25 once the lock is updated.
- Known function-pointer limitations remain: stored handlers cannot carry `needs`/`fails`, function pointers are not `Portable`/`Shareable`, `StateStore` remains in-memory and no new concurrency primitives were added.

## Verification

- `blood check apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench`: ok
- `blood lint apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench`: 0 findings
- `blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello`: **507/507** passing
- CLI build ok (`bdiscord 0.13.2`); showcase build ok (`showcase --demo` exit 0; `showcase --plan 4 2 4` printed four shard rows)
- 12 offline CLI demonstrations produced identical output to Blood 0.0.24
- Fresh consumer from the published tag with Blood 0.0.25: 6 verified dependencies; check ok; lint 0 findings; tests 5/5; build ok; run without token exits 2
- Fresh consumer lock: `bdiscord 0.13.2`, tag `v0.13.2-preview`, content hash `blake3:3da14194c903a925c7a188e9711fa4d1d4669c8c636fadf85364ccbd9f014860`
- Published source and Windows archives and SHA-256 checksums verified; fresh extraction passed check, lint, 507/507 tests and both builds
- Blood 0.0.25 Windows x86-64 archive SHA-256 `5a1b0c39c73243f5371d05e60f9f9880255f1d8e3b5069a86c4c77f4bf81b914` verified against the official release checksums
- Focused live verification on Windows x86-64 with Blood 0.0.25:
  - 5-minute Gateway stability PASS: `connections=1 ready=1 acks=7 interrupted=false resume_sent=0 resumed=0 close=close_requested completion=stopped`; delivery failures 0; `rate_limited=0`; unfinished 0/0; tasks `due=5 enqueued=5 skipped=0 saturated=0 cancelled=1 finished=0 timed_out=0`
  - Controlled RESUME PASS: `connections=2 ready=1 acks=4 interrupted=true resume_sent=1 resumed=1 recovery_acks=2 close=close_requested completion=completed`; transcript showed identify, ready, heartbeat ack, interrupt, reconnect, resume sent, resumed and two heartbeat acks
  - Representative interactions: AUTH button, AUTH select (`Alpha`), modal open and submit, and `/bloodverify note:hello` each ran once with protected REST actions and no duplicates
  - Cleanup: temporary channel and temporary commands deleted; DM test message deleted; token hits in live logs 0; no leftover live processes

## Performance baseline

- 35 benchmarks recorded in [PERFORMANCE.md](PERFORMANCE.md) with raw results in [`docs/performance-baseline-0.13.2-0.0.25.json`](performance-baseline-0.13.2-0.0.25.json).
- Median benchmark delta vs Blood 0.0.24: **+0.02%** (17 benchmarks faster, 18 slower); allocations unchanged for all 35 benchmarks. The migration is treated as performance-neutral; run-to-run variance is visible and no improvement is claimed.
- Benchmark process memory: median RSS 4.15 MiB both; max RSS 4.71 MiB both; max peak RSS 6.54 to 6.55 MiB.
- Executable sizes are identical: `bdiscord.exe` 5,295,616 bytes; `showcase.exe` 4,608,512 bytes.
- Compilation measurements were mixed and within noise: `blood lint` was faster, `blood check` and builds were slightly slower, and `blood test` was slightly faster.

## Known limitations

- TLS/crypto remain unaudited; no HTTP interaction signature verification, OAuth2 command permissions or voice/DAVE support.
- Live Linux networking remains unverified; GitHub Actions is not currently running for this repository.
- The 0.13.2 focused live run covered Gateway stability, controlled RESUME and representative authorized interactions; unauthorized/permission-denial, autocomplete and module authorization checks were last live-verified for 0.13.1-preview. The 0.13.1-preview live verification record remains historical.
- Live permission denial was verified in a temporary DM with the authorized user during 0.13.1 verification because the test guild owner has administrator permissions; no roles were changed. The 0.13.2 DM test message was deleted; the DM channel retains pre-existing unrelated messages and could not be deleted by the bot.
- Live mid-run per-task cancellation was not verified.
- Caller-provided log messages and raw payloads are not automatically sanitized or mention-limited.
- No history rewrite, branch/release deletion, billing change, standalone bot change or v0.14.0 work.
