# Performance baseline (0.10.0 preview candidate)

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

| Benchmark | Median ns/iter | p95 ns/iter | Allocs/iter | Heap bytes/iter | Samples | Iters/sample | Total iters | Peak RSS |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `bdiscord_bench.bench_cache_get_hit` | 126.40 | 133.01 | 0.0 | 0.0 | 10 | 262,144 | 2,621,440 | 4,050,944 |
| `bdiscord_bench.bench_cache_get_miss` | 58.51 | 64.47 | 0.0 | 0.0 | 10 | 524,288 | 5,242,880 | 4,026,368 |
| `bdiscord_bench.bench_cache_put` | 2,329.90 | 2,403.90 | 2.0 | 14,408.0 | 10 | 16,384 | 163,840 | 4,087,808 |
| `bdiscord_bench.bench_dispatch_button` | 289.18 | 303.48 | 6.0 | 904.0 | 10 | 131,072 | 1,310,720 | 4,087,808 |
| `bdiscord_bench.bench_dispatch_empty_handler` | 126.69 | 128.97 | 0.0 | 0.0 | 10 | 262,144 | 2,621,440 | 4,022,272 |
| `bdiscord_bench.bench_dispatch_modal` | 270.92 | 284.16 | 6.0 | 904.0 | 10 | 131,072 | 1,310,720 | 4,067,328 |
| `bdiscord_bench.bench_dispatch_slash_1` | 281.93 | 293.46 | 6.0 | 904.0 | 10 | 131,072 | 1,310,720 | 4,075,520 |
| `bdiscord_bench.bench_dispatch_slash_10` | 332.75 | 385.17 | 6.0 | 904.0 | 10 | 65,536 | 655,360 | 4,079,616 |
| `bdiscord_bench.bench_dispatch_slash_100` | 774.75 | 942.18 | 6.0 | 904.0 | 10 | 32,768 | 327,680 | 4,116,480 |
| `bdiscord_bench.bench_gateway_backoff` | 0.46 | 0.48 | 0.0 | 0.0 | 10 | 16,777,216 | 167,772,160 | 3,964,928 |
| `bdiscord_bench.bench_gateway_due` | 0.52 | 0.85 | 0.0 | 0.0 | 10 | 16,777,216 | 167,772,160 | 3,960,832 |
| `bdiscord_bench.bench_json_decode` | 146.09 | 178.90 | 3.0 | 632.0 | 10 | 262,144 | 2,621,440 | 4,009,984 |
| `bdiscord_bench.bench_json_string` | 10.61 | 11.08 | 0.0 | 0.0 | 10 | 2,097,152 | 20,971,520 | 3,977,216 |
| `bdiscord_bench.bench_percent_encode` | 35.30 | 37.30 | 2.0 | 96.0 | 10 | 1,048,576 | 10,485,760 | 3,977,216 |
| `bdiscord_bench.bench_rate_observe` | 106.84 | 119.11 | 2.0 | 136.0 | 10 | 262,144 | 2,621,440 | 4,005,888 |
| `bdiscord_bench.bench_rate_wait` | 126.55 | 169.32 | 2.0 | 136.0 | 10 | 262,144 | 2,621,440 | 4,022,272 |

### Startup (process wall clock)

Ten runs each on the same machine, measured with PowerShell `Measure-Command` around the built executable (includes process creation):

| Command | Median | Range |
| --- | ---: | ---: |
| `showcase.exe --demo` | 5.30 ms | 5.00–10.92 ms |
| `bdiscord.exe --version` | 5.41 ms | 4.88–9.03 ms |

The slowest run of each batch was an outlier; the range includes it.

## What the numbers mean

- **Dispatch:** a valid deferred reply (`Reply { kind: 5 }`) dispatches in ~127 ns with zero heap allocations. A reply that builds message JSON (`reply("ok")`) costs ~282 ns and 6 allocations / 904 bytes. Linear route scanning is visible at 100 routes (~775 ns vs ~282 ns at 1 route).
- **Cache:** a hit is ~126 ns and allocation-free; a miss is ~59 ns and allocation-free. `Cache.put` is dominated by key/value cloning and bounded eviction (~2.3 µs, 2 allocations).
- **REST helpers:** `RateBook.wait_ms` and `RateBook.observe` are ~107–127 ns with 2 allocations (route-key string construction). JSON decode of a small object is ~146 ns with 3 allocations; `json_string` is ~11 ns and allocation-free.
- **Gateway helpers:** `next_backoff` and `GatewaySession.due` are sub-nanosecond and allocation-free. Live reconnect/RESUME is verified separately by `--resume-check`; this benchmark measures the protocol helpers, not a live socket.
- **Optimization guard:** the benchmark functions use `black_box` on inputs/results where the compiler could otherwise constant-fold the measured helper (`next_backoff`, `GatewaySession.due`, the empty-handler dispatch and the cache miss). The IR was inspected to confirm the measured calls remain in the benchmark loop.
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
