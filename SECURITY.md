# Security Policy

## Supported versions

| Version | Status |
| --- | --- |
| `v0.13.1-preview` | Prepared security and repository quality hotfix candidate (publication pending review) |
| `v0.13.0-preview` | Current published pre-release |
| Older previews | Unsupported |

The 0.13.1 hotfix is additive on top of `v0.13.0-preview`: all 492 baseline tests remain present and 15 Blood-native security regression tests were added (507 total). Blood 0.0.24 is required.

## Reporting a vulnerability

Use GitHub's private vulnerability reporting for this repository (Security → Report a vulnerability). If private reporting is unavailable, open a minimal issue asking for a private channel; do not include exploit details, tokens, private server/channel IDs or other sensitive data in a public issue.

Please include the affected version, a minimal reproduction, and the impact. Do not test against production credentials, production guilds or real moderation data.

## Credential handling

- The bot token is read from the configured environment variable (`DISCORD_BOT_TOKEN` by default). The SDK does not write it to a file or log it.
- The token is sent only in the `Authorization: Bot <token>` header and Gateway IDENTIFY/RESUME frames over TLS. It is not included in interaction callback or webhook-token execution requests.
- `Webhook` and `GroupDmRecipient` Show output redacts tokens; `FileUpload` Show output excludes uploaded bytes; `RestReply` Show output redacts the response body and sanitizes the bucket. Read `RestReply.body` explicitly when needed and do not log it.
- Interaction tokens stay in worker job paths in memory. `Delivery` is not printable, and `RunReport.diagnostics_json` contains counters/classifications only.
- `LogRecord.redacted()` replaces values for credential-like field keys (`token`, `secret`, `authorization`, `password`, `passwd`, `pwd`, `cookie`, `url`, `credential`, `key`, `session`, `bearer`, `signature`, `webhook`, `oauth`, `auth` exact/underscore forms, `authentication`). **Caller-provided `message` text is not automatically sanitized**; keep secrets out of `message`. SDK-emitted messages never include tokens.
- Raw payload helpers (`Reply.followup_data`, `Reply.edit_original_data`, `DeferredPlan.edit_data`, `Rest.request`, `Rest.request_multipart`, etc.) are the caller's responsibility. Built-in message builders disable automatic mentions with `allowed_mentions: {"parse": []}`; raw payloads must do the same when needed.

## Authorization and input validation

- Permission checks fail closed: a missing or malformed `member.permissions` reads as 0. Administrator (`1 << 3`) implies every permission.
- `/purge`, `/role`, `/channel` and `/thread` require Manage Messages, Manage Roles, Manage Channels and Create Public Threads respectively at runtime and at registration (`default_member_permissions`).
- Parameterized `ComponentRoute` handlers enforce `require_permission`, route `Check`s, module and route guards, module and route middleware, module failure handlers and `owner_param` before the handler runs. Exact component routes registered with `Client.on` or `CommandModule.component` rely on module guards or handler checks.
- Autocomplete evaluates the parent slash command's permission, guards, `Check`s and middleware before the autocomplete route.
- `Client.interaction_scope` can restrict inbound interactions to one guild/channel; invalid scope IDs fail closed.
- REST paths reject traversal, control characters and backslashes; webhook tokens reject path/query characters; `Rest.get_cached` does not cache `/webhooks/` or `/interactions/` paths; `GatewayTransport.Live` rejects non-Discord or non-`wss://` gateway URLs.
- Duplicate interactions are ignored using a bounded, time-limited record. A deferred command whose acknowledgement is rejected is never executed.
- Worker queues, caches, rate books, tasks, deferred plans, `StateStore` and collector registration are bounded (`MAX_COLLECTORS` = 256). `StateStore` is in-memory only; cleared rows are zeroed.
- `sanitize_terminal` strips C0/C1 controls, DEL, bidi controls, zero-width controls and line/paragraph separators while preserving printable Unicode. CLI output sanitizes API-derived text and successful response bodies.

## Known limitations

- **TLS/crypto are unaudited:** Blood's `pkg/tls` is pre-alpha. Use an isolated development application and a private guild; do not use production credentials or administrator grants.
- No HTTP interaction signature verification, OAuth2 command permissions or voice/DAVE support is claimed.
- Live verification is Windows x86-64 only; live Linux networking is unverified. GitHub Actions remains blocked by the billing restriction.
- Caller-provided log messages and raw payloads are not automatically sanitized or mention-limited.
- The 0.13.1 hotfix has not been live-verified; it preserves the 0.13.0-preview live verification record and adds offline security regression tests.

## Historical privacy note

The published `v0.13.0-preview` documentation and release assets included a private test category identifier and mixed-encoding documentation. Current documentation redacts the identifier and is valid UTF-8; published releases and Git history were not rewritten or deleted. Some historical merge commits use a personal author email address; future commits should use the GitHub noreply address. Do not repeat private identifiers or personal contact details in issues, pull requests or logs.
