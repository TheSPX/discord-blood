# Architecture

The 0.9.0 preview routes Gateway deliveries through Client.dispatch_at with a DispatchState owned by StreamState. Interaction deduplication precedes dispatch. Module checks run before observers and the single responder. The queue and callback workers remain separate. The reminder scheduler runs after heartbeat processing on an established connection and only attempts nonblocking admission to the message queue. Command list comparison and REST writes run outside the Gateway loop. See [Workshop](WORKSHOP.md).

| Module | Responsibility |
|---|---|
| `views.blood` | Owner-bound panels held by the Gateway dispatch state |
| `forms.blood` | Input parsing and modal schemas |
| `worker_limits.blood` | Shared per-run cooldowns with no lock held across network calls |
| `client.blood` | `Client` (routes, prefix, intents), `Event`, `Reply`, dispatch, slash metadata |
| `gateway.blood` | WebSocket session: identify/resume, heartbeat, reconnect decisions, built-in handlers |
| `transport.blood` | Injectable `GatewayTransport` service and `GatewayTransport.Live` (`http.WsConn`) layer; mutex held only around connection slots; structured `GatewayTransportErrorKind` classification (`Timeout`, `Closed`, `Transport`, `Protocol`, `Fatal`) with redacted details |
| `session.blood` | Deterministic `GatewaySession` state machine and `RunReport` (including identifier-free `diagnostics_json`) |
| `workers.blood` | Bounded acknowledgement and delivery workers (channels) |
| `automod.blood` | AutoModeration models, builders, constants and REST endpoints |
| `guild_settings.blood` | Welcome screen, widgets, vanity URL, templates, onboarding, integrations and incidents |
| `stage_soundboard.blood` | Stage instances, soundboard sounds, application emojis and sticker packs |
| `monetization.blood` | Entitlements, SKUs and subscriptions |
| `channels.blood` | Channel extras: computed member/role permissions, voice status, channel following and Group DM recipients |
| `audit.blood` | Typed audit-log parsing using borrowed JSON views |
| `discord.blood` | REST transport, JSON helpers, payload builders, `slash_commands_json` |
| `ratelimit.blood` | Rate-limit header parsing, fractional delays, jittered backoff |
| `api.blood` | `Rest` facade (send/edit/delete/react, `get_cached`), `Client.register`, `Client.start` |
| `messages.blood` | `Card` (classic embed + buttons + select) and single-input `modal()` |
| `builders.blood` | `EmbedBuilder`, `RowBuilder`, `ModalBuilder`, `PanelBuilder` (Components V2), `SlashBuilder` |
| `cache.blood` | Bounded TTL `Cache` |
| `permissions.blood` | Permission bits, `has_permission`, `valid_id`, command permissions |
| `purge.blood` | Snowflake age checks and single-vs-bulk purge planning |
| `interactions.blood` | Duplicate interaction tracking, ack acceptance |
| `main.blood` | CLI (`bdiscord`) over the same library |

Handlers are named Blood functions (`fn(Event) -> Reply`) stored in `Client.routes`; a reply is a
`Reply` (message data, kind 4/7/9, optional channel). Dispatch is linear in routes, which keeps
the API small and readable.

## Following a deferred reply

The callback worker acknowledges the interaction before handing the job to the work queue. A full queue skips the command and triggers a “Busy” edit. Both edit paths use `deliver_edit` in [workers.blood](../apps/bdiscord/workers.blood). [DeliveryMetrics](../apps/bdiscord/delivery.blood) records the acknowledgement and edit separately. A single interaction can therefore have a successful acknowledgement, a saturated queue and a failed edit.

The rate book uses the latest applicable deadline across the direct route, mapped bucket and global limit. An in-flight response can reveal a bucket after a route has already received a 429. Keeping the direct deadline effective prevents an early retry.
