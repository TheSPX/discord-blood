# Performance baseline (0.11.0 preview candidate)

This document records reproducible native Blood measurements for the SDK hot paths. It is a baseline, not a cross-machine comparison. Re-run on the same machine and compiler before comparing changes.

## Environment

| Item | Value |
| --- | --- |
| Date | 2026-12-27 |
| OS | Windows NT 10.0.26300.0 (Windows x86-64) |
| CPU | AMD Ryzen 7 7800X3D 8-Core Processor |
| Compiler | Blood 0.0.22 (`#bf91a928`, store vintage `#97d9c993`) |
| Build | `blood bench` default release (`-O3`) |
| Raw results | [`docs/performance-baseline.json`](performance-baseline.json) |

## Reproduce

```sh
blood bench apps/bdiscord-bench --samples 10 --min-ms 200 --json
blood bench apps/bdiscord-bench --samples 5 --min-ms 100
```

The benchmark functions live in [`apps/bdiscord-bench/bench.blood`](../apps/bdiscord-bench/bench.blood). They are public `bench_*` functions taking `mut b: std.perf.Bencher` and returning `u64`, with no `needs`, `fails`, `requires` or type parameters.

The benchmarks are kept in the separate `apps/bdiscord-bench` package rather than inside the `bdiscord` library package. `std.perf.Bencher.step` requires the root machine capability, which an independent consumer cannot grant to a dependency; keeping the benchmark functions in the library would make `blood check` fail in consumer projects. The benchmark package depends on `bdiscord` and is not part of the published library package.

## Baseline results

`median` and `p95` are nanoseconds per iteration. `allocs` and `heap bytes` are per iteration from `std.perf` counters. `peak RSS` is the benchmark process peak resident set size reported by `blood bench`.

| `bench_attachment_parse` | 99.96 | 110.28 | 0 | 0 | 10 | 262,144 | 2,621,440 | 4,030,464 |
| `bench_audit_parse` | 1456.64 | 1884.45 | 48 | 5624 | 10 | 16,384 | 163,840 | 4,071,424 |
| `bench_cache_get_hit` | 119.82 | 122.68 | 0 | 0 | 10 | 262,144 | 2,621,440 | 4,038,656 |
| `bench_cache_get_miss` | 56.47 | 57.74 | 0 | 0 | 10 | 524,288 | 5,242,880 | 4,042,752 |
| `bench_cache_put` | 2185.21 | 2382.03 | 2 | 14408 | 10 | 16,384 | 163,840 | 4,145,152 |
| `bench_collector_accept` | 57.23 | 59.13 | 2 | 208 | 10 | 524,288 | 5,242,880 | 4,014,080 |
| `bench_dispatch_button` | 368.38 | 377.80 | 6 | 904 | 10 | 65,536 | 655,360 | 4,091,904 |
| `bench_dispatch_empty_handler` | 205.87 | 282.44 | 0 | 0 | 10 | 131,072 | 1,310,720 | 4,038,656 |
| `bench_dispatch_modal` | 346.97 | 364.18 | 6 | 904 | 10 | 65,536 | 655,360 | 4,096,000 |
| `bench_dispatch_slash_1` | 350.33 | 370.27 | 6 | 904 | 10 | 65,536 | 655,360 | 4,104,192 |
| `bench_dispatch_slash_10` | 402.63 | 447.15 | 6 | 904 | 10 | 65,536 | 655,360 | 4,112,384 |
| `bench_dispatch_slash_100` | 834.11 | 888.64 | 6 | 904 | 10 | 32,768 | 327,680 | 4,173,824 |
| `bench_effective_permissions` | 46.25 | 53.13 | 0 | 0 | 10 | 524,288 | 5,242,880 | 3,997,696 |
| `bench_gateway_backoff` | 0.41 | 0.46 | 0 | 0 | 10 | 16,777,216 | 167,772,160 | 3,964,928 |
| `bench_gateway_due` | 0.45 | 0.47 | 0 | 0 | 10 | 16,777,216 | 167,772,160 | 3,969,024 |
| `bench_json_decode` | 142.22 | 144.61 | 3 | 632 | 10 | 131,072 | 1,310,720 | 4,030,464 |
| `bench_json_string` | 9.94 | 10.21 | 0 | 0 | 10 | 2,097,152 | 20,971,520 | 3,985,408 |
| `bench_multipart_build` | 350.53 | 359.03 | 14 | 2368 | 10 | 65,536 | 655,360 | 4,014,080 |
| `bench_percent_encode` | 50.10 | 50.58 | 2 | 96 | 10 | 524,288 | 5,242,880 | 3,989,504 |
| `bench_permission_calc` | 66.16 | 70.38 | 0 | 0 | 10 | 524,288 | 5,242,880 | 3,997,696 |
| `bench_rate_observe` | 102.09 | 104.82 | 2 | 136 | 10 | 262,144 | 2,621,440 | 4,009,984 |
| `bench_rate_wait` | 110.58 | 112.35 | 2 | 136 | 10 | 262,144 | 2,621,440 | 4,034,560 |
| `bench_scheduled_event_parse` | 174.58 | 211.28 | 0 | 0 | 10 | 131,072 | 1,310,720 | 4,026,368 |

### Startup (process wall clock)

Ten runs each on the same machine, measured with PowerShell `Measure-Command` around the built executable (includes process creation):

| Command | Median | Range |
| --- | ---: | ---: |
| `showcase.exe --demo` | 5.30 ms | 5.00–10.92 ms |
| `bdiscord.exe --version` | 5.41 ms | 4.88–9.03 ms |

The slowest run of each batch was an outlier; the range includes it.

## What the numbers mean

- **Dispatch:** a valid deferred reply (`Reply { kind: 5 }`) dispatches in ~206 ns with zero heap allocations. A reply that builds message JSON (`reply("ok")`) costs ~350 ns and 6 allocations / 904 bytes. Linear route scanning is visible at 100 routes (~834 ns vs ~350 ns at 1 route). These dispatch numbers are higher than the 0.10 baseline because the expanded `Event` model now carries optional guild/channel/ban/scheduled-event/voice/presence/attachment snapshots; the measured trade-off is recorded here rather than hidden.
- **Cache:** a hit is ~120 ns and allocation-free; a miss is ~56 ns and allocation-free. `Cache.put` is dominated by key/value cloning and bounded eviction (~2.2 µs, 2 allocations).
- **REST helpers:** `RateBook.wait_ms` and `RateBook.observe` are ~102–111 ns with 2 allocations (route-key string construction). JSON decode of a small object is ~142 ns with 3 allocations; `json_string` is ~10 ns and allocation-free.
- **Gateway helpers:** `next_backoff` and `GatewaySession.due` are sub-nanosecond and allocation-free. Live reconnect/RESUME is verified separately by `--resume-check`; this benchmark measures the protocol helpers, not a live socket.
- **Management and models:** `Channel.permissions_for` is ~66 ns and `Channel.effective_permissions` is ~46 ns, both allocation-free. `AuditLog.parse` is ~1.5 µs with 48 allocations for the fixture; `ScheduledEvent.parse` is ~175 ns and `Attachment.parse` is ~100 ns, both allocation-free.
- **Collectors and uploads:** `Collector.accept` is ~57 ns with 2 allocations for a fresh message collector; `build_multipart` is ~351 ns with 14 allocations for a two-file payload.
- **Optimization guard:** the benchmark functions use `black_box` on inputs/results where the compiler could otherwise constant-fold or eliminate the measured helper (`next_backoff`, `GatewaySession.due`, the empty-handler dispatch, the cache miss, permission calculations, collector acceptance, multipart length and parse results). The IR was inspected for the 0.10 guards; the new benchmarks follow the same pattern.
- **Memory:** benchmark process peak RSS is ~4 MiB. The SDK keeps bounded caches/queues (128 REST cache entries, 256 display-name entries, 64 pagers, 4096 dispatch entries, bounded worker queues).

## Performance budget tests

`apps/bdiscord/bench_budget_tests.blood` adds `@budget` tests for hot paths:

- dispatch with a valid deferred reply: `max_heap_allocs: 8`, `max_buffer_copies: 0`
- cache hit: `max_heap_allocs: 0`, `max_buffer_copies: 0`
- rate book wait: `max_heap_allocs: 4`, `max_buffer_copies: 0`
- `next_backoff`, `GatewaySession.due`, `json_string`: `max_heap_allocs: 0`, `max_buffer_copies: 0`

These are regression guards, not absolute performance claims. If a compiler or platform change legitimately moves a budget, update the budget with the measured value and record why.

## Policy

- Pull requests run benchmarks in report-only mode; they do not fail on wall-clock variance.
- Release verification compares against this baseline on the same machine/compiler and investigates regressions beyond the agreed tolerance (for example >10% instructions/allocations or >15% wall-clock).
- Do not fabricate or copy numbers from another machine. Re-run the commands above and replace this table with the new environment and results.
- Known limitations (Linux/GitHub Actions not run for 0.10.0, TLS unaudited, live verification separate) are tracked in [`docs/TESTING.md`](TESTING.md) and [`docs/ROADMAP.md`](ROADMAP.md).
