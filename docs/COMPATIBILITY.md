# Compatibility guardrails

**Baseline:** `v0.12.1-preview`, merge commit `3120dd984c00daf79d1c43cba7bb9de3a5a5a9ce`, 441 native tests.

## Rules for v0.13.0

1. **Additive public API only.** Do not remove or rename existing public functions, structs, fields, constants or enum variants.
2. **Defaulted fields for struct extensions.** New fields on public structs must have defaults so existing struct literals remain source-compatible. This applies to `ClientConfig`, `Client`, `Reply`, `Route`, `Delivery`, `DeliveryMetrics`, `CommandFailure`, `RunSignals` and `DispatchState`.
3. **Legacy handler signatures stay valid.** `fn(Event) -> Reply`, `fn(Event) -> Result<Reply, str>`, `CommandModule.command`, `Client.command`, `Client.slash`, `Client.on` and `Client.on_failure` keep their existing behavior.
4. **Legacy literals stay valid.** `Reply { kind: 5 }`, `CommandFailure { kind: ..., command: ... }`, `Delivery { ... }`, `RunReport { ... }` and `RunSignals { ... }` without new fields must compile.
5. **Existing diagnostics keys stay present.** `RunReport.diagnostics_json` may add keys but must not remove or rename existing ones.
6. **No test deletions.** All 441 baseline tests remain present and passing. New tests are additive.
7. **No new runtime dependency or language.** SDK and test implementation remain Blood; no Studio application and no upstream `std`/`pkg` changes.
8. **Feasibility adaptations are documented.** Blood 0.0.24 stored handlers cannot carry `needs`, so typed handlers receive `StateStore` explicitly and plan REST work with `Reply.action`; the worker executes actions with the shared rate book.

## Verification

- `blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello`
- `blood check apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench`
- `blood lint apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench`
- `blood bench apps/bdiscord-bench`
- Fresh consumer install from the candidate tag before release.
