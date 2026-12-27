# Discord Blood v0.13.1-preview — Security and Repository Quality Hotfix

> **Status:** prepared local hotfix candidate on top of the published `v0.13.0-preview` pre-release. Local candidate archives and checksums are prepared and verified; focused live verification is complete. Not yet tagged in the source repository, published or released. Publication requires separate review and approval.

Discord Blood is a Discord SDK and bot CLI written entirely in Blood. Version 0.13.1-preview is a focused security and repository quality hotfix on top of `v0.13.0-preview`.

## Security fixes

- **Component authorization:** module guards, module middleware and module failure handlers now apply to parameterized `ComponentRoute` handlers; route-level guards and middleware are preserved and run after module-level ones. `ComponentRoute` gained additive `guards`, `middleware` and `failure_handler` fields with defaults.
- **Autocomplete authorization:** autocomplete evaluates the parent slash command's `Check`s and middleware in addition to permission and guards.
- **Multipart and audit reasons:** `Rest.create_sticker` rejects CR/LF and multipart-boundary injection in sticker name, description and tags, and sends `StickerCreate.reason` through the new additive `Rest.request_multipart_reason`.
- **Log redaction:** `LogRecord.redacted()` redacts additional credential-like keys (`key`, `session`, `bearer`, `signature`, `webhook`, `oauth`, `passwd`, `pwd`, `auth` exact/underscore forms, `authentication`). Caller-provided `message` text remains unsanitized by design.
- **Response safety:** `RestReply` keeps `std.Show` but redacts its response body (`body: <redacted>`) and sanitizes the bucket.
- **Terminal safety:** `sanitize_terminal` strips C0/C1 controls, DEL, bidi controls, zero-width/format controls and line/paragraph separators, and normalizes invalid UTF-8, while preserving printable Unicode; CLI output sanitizes API-derived text and successful response bodies.
- **Transport and rate limits:** `GatewayTransport.Live` removes closed connection slots and rejects non-Discord or non-`wss://` gateway URLs; `Rest.perform` observes every rate-limit attempt.
- **Input and memory boundaries:** REST path validation rejects traversal, C0/C1 control characters and backslashes; webhook tokens reject path/query characters; `Rest.get_cached` does not cache `/webhooks/` or `/interactions/` paths; cleared `StateStore` rows are zeroed; `Client.collect` is capped at `MAX_COLLECTORS` (256).

## Repository quality

- Repaired mixed UTF-8/CP1252 encoding in six documentation files without changing valid Unicode.
- Redacted a private test category identifier from current documentation.
- Updated current version references, installation commands, architecture, performance, compatibility, migration, security and contributing documentation.
- Redesigned the README for a clean GitHub presentation after reviewing the organization of mature SDK repositories: centered logo, accurate badges, concise introduction, feature overview, installation, practical Blood example, examples, CLI, documentation navigation, repository layout and concise security limitations. Detailed development reports and historical verification logs remain in the changelog, testing record and release notes.
- Organized lengthy historical reports under [docs/history/](history/README.md): the v0.10 roadmap proposal, testing records 0.4–0.12, API verification records 0.7–0.9 and the v0.13.0 live verification record.
- Improved [SECURITY.md](../SECURITY.md), [CONTRIBUTING.md](../CONTRIBUTING.md), [SUPPORT.md](../SUPPORT.md), issue/PR templates, the documentation issue template and Dependabot configuration.
- Prepared an improved GitHub repository description and topics in [GITHUB-PRESENTATION.md](GITHUB-PRESENTATION.md); the rendered README was verified through the GitHub Markdown API and reviewed in a browser.
- Updated the CI workflow to Blood 0.0.24 with pinned action commits; no billing settings were changed and GitHub Actions is not currently running for this repository.

## Compatibility and verification

- All 492 v0.13.0-preview tests remain present; 15 new Blood-native security regression tests bring the suite to **507/507** passing.
- Public API changes are additive; Blood 0.0.24 remains required; no dependency changes.
- Windows x86-64, Blood 0.0.24: `blood check` ok; `blood lint` 0 findings; `blood test --engine native` 507/507; CLI build ok (`bdiscord 0.13.1`); showcase build ok (`showcase --demo` exit 0; `showcase --plan 4 2 4` printed four shard rows).
- Fresh consumer from the local candidate tag: 6 verified dependencies; check ok; lint 0 findings; tests 5/5; build ok; run without token exits 2; lock pins `bdiscord 0.13.1`, tag `v0.13.1-preview`, content hash `blake3:52527d13d19392e09c5b8b50b57bc2a66d6074920dfbd4710e666ee8cf948389`.
- Local source and Windows archives: fresh extraction verified; SHA-256 checksums verified.
- Focused live verification (Windows x86-64, Blood 0.0.24): 15-minute Gateway stability PASS (`connections=1 ready=1 acks=22 interrupted=false resume_sent=0 resumed=0 close=close_requested completion=stopped`; delivery `acknowledgements_succeeded=19 acknowledgements_failed=0 deliveries_succeeded=22 deliveries_failed=0 rate_limited=0 queue_saturated=0 expired_jobs=0 duplicate_interactions=0`; unfinished 0/0; RSS stable 12.70 to 12.71 MiB from 10 min to final). Controlled RESUME PASS (`connections=2 ready=1 acks=5 interrupted=true resume_sent=1 resumed=1 recovery_acks=3 close=close_requested completion=completed`).
- Component authorization live checks: authorized button, select, modal, permission checks and slash command ran once with protected REST actions; unauthorized ownership, module middleware, module guard, route middleware, route guard, exact-route guard and DM permission checks were rejected before handlers with zero protected REST actions; autocomplete parent check and middleware denials returned no choices; denied handlers ran 0 times.
- Cleanup: temporary channel and temporary commands deleted; DM test message deleted; DM channel remains empty; token hits 0; no existing member roles changed; `rate_limited=0`.
- README rendered through the GitHub Markdown API and reviewed in a browser; relative links, logo path and external badge URLs checked.
- No pushed tag, release or publication was performed for this hotfix. The 0.13.0-preview live verification record remains historical; the focused 0.13.1 live verification checklist and recorded results are in [LIVE-VERIFICATION.md](LIVE-VERIFICATION.md).

## Known limitations

- TLS/crypto remain unaudited; no HTTP interaction signature verification, OAuth2 command permissions or voice/DAVE support.
- Live Linux networking remains unverified; GitHub Actions is not currently running for this repository.
- Live permission denial was verified in a temporary DM with the authorized user because the test guild owner has administrator permissions; no roles were changed and the DM channel remains empty.
- Live mid-run per-task cancellation was not verified.
- Caller-provided log messages and raw payloads are not automatically sanitized or mention-limited.
- No history rewrite, branch/release deletion, billing change, standalone bot change or v0.14.0 work.
