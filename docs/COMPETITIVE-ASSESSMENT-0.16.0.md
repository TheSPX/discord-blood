# Competitive assessment and revised v0.16.0-v1.0 roadmap

Read-only assessment completed 2026-12-29 after the M3.1 verification. No repository code was changed for this assessment, no authenticated Discord operations were performed, and no project was published or pushed. Public repository pages, documentation sites and Discord developer documentation were consulted; star/commit counts are snapshots and will drift.

## Scope and sources

Projects covered:

- [`infinitytmbots/discord.blood`](https://github.com/infinitytmbots/discord.blood) and its [guide](https://discord.bloodpkgs.org/guides/)
- [`fishyrene/bloodycord`](https://github.com/fishyrene/bloodycord)
- [`anomalyco/blood-discord-bot`](https://github.com/anomalyco/blood-discord-bot)
- [`nntechnn/discord_rpc`](https://github.com/nntechnn/discord_rpc)
- [`discordjs/discord.js`](https://github.com/discordjs/discord.js)
- [`Rapptz/discord.py`](https://github.com/Rapptz/discord.py)

Discord references used for feasibility: [Application Commands](https://docs.discord.com/developers/interactions/application-commands), [Components Reference](https://docs.discord.com/developers/components/reference), [Voice Connections and DAVE](https://docs.discord.com/developers/topics/voice-connections), [DAVE protocol](https://github.com/discord/dave-protocol), [libdave](https://github.com/discord/libdave), [RPC](https://docs.discord.com/developers/topics/rpc), [Rich Presence](https://docs.discord.com/developers/platform/rich-presence), and Discord's [DAVE rollout announcement](https://discord.com/blog/bringing-dave-to-all-discord-platforms).

## Executive summary

- **`discord.blood` is the strongest Blood-native reference for developer experience and breadth.** It has a real documentation site, an agent-first command model, generated API types, a kit of ready-made parts, Redis brokers, HTTP interactions, sharding, benchmarks and an optional voice package using libdave. It is also explicit that Blood's TLS/crypto are unaudited and that it is not production-ready. Its main trade-off is a larger, more opinionated surface and a separate package layout.
- **`bloodycord` is the closest architectural peer.** It has a clean service/layer command model, cache, events, components, REST route groups and a separate RPC package. It is smaller and less documented, has no voice audio or gateway compression, and covers fewer REST routes.
- **`anomalyco/blood-discord-bot` is not a bot SDK; it is a useful MCP reference.** It demonstrates a zero-dependency, tiered, fail-closed Discord REST MCP server with stdio and hosted HTTP modes, guild allowlists and token handling through stdin. It does not cover Gateway, commands, components or voice.
- **`nntechnn/discord_rpc` is a focused Rich Presence IPC library.** It is a good model for a small optional RPC package: no bot token, local IPC, examples and explicit platform caveats. It is not a bot SDK.
- **`discord.js` and `discord.py` set the ecosystem bar** for documentation, examples, voice, ecosystem size and stability. They are much larger and older, and neither is Blood-native. Our opportunity is not to out-feature them broadly; it is to be the best Blood-native, offline-verifiable, safe-by-default SDK with excellent agent and developer ergonomics.
- **Our current position:** `bdiscord` is strong in REST breadth, typed models, structured errors, safe deployment, effectful runtime, durable state, logging, single-process sharding and Components V2 validation. It is behind on documentation website, voice/DAVE, RPC, MCP/agent tooling, cross-process coordination and live/Linux verification. The revised roadmap below closes those gaps without turning the core SDK into a monolith.

## Comparison matrix

Legend: **Yes** = implemented and documented; **Partial** = some support or external/optional package; **No** = not present; **N/A** = outside project scope. "Our SDK" means `bdiscord` at the M3.1 checkpoint.

| Dimension | Our SDK (`bdiscord` M3.1) | `discord.blood` | `bloodycord` | `blood-discord-bot` | `discord_rpc` | `discord.js` | `discord.py` |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Language / runtime | Blood 0.0.25 | Blood 0.0.25 | Blood 0.0.21 | Blood 0.0.22 | Blood | JavaScript/TypeScript (Node.js) | Python 3.8+ |
| Project type | General-purpose Discord bot SDK | Agent-first Discord bot library + kit/voice/RPC | Discord bot library + RPC | Discord REST MCP server | Rich Presence IPC client | Full Discord API wrapper monorepo | Full Discord API wrapper |
| License / snapshot | MIT; unpublished 0.16.0 M3.1 | MIT; v0.6.0; ~16 stars, 23 commits | MIT; ~1 star, 5 commits | MIT; ~1 star, 2 commits | MIT; tag 1.0.2; ~1 star, 5 commits | Apache-2.0; ~26.9k stars, 8.8k commits | MIT; ~16.2k stars, 5.4k commits |
| REST API coverage | Broad: users/DMs, guilds, channels, messages, threads, webhooks, invites, applications, voice states/regions, commands, permissions, automod, audit, monetization, polls, pins, search, etc. | Broad generated types/requests; some routes via raw `request` | Grouped route modules; fewer uncommon routes; raw `api.fetch` escape hatch | Deliberately narrow REST tool set for MCP | None (local RPC only) | Very broad, mature | Very broad, mature |
| Gateway / sharding | Gateway loop, heartbeats, RESUME, presence, single-process supervisor, bounded restarts, shard-zero scheduling; no cross-process coordination | Gateway, sharding (up to 100 shards in one process tested), scaling/brokers, HTTP interactions | Gateway, events, cache, workers; no gateway compression | No Gateway | N/A | Gateway, sharding, ws package, brokers/proxy packages | Gateway, sharding, async event loop |
| Commands / interactions | Typed `ApplicationCommandSpec`, CRUD, safe deployment, permissions, autocomplete, modals, deferred/follow-up helpers, typed handlers | Struct-as-command with derive, compiler-checked metadata, CLI `try` without token, registration | Service/layer commands with doc comments, options, choices, localization, groups, cooldowns, permissions | No command/interaction runtime | N/A | Builders, REST, interaction handling, collectors | `app_commands`, commands extension, views/modals |
| Components V2 | Builders + raw validation for File, Collapsible, Overflow Menu, Menu Action Item, Container, Section, Gallery, Thumbnail, buttons/selects, V2 flag, 40-component/4000-char limits | Components/forms/buttons/menus; docs and examples | Buttons, menus, modals, components; no voice audio | No component runtime | N/A | Builders + full component support | Views, modals, components |
| Voice / DAVE | REST voice states/regions only; no voice transport | Optional `discord.voice`: playback only, libdave FFI, macOS/Linux; no recording/video | No voice audio; voice state helpers for Lavalink | No voice | N/A | `@discordjs/voice`; voice support | Voice extra (`PyNaCl`); voice support |
| RPC / Rich Presence | No | `discord.rpc` package; docs; tested against Discord app | `bloodycord.rpc` package; examples | No | Yes, focused IPC v1 client | `@discordjs/rpc` package | No first-party RPC package |
| MCP / agent tooling | No MCP server; offline examples and docs | Agent-first README/skill, `try` CLI, docs site | No MCP; agent-friendly Blood services | Yes: MCP 2026-07-28 + legacy 2025-11-25, stdio/HTTP, tiers, guild allowlists | No | No first-party MCP server | No first-party MCP server |
| Documentation | Markdown docs, API/coverage/testing/performance, examples; no dedicated website | Dedicated docs site with guides, docs, benchmarks, cheat sheet, migration, security/limits | README + examples; no site | Strong README for its narrow scope | README + examples | Website, guide, API docs, Discord server | ReadTheDocs, examples, Discord server |
| Testing / benchmarks | 696 native tests, 51 benchmarks, offline consumer/bot checks, CI workflows | 850+ tests, benchmarks, fake Discord, Redis tests, real-Discord release checks | Tests/check/lint documented; no published benchmark suite | Tests for MCP | Small focused package | Large test suite, coverage, CI | Large test suite, CI |
| Production posture | Offline checkpoint; no live M3.1 verification; Blood TLS/crypto unaudited | Explicitly not production-ready until TLS/crypto audit; test bot advised | Pre-alpha caveats; TLS unaudited | Narrow, fail-closed tool server; still depends on Blood/curl | Local-only, no token | Mature production ecosystem | Mature production ecosystem |

## Project-by-project notes

### `infinitytmbots/discord.blood`

**Strengths**

- Best-in-class Blood developer experience: a command is a struct, fields are options, doc comments become descriptions, and the compiler catches metadata mistakes. `blood run -- try` lets a developer exercise a command without a token.
- Dedicated documentation site with guides, API docs, cheat sheet, migration, benchmarks, security/limits, hosting, scaling, brokers, HTTP interactions, parts, RPC and voice.
- Broad optional ecosystem: `discord.kit` ready-made parts, Redis brokers, HTTP interactions, sharding, voice package, RPC package.
- Strong testing story: 850+ tests, fake Discord, Redis tests, real-Discord release checks and published benchmarks.
- Explicit security/limits page and honest "not for production yet" warning.

**Weaknesses / trade-offs**

- Larger and more opinionated surface; the agent-first command model may be less familiar to developers coming from discord.js/discord.py.
- Voice is playback-only, macOS/Linux only, requires libdave FFI and a separate install script; no recording or video.
- The docs site is a separate site/project, not generated from the SDK's own API reference in this repository.
- Blood TLS/crypto remain unaudited; production use is explicitly discouraged.

**What we should adopt**

- A first-class "try without token" offline command runner and simulator.
- Generated API reference and a real documentation site.
- A kit of optional ready-made parts, but keep the core SDK small.
- An explicit security/limits page and release verification matrix.

### `fishyrene/bloodycord`

**Strengths**

- Clean service/layer command model with doc-comment metadata, options, choices, localization, groups, cooldowns and permissions.
- Useful cache design with optional message/member history and `before` values for edits/deletes.
- Separate `bloodycord.rpc` package with examples and no bot-token dependency.
- Clear "what's missing" section and honest pre-alpha caveats.

**Weaknesses / trade-offs**

- Small project (5 commits, 1 star) with limited documentation and no dedicated site.
- No voice audio or gateway compression; fewer REST routes; some operations require raw `api.fetch`.
- No published benchmark suite or large test matrix.
- `ctx.await_press` holds a worker; concurrency trade-offs are documented but basic.

**What we should adopt**

- Cache `before` snapshots and permission helpers as optional layers, not mandatory core state.
- Clear "what's missing" documentation and raw-request escape hatches.
- A separate RPC package rather than coupling RPC into the bot SDK.

### `anomalyco/blood-discord-bot`

**Strengths**

- Focused, zero-dependency Discord REST MCP server with both stdio and hosted HTTP modes.
- Native MCP 2026-07-28 plus legacy 2025-11-25 compatibility.
- Tiered tools (`readonly`, `message`, `admin`), guild allowlists, fail-closed configuration and MCP annotations.
- Token passed to `curl -K -` on stdin, never on the command line or disk; local file paths disabled in HTTP mode.

**Weaknesses / trade-offs**

- Not a bot SDK: no Gateway, commands, components, voice or event loop.
- Depends on host `curl` and system TLS rather than a native HTTP stack.
- Narrow tool set by design; not a general Discord API client.

**What we should adopt**

- A separate optional MCP adapter package with read-only defaults, explicit tiers, guild allowlists, audit-friendly tool annotations and no token in arguments/logs.
- Stdio first, hosted HTTP optional behind a reverse proxy; never expose local file paths in hosted mode.
- Reuse our typed models and validation instead of a separate ad-hoc REST layer.

### `nntechnn/discord_rpc`

**Strengths**

- Small, focused Rich Presence IPC v1 client for Linux, macOS and Windows.
- No token; local IPC only; examples and clear platform notes (Windows named-pipe reads are blocking).
- Good model for a package that can be used by games/desktop apps without pulling in a bot SDK.

**Weaknesses / trade-offs**

- Only Rich Presence/local RPC; no bot API, Gateway or commands.
- Small project; no docs site or benchmark suite.

**What we should adopt**

- If we add RPC, make it a separate optional package with no bot-token dependency, platform-specific IPC tests and clear blocking/timeout semantics.

### `discord.js`

**Strengths**

- Huge ecosystem, mature documentation site and guide, many packages (`@discordjs/builders`, `rest`, `ws`, `voice`, `rpc`, `brokers`, `proxy`, `create-discord-bot`).
- Strong TypeScript typing, builders, voice support, sharding and community.
- Good separation between core client, REST, gateway, builders and voice packages.

**Weaknesses / trade-offs**

- JavaScript/Node.js runtime and memory footprint; not Blood-native.
- Large surface and version migration burden; voice/DAVE still requires native dependencies and platform care.
- Not designed around Blood's capability/ownership model or offline deterministic testing.

**What we should adopt**

- Package separation and naming clarity (core SDK, builders, voice, RPC, MCP, CLI/scaffold).
- A guide + API reference + examples structure.
- A `create`/scaffold command for new bots.

### `discord.py`

**Strengths**

- Mature Python async API, commands extension, views/modals, voice extra, ReadTheDocs documentation and large community.
- Simple quick-start and examples; strong stability expectations.

**Weaknesses / trade-offs**

- Python runtime; not Blood-native.
- Voice requires optional native dependencies (`PyNaCl`); DAVE support depends on the voice stack and platform.
- No first-party RPC or MCP server.

**What we should adopt**

- Clear quick-start and migration guides, stable public API discipline, and optional extras rather than one giant dependency.
- A documentation site with searchable API reference and versioned guides.

## Developer experience proposals

Prioritized for `bdiscord`:

1. **Offline command runner and simulator.** Add a `bdiscord` CLI mode that loads a bot's routes and lets a developer invoke a command with typed options, inspect the generated payload, and run a scripted interaction without a token or network. This is the single biggest DX gap versus `discord.blood`'s `try` workflow.
2. **Scaffolding and templates.** Add `bdiscord new`/template examples for minimal bot, slash-command bot, components V2 panel, modal flow, scheduled task, and MCP adapter. Keep templates small and offline-checkable.
3. **Generated API reference.** Generate symbol/signature docs from `blood map --sig --docs` (or equivalent) and publish them alongside hand-written guides. Keep the source of truth in the repository.
4. **Typed command ergonomics.** Continue reducing struct-literal boilerplate with fluent helpers, typed option constructors, and a single recommended declaration path. Document `ApplicationCommandSpec` as the canonical typed model and keep `SlashBuilder`/`ContextMenuBuilder` as compatibility adapters.
5. **Error messages that teach.** For validation failures, include the field, the official limit, and a suggested fix where safe. Keep credential redaction absolute.
6. **Testing utilities as a public surface.** Document and stabilize fake transports, fake clocks, HTTP stubs, and interaction fixtures so users can test bots offline the same way the SDK does.
7. **Migration guides and compatibility guarantees.** Maintain a clear additive/deprecation policy, a compatibility test suite, and migration notes for each release. Avoid breaking public literals; use defaulted fields and new helpers.
8. **Agent skill and machine-readable docs.** Ship a concise `SKILL.md`/agent guide and a machine-readable API index so coding agents can discover commands, components, deployment safety and testing patterns without guessing.
9. **Package distribution.** Publish tagged releases with lockfile examples, checksums, Windows/Linux archives and a clear install path. Keep examples on published tags or workspace-relative paths, never local-only tags.
10. **Diagnostics and observability.** Provide a `doctor`/`diagnose` command for token presence (never printing it), intents, shard plan, rate-limit state, scheduler readiness and storage health.

## Voice and DAVE feasibility

**Current state.** Our SDK has REST voice-state/region helpers only; it is a REST/Gateway control-plane SDK. Discord now requires DAVE (end-to-end encryption) support for voice/video clients and bots joining calls; non-DAVE voice is being deprecated. `discord.blood` already ships an optional playback-only voice package using libdave FFI on macOS/Linux, with no recording or video. `discord.js` and `discord.py` have mature voice stacks, but DAVE still adds native/crypto complexity.

**Feasibility options**

| Option | Pros | Cons | Recommendation |
| --- | --- | --- | --- |
| Pure Blood DAVE implementation | No FFI, portable, auditable in Blood | DAVE uses MLS/ratchets/AES-GCM and a complex voice gateway state machine; high correctness and security risk; Blood crypto/TLS are unaudited | Not for v1.0; research spike only |
| FFI to Discord's libdave | Official library, protocol maintained by Discord, proven by `discord.blood` | C++/native build per platform, licensing/redistribution, FFI capability, platform matrix, still need Opus/UDP/voice gateway | Recommended for an optional `bdiscord-voice` package after a spike |
| External voice service (Lavalink-style) | Keeps SDK small; proven ecosystem pattern | Not self-contained; another service; DAVE may still be required at the voice edge | Support control-plane helpers and document integration; do not make it the only path |

**Recommended phased approach**

1. **v0.17.0 spike (no core dependency):** implement voice gateway control-plane helpers (voice state, voice server, session description, UDP IP discovery, select protocol) and a fake voice server test harness. Do not claim audio support yet.
2. **Optional `bdiscord-voice` package:** add Opus playback via FFI to libdave behind `allow_ffi`, with explicit platform support (start macOS/Linux, then Windows if libdave builds and tests pass). Keep it out of the core SDK and out of default grants.
3. **Security and release gates:** document unaudited crypto/TLS, pin libdave versions/checksums, test reconnect/DAVE key rotation with a fake server, and require live verification on each supported OS before claiming support.
4. **Non-goals for v1.0:** recording/listening, video, Go Live, and cross-platform voice guarantees beyond what is actually tested.

**Risks:** native build/CI complexity, Blood FFI limitations, libdave licensing/redistribution, platform-specific socket behavior, and the security expectation of end-to-end encryption. Do not ship a "voice" label until DAVE and playback are verified end-to-end.

## RPC and MCP assessment

### RPC (Rich Presence / local Discord IPC)

- Discord RPC is a local IPC feature for Rich Presence and local client control; it does not need a bot token. Existing Blood implementations (`discord.blood`'s `discord.rpc`, `bloodycord.rpc`, `nntechnn/discord_rpc`) show the protocol is feasible in Blood.
- **Recommendation:** add an optional `bdiscord-rpc` package (or `apps/bdiscord-rpc`) rather than core SDK code. Scope it to IPC v1 Rich Presence: connect, set/clear activity, update text, event polling, close; no bot token; explicit Windows named-pipe blocking semantics; fake IPC server tests; examples for games/desktop apps.
- **Do not** couple RPC to `Client`, Gateway or bot credentials. Keep it independently installable and testable.
- **Priority:** medium; valuable for desktop/game users and low risk if kept separate.

### MCP (Model Context Protocol)

- `anomalyco/blood-discord-bot` proves a zero-dependency Discord REST MCP server is practical in Blood, with stdio and hosted HTTP, protocol version negotiation, tool annotations, tiers and guild allowlists.
- **Recommendation:** add an optional `bdiscord-mcp` adapter package, not core. Start read-only:
  - Tools: list guilds/channels/threads, read messages, search messages, list members/roles/emojis, inspect command deployment plan (read-only), validate component/message payloads offline.
  - Opt-in write tiers: message send/edit/react, then admin tools behind explicit guild allowlists and least-privilege Discord roles.
  - Security: token from env or file, never CLI args; never log tokens; stdio default; hosted HTTP requires a separate bearer token and disables local file paths; fail closed on unknown guilds/tiers; annotate read-only/destructive/idempotent hints.
  - Reuse `bdiscord` typed models/validation and `ApiError` redaction rather than duplicating REST logic.
- **Priority:** high for agent-era DX, but after docs/CLI and with a strict security model. Do not expose destructive admin tools by default.

## Documentation website proposal

**Current state.** Our documentation is a solid set of Markdown files (`docs/API.md`, `ENDPOINT-COVERAGE.md`, `TESTING.md`, `PERFORMANCE.md`, `MIGRATION.md`, `COMPATIBILITY.md`, `ROADMAP.md`) plus examples. There is no dedicated searchable site, generated API reference, versioned docs or interactive examples. `discord.blood` has a dedicated guide/docs site; `discord.js` has a website + guide; `discord.py` uses ReadTheDocs.

**Proposal: `docs-site/` static site**

- **Stack:** static site generator (Astro/Starlight, VitePress or a small Blood-native generator) that builds offline from Markdown and generated API JSON. Prefer a Blood-native generator if it stays simple and testable; otherwise use a mature static generator and keep content in-repo.
- **Information architecture:**
  - Getting started: install, first bot, token safety, offline `try`/simulator, deployment.
  - Guides: commands, interactions, components V2, modals, deployment safety, Gateway/sharding, effectful runtime, state, logging, testing, performance, migration.
  - API reference: generated from `blood map --sig --docs`/source metadata, versioned, with search and cross-links.
  - Examples: runnable, offline-checked examples with expected output.
  - Reference: endpoint coverage, permissions/intents, limits, security, compatibility, changelog, roadmap.
  - Agent section: `SKILL.md`, machine-readable index, MCP setup.
- **Features:** version selector, full-text search, dark/light theme, copyable code blocks, "try without token" snippets, benchmark charts, link checker, accessibility checks, no tracking by default.
- **Build and hosting:** build in CI, deploy to GitHub Pages/Cloudflare Pages; keep an offline build artifact; fail CI on broken links or stale generated API docs.
- **Content discipline:** every public API page links to tests/examples; every limitation is explicit; no claims of live verification without a dated record.

**Priority:** high. Documentation is the largest gap between our SDK and `discord.blood`/`discord.js`/`discord.py` for new users and agents.

## Revised v0.16.0-v1.0 roadmap

The M0-M3.1 work is complete as an unpublished offline checkpoint. The following is a proposed roadmap; it does not start M4 or authorize publication.

| Release | Theme | Scope | Exit criteria |
| --- | --- | --- | --- |
| **v0.16.0** (M4) | Release candidate and production hardening | Finish remaining correctness/reliability items; add offline command runner/simulator; generated API reference and docs-site foundation; Linux CI/live verification plan; packaging/checksums; optional MCP read-only prototype and RPC feasibility spike; no core voice dependency | Full check/lint/tests/benchmarks; Linux and Windows CI green; independent consumer and standalone bot pass; live verification record for supported paths; docs site builds offline; no known high-priority correctness defects |
| **v0.17.0** | Voice/DAVE and RPC optional packages | `bdiscord-voice` spike then playback-only package via libdave FFI on explicitly supported platforms; fake voice server tests; `bdiscord-rpc` Rich Presence IPC package; security/limits documentation | Voice playback verified with DAVE on supported OSes; RPC tested against fake and real Discord app; both packages optional and independently installable; no token leakage |
| **v0.18.0** | Agent and developer tooling | `bdiscord-mcp` read-only adapter (stdio + optional hosted HTTP, tiers/allowlists), `bdiscord new` templates, `doctor` diagnostics, machine-readable API index and agent skill, docs-site search/versioning | MCP security review; read-only tools tested; templates check/run offline; docs site searchable and versioned; agent can build/test a bot from docs without guessing |
| **v0.19.0** | Scale and coordination | Cross-process shard coordination, shared rate-limit/IDENTIFY budget, scheduler leadership or documented external coordination, broker adapters (Redis/NATS), observability metrics; preserve single-process defaults | Multi-process integration tests; failover/duplicate-work tests; documented guarantees and non-goals; no regression in single-process behavior |
| **v0.20.0** | API completeness and performance | Remaining REST endpoints and models (OAuth2, webhooks events, monetization, automod, polls, stage/soundboard, application identity profiles, etc.), performance profiling and allocation budgets, benchmark expansion | Endpoint coverage matrix updated; no undocumented gaps for common bot workflows; benchmarks stable with documented variance; compatibility tests pass |
| **v0.21.0** | Ecosystem and stability | Plugin/module ecosystem, migration tooling, compatibility policy, community examples, docs translations, long-term support policy, security audit preparation | Public API freeze candidate; deprecation policy; audit scope and threat model; docs/examples complete; release candidate artifacts verified |
| **v1.0.0** | Stable release | API freeze, semver guarantees, security audit of TLS/crypto and voice/DAVE claims, production readiness, LTS branch, final docs and migration guides | Independent security review; supported-platform live verification; no high/critical known issues; reproducible builds/checksums; stable public API and compatibility promise |

### Cross-cutting principles

- Keep the core SDK Blood-native, general-purpose and additive; optional features (voice, RPC, MCP, brokers) live in separate packages with explicit capabilities/grants.
- Default to read-only and fail closed; require explicit opt-in for writes, destructive actions, voice, FFI and hosted MCP.
- Preserve offline deterministic testing and independent consumer verification for every release.
- Do not claim production readiness, voice/DAVE support, Linux support or live verification beyond what is actually tested and recorded.
- Keep documentation, endpoint coverage, compatibility and migration notes in sync with code.

## Recommended next actions

1. **M4 release hardening (v0.16.0):** implement the offline command runner/simulator, generated API reference and docs-site foundation; add Linux CI/live verification plan; keep MCP/RPC/voice as optional spikes.
2. **Security review:** audit credential handling, redaction, MCP token flow, RPC IPC and any future libdave FFI boundary before enabling broader distribution.
3. **Voice/DAVE spike:** prove libdave FFI and fake voice-server tests on one platform before promising cross-platform voice.
4. **MCP read-only prototype:** reuse typed models and `ApiError` redaction; enforce guild allowlists and read-only defaults from day one.
5. **Documentation site:** publish versioned guides and generated API reference; make offline examples and `try` workflows first-class.

## Reconciliation after M4-M5.2 (2026-12-29)

The original v0.16.0 roadmap (M4 Gateway/event coverage, M5 collectors and developer APIs, M5.1 offline command simulator, then M6/release preparation) was preserved and completed through M5.1 as an unpublished offline checkpoint; M5.2 adds the opt-in derive-based simplified command declaration API on Blood 0.0.26. The competitive assessment's broader v0.16.0 proposal was reconciled as follows:

- **Delivered in M4-M5.2:** typed Gateway event coverage/intents/cache (M4), collector and developer APIs (M5), the offline `try`/`inspect`/`doctor` workflow with scripted scenarios and `simulator_main(app)` for independently compiled consumers (M5.1), and opt-in `@derive(bdiscord.Command)` declarations with typed options, subcommands/groups, examples and simulator integration (M5.2).
- **Deferred from the assessment's v0.16.0 proposal:** generated API reference and docs-site foundation, Linux CI/live verification plan, packaging/checksums, MCP read-only prototype and RPC feasibility spike. These were not part of the original M4-M5.1 scope; packaging/checksums belong to M6/release preparation, while MCP/RPC remain later optional packages (v0.17-v0.18).
- **Not added in this milestone:** voice/DAVE, RPC, MCP, brokers, cross-process coordination, authenticated Discord operations, publication, pushes, release tags, billing/security changes and upstream compiler changes.
