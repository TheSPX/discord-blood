# Minimal Discord Blood bot

This folder is a template for an independent Blood project. It is not a workspace member.

Follow [docs/INSTALL.md](../../docs/INSTALL.md) for the exact commands. In short:

```sh
blood new mybot
cd mybot
blood pkg add github:ayoubboto/discord-blood@v0.16.0-preview --path apps/bdiscord --dry-run
# paste the printed Grant lines into package.blood, then:
blood pkg add github:ayoubboto/discord-blood@v0.16.0-preview --path apps/bdiscord
# add the caps list to the generated bdiscord dependency and, for Blood 0.0.26 code that
# references http directly, add the direct http dependency shown in package.blood here
blood pkg lock
# copy main.blood from this folder
blood check
blood build --dev mybot.main -o mybot
DISCORD_BOT_TOKEN=... ./mybot
```

The `package.blood` in this folder shows the final manifest after `blood pkg add` and adding the dependency `caps`. The `main.blood` is the minimal `/ping` bot. Without `DISCORD_BOT_TOKEN`, the built program prints `Set DISCORD_BOT_TOKEN` and exits with code 2.
