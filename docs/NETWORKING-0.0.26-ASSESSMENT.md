# Blood 0.0.26 networking assessment

Date: 2026-12-29. Scope: evaluate Blood 0.0.26 networking additions against the existing Discord Blood transport without replacing working infrastructure or claiming unaudited TLS/crypto. Environment: Windows x86-64, Blood 0.0.26, offline/local loopback only.

## Existing implementation

- Default/minimal consumers provide `http.ClientFetch(http.ClientFetchConfig.default())` with bounded request timeouts. It is simple, single-request oriented and reports no pool counters.
- Optional pooled consumers can provide `http.Client.Reactor(ClientReactorConfig.default())` and `bdiscord.HttpPoolMetrics.Reactor`; this is used by the standalone bot composition and the historical focused live verification (v0.15.0-preview reported `dials=1`, `reuses=10` per 11-request probe).
- The SDK calls `http.Client.execute` for individual REST attempts and `http.WsConn` for the Gateway. It does not call `http.ClientReactorCore` directly.
- REST transport errors are reduced to static stage labels by `transport_stage`; `RequestError.Cancelled` maps to `"cancelled"`. Timeouts and acknowledgement deadlines are already bounded per request.

## Blood 0.0.26 additions evaluated

| Capability | What changed | Assessment | Decision |
| --- | --- | --- | --- |
| `http.ClientTls.Native` | New native client TLS service layer | Compiles and works for loopback HTTP in the isolated package; TLS/crypto remain unaudited and no live TLS benefit was measured | Not adopted by default; keep `std.sys.TlsRoots`/existing providers |
| `http.Client.ReactorWithTls` | Reactor variant using the `http.ClientTls` service | Isolated loopback test passed with one keep-alive connection reused (`dials=1`, `reuses=1`); no correctness or measurable advantage over existing `Client.Reactor` for current REST usage | Not adopted; available for future evaluation |
| `ClientReactorConfig.max_in_flight` | Optional cap via `with_max_in_flight`; batch helpers already accept a per-call `max_in_flight` | The SDK issues single requests, not `execute_all` batches; setting the config cap in the isolated loopback test did not change single-request behavior or pool reuse | Not adopted; no demonstrated benefit |
| `ClientReactorCore` cancellation/lifecycle | `submit_open`/`submit_read`/`submit_close` now fail `ClientError`; `submit_cancel` returns `Cancel`; `submit_close` takes `CloseMode` and returns `Close` | The SDK does not call `ClientReactorCore` directly; existing `http.Client` error/cancellation mapping remains compatible and the full suite passes | No SDK change required |
| Existing pooling/transport | `Client.Reactor` + `ClientReactorCtrl` counters unchanged | Existing pooled loopback test passes; no replacement needed | Preserved |

## Isolated experiment

A temporary package (`m6net`) was created outside the repository with Blood 0.0.26 `http` dependency and two native tests:

1. `http.Client.Reactor(ClientReactorConfig.default().with_allow_http(true).with_allow_private_ips(true).with_max_in_flight(.Some(2u64)))` against a local keep-alive server: two `http.Client.get` calls both returned HTTP 200; `ClientReactorCtrl.dials() == 1` and `reuses() == 1`.
2. `http.Client.ReactorWithTls(...)` with `http.ClientTls.Native` and the same loopback server/config: two calls returned HTTP 200; `dials == 1`, `reuses == 1`.

Result: `2/2` tests passed. This verifies compatibility and basic pooling behavior only; it is not a live Discord or live TLS test.

## Decision and future criteria

No networking replacement was made. Keep the existing `ClientFetch` default and optional `Client.Reactor` + `HttpPoolMetrics.Reactor` composition. Revisit only if all of the following are demonstrated on an authorized Linux/Windows live test:

- correctness and failure-mode equivalence (timeouts, cancellation, redirects, TLS verification, rate-limit retries, body limits);
- measurable latency/connection-reuse or memory benefit on identical workloads;
- a clear migration path and disclosure that Blood TLS/crypto remain unaudited;
- no regression in the 727-test suite or 57-benchmark baseline.

**Disclosure:** Blood's TLS/crypto packages are pre-alpha and unaudited. No audited TLS/crypto, HTTP interaction signature verification or live Linux networking is claimed.
