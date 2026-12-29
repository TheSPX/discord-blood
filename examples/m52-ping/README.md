# M5.2 minimal ping bot

This example declares `ping` with `@derive(bdiscord.Command)` and also registers a `legacy-ping` command with the pre-M5.2 `ApplicationCommandSpec` + `command_spec_typed` path so both approaches compile side by side.

```sh
blood check examples/m52-ping
blood run examples/m52-ping -- try ping --json
blood run examples/m52-ping -- try legacy-ping --json
blood run examples/m52-ping -- inspect --json
```

The derived declaration is the struct and doc comment:

```blood
/// Reply with Pong.
@derive(bdiscord.Command)
pub struct Ping {}
```

Registration is `bot.command_decl<Ping>(ping_handler)`. The legacy path needs a separate `ApplicationCommandSpec.new(...)`, explicit description, and `command_spec_typed(...)`; the derive path derives the name from the type, the description from the doc comment, and the typed parser from the declaration. `main` uses `bdiscord.simulator_main(app)` so the example runs without a token or Discord connection; `app()` can be passed to the live client entry points when credentials are configured.
