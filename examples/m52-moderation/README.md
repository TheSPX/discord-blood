# M5.2 permission-gated moderation command

Demonstrates `@bdiscord.Command(permission: 8192)` on a derived command and a safe offline moderation stub. The simulator reports `denied` without the permission and `ok` with `--permissions 8192`.

```sh
blood check examples/m52-moderation
blood run examples/m52-moderation -- try warn --option user=123 --option reason=spam --json
blood run examples/m52-moderation -- try warn --option user=123 --option reason=spam --permissions 8192 --json
```
