# Discord Blood v0.12.1-preview — Gateway Reliability Hotfix

Discord Blood is a Discord SDK and bot CLI written entirely in Blood. Version 0.12.1-preview is a focused hotfix for the published `v0.12.0-preview` Gateway transport regression.

> **Status:** release candidate prepared for approval. No push, merge, tag or publication has been made for v0.12.1. Windows x86-64 offline and live verification passed; live Linux networking remains unverified (independent review DNS failure); GitHub Actions remains blocked by the billing restriction. Live voice/DAVE remains unsupported/unverified. TLS/crypto remain unaudited.

## Confirmed v0.12.0 defect

The published `v0.12.0-preview` redacted `GatewayTransport.Live` read timeouts to `"gateway transport error"`, while the production Gateway loop recognized timeouts by checking for `"timed out"`. Ordinary 500 ms read timeouts were therefore treated as transport failures, causing reconnect/resume loops or startup failure on live Gateway sessions. The defect was found during live Windows verification of the published release.

## Correction

- Added `GatewayTransportErrorKind` with `Timeout`, `Closed`, `Transport`, `Protocol` and `Fatal`.
- Added `kind: GatewayTransportErrorKind = GatewayTransportErrorKind.Transport` to `GatewayTransportError`, preserving source compatibility for existing `GatewayTransportError { detail: ... }` literals.
- Added `GatewayTransportError.is_timeout`, `is_closed`, `is_transport`, `is_protocol` and `is_fatal` helpers.
- `GatewayTransport.Live.next_event` now classifies read timeouts as `Timeout` with redacted detail `"gateway read timeout"`; write/connect timeouts remain `Transport`; cancelled connections are `Closed`; protocol failures are `Protocol`; fatal transport errors stop the loop without reconnecting.
- The production Gateway loop continues on `Timeout` without reconnecting and stops on `Fatal`. Fatal Gateway close codes remain `GatewayEvent.Closed` + `GatewaySession.on_close`.
- Error details remain redacted labels with no token, URL, frame or raw socket detail.

## Regression tests

Added 6 deterministic Blood-native tests:

- Repeated healthy read timeouts never reconnect and still reach READY.
- Timeout followed by heartbeat acknowledgement keeps the session healthy.
- Transport failure reconnects and resumes with recovery acknowledgements.
- Controlled probe-resume diagnostic recovers with post-recovery heartbeat acknowledgements.
- Startup deadline exhaustion reports `startup_failed` without READY.
- Fatal transport error stops without reconnecting.
- Sensitive error-detail redaction and structured classification for protocol, timeout, transport, closed and fatal errors.

All 435 v0.12.0 tests remain present (0 missing); total **441/441** native tests pass.

## Live verification (Windows x86-64, Blood 0.0.24)

- **Uninterrupted 5-minute production Gateway session:** `connections=1 ready=1 acks=7 interrupted=false resume_sent=0 resumed=0 recovery_acks=0 close=close_requested completion=completed` — PASS.
- **Controlled RESUME diagnostic:** `connections=2 ready=1 acks=4 interrupted=true resume_sent=1 resumed=1 recovery_acks=2 close=close_requested completion=completed` — PASS.
- **Guided interactions:** real button click, select menu interaction, modal open and modal submission all passed; temporary channel cleaned up.
- **Live Linux:** not verified here; independent Linux review confirmed 435/435 tests, zero lint findings, Linux builds, 23 benchmarks and authenticated REST HTTP 200, but native live networking could not be verified because DNS resolution failed.
- **GitHub Actions:** jobs fail immediately due to the unresolved billing restriction; workflows were not modified.

## Verification summary

| Check | Result |
| --- | --- |
| `blood check apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: check` |
| `blood lint apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench` | `ok: 0 lint findings` |
| `blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello` | `picked=441 executed=441 passed=441 failed=0 skipped=0 refused=0` |
| Gateway benchmarks | `bench_gateway_backoff` 0.42 ns, `bench_gateway_due` 0.41 ns, 0 allocations |
| CLI and showcase builds | ok; `bdiscord 0.12.1`; `showcase --demo` exit 0 |
| Independent Git-package consumer | check ok, lint 0 findings, tests 4/4, build ok, run without token exits 2 |
| Source and Windows archives | fresh extraction verified; SHA-256 checksums verified |

## Known limitations

- Live Linux networking remains unverified (DNS failure in the independent environment).
- GitHub Actions remains blocked by the billing restriction.
- Live voice/DAVE remains unsupported/unverified; no voice audio or DAVE functionality is claimed.
- OAuth2 command permissions and HTTP interaction signature verification remain separate security-sensitive feasibility milestones.
- TLS/crypto remain unaudited; use isolated development applications and guilds.
- This is a pre-release hotfix, not a stable release.
