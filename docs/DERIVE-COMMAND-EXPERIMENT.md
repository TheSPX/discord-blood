# Derive-based command declaration experiment (0.16.0 M5)

Date: 2026-12-29. Toolchain: Blood 0.0.25, Windows x86-64. The experiment ran in an isolated temporary package (`C:\Users\PC\AppData\Local\Temp\blood-derive-experiment`) and did not modify the SDK or compiler.

## Question

Can Blood's `@deriver`/`std.meta` mechanism generate command metadata/registration from a declaration, so `bdiscord` could offer a derive-based command model in addition to `ApplicationCommandSpec`?

## Experiment

The package declared two custom derives:

```blood
@deriver(derive_command, uses: [])
pub trait CommandDecl {
    fn command_name() -> str;
}

@budget(max_steps: 1000000)
pub fn derive_command(s: std.meta.Schema) -> std.meta.DerivePlan {
    let info = std.meta.def_info(s, s.target);
    let b = std.meta.builder(s);
    let body = std.meta.push_expr(mut b, std.meta.ExprNode.Lit {
        lit: std.meta.Literal.Str { value: info.name.clone() },
    });
    let fns: Vec<std.meta.ImplFn> = [
        std.meta.ImplFn { name: "command_name", overflow: std.meta.OverflowMode.Default, body },
    ];
    std.meta.emit(b, fns)
}

@derive(CommandDecl)
pub struct PingCommand {}

@deriver(derive_fn, uses: [])
pub trait CommandFn {
    fn command_name() -> str;
}

@budget(max_steps: 1000000)
pub fn derive_fn(s: std.meta.Schema) -> std.meta.DerivePlan {
    let info = std.meta.def_info(s, s.target);
    let b = std.meta.builder(s);
    let body = std.meta.push_expr(mut b, std.meta.ExprNode.Lit {
        lit: std.meta.Literal.Str { value: info.name.clone() },
    });
    let params: Vec<std.meta.ParamSig> = [];
    let ret = std.meta.push_ty(mut b, std.meta.TyNode.Str);
    std.meta.define(b, params, ret, body)
}

@derive(CommandFn)
fn ping() -> str { "pong" }

test "derive emits command metadata" {
    assert PingCommand.command_name() == "PingCommand"
    assert CommandFn_for_ping() == "ping"
}
```

Result: `blood test --engine native .` → `ok listed=0 picked=1 executed=1 passed=1 failed=0 skipped=0 refused=0`.

## Findings

- **Struct derives work:** a custom deriver can inspect `std.meta.Schema`/`DefInfo` and emit trait impl functions. It can therefore generate metadata accessors (name, description, option list) from a struct declaration.
- **Function derives work:** `@derive(Trait)` on a function emits `Trait_for_<name>` (the same convention as `http.Route`'s `Route_for_<name>`). The deriver can reference the target function (`s.target`) and emit a registration/spec function that calls it.
- **Attributes are available on parameters** through `@deriver(..., attrs: ...)` (as `http.Route` does), and `std.meta.def_attrs` exposes header attributes. A command deriver would still need a new attribute/struct convention for command name, description, options, permissions and cooldown because the existing typed handler signature `fn(CommandContext, StateStore) -> Result<Reply, CommandError>` carries no option metadata.
- **Compiler coupling:** the deriver must be written against `std.meta`'s AST builder and `@budget` rules, and generated code must be checked by the compiler. This is feasible but is a new public declaration surface, not a small wrapper around `ApplicationCommandSpec`.

## Decision

M5 keeps `ApplicationCommandSpec` as the canonical typed command model and adds `Client.command_spec_typed` / `CommandModule.command_spec_typed` plus metadata/help helpers. A derive-based command declaration is feasible on Blood 0.0.25 but was **not committed** in M5: it would require a new attribute schema, a compiler-coupled deriver, and a second declaration path to maintain. It is recorded as a future developer-experience option after the canonical typed path is documented and exercised by consumers.

**M5.2 update:** the experiment was rerun under Blood 0.0.26 and passed `1/1`. M5.2 now implements the opt-in `@derive(bdiscord.Command)` API on top of `ApplicationCommandSpec`; see [M5.2-COMMAND-DECLARATIONS.md](M5.2-COMMAND-DECLARATIONS.md).
