# M5.2 command groups and subcommands

Demonstrates an enum-derived command with subcommand groups (`member`, `role`) and leaf subcommands (`show`, `add`). Use `--subcommand` with `bdiscord try`.

```sh
blood check examples/m52-groups
blood run examples/m52-groups -- try admin --subcommand "role add" --option user=123 --option role=456 --json
```
