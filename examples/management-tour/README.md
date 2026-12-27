# Management tour

An offline Blood example for the 0.11.0 management, moderation, event, collector and attachment APIs. It builds payloads and parses fixtures without a token, network request or Discord connection.

```sh
blood check
blood build --dev management_tour.main -o management-tour
./management-tour
```

The example prints permission calculations, an audit-log summary, a scheduled-event payload, a reaction-collector result, a multipart upload size, and parsed invite/emoji/sticker fixtures. It does not call Discord and does not perform destructive operations.
