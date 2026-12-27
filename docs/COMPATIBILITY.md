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

## Scope correction

Discord Blood is a universal Discord SDK. v0.13.0 does not include a reference bot or any product-specific example. A standalone general-purpose Discord bot demonstration is deferred until separate approval.

## StateStore capacity limits

`StateStore` is a fixed-size, in-memory, lock-protected store:

- Maximum live entries: `STATE_MAX_ENTRIES = 32` (`StateStore.new(cap, ttl)` clamps larger values to 32).
- Maximum key length: `STATE_KEY_BYTES = 32` UTF-8 bytes.
- Maximum value length: `STATE_VALUE_BYTES = 128` UTF-8 bytes.
- Storage is a fixed array of atomic words (32 rows × 24 words); there is no heap growth with capacity or use.
- `StateStore.new` accepts a smaller capacity for tighter bounds. Capacity is safe to configure from 0 to 32; values above 32 are clamped, never allocated.
- Durable persistence is application-owned. `StateStore` is not a database and is lost on process exit.

## Cooperative shutdown limits

- `RunControl` is cooperative. It cannot forcibly terminate arbitrary handlers or in-flight HTTP calls.
- `shutdown_grace_ms` is validated but is not a hard preemption deadline.
- On stop, the Gateway loop exits between socket operations, urgent acknowledgements drain, and the delivery worker stops after its current job.
- Remaining queued jobs are reported in `RunReport.unfinished_jobs`; remaining urgent acknowledgements are reported in `RunReport.unfinished_acks` when a worker fails. `merge_worker_failure` preserves both counters.
- `unfinished_acks` is normally 0 because the callback worker drains urgent acknowledgements; a failed callback worker records the remaining queue length.

## Dispatch locking

`DispatchState` uses a bounded try-lock. A contended dispatch returns a safe `Busy. Try again shortly.` reply instead of spinning indefinitely or silently deadlocking. The lock is held while the handler runs, so slow handlers should use `Reply.defer_plan` to acknowledge first; a handler must not recursively dispatch on the same `DispatchState`.

## Deferred work feasibility

Blood 0.0.24 function pointers are not `Portable` and cannot cross the bounded worker queues. Acknowledgement-first deferred work is therefore a bounded `DeferredPlan` (edit, delete, follow-ups, REST actions) applied only after the callback POST succeeds. It never sends a second acknowledgement and never carries the interaction token.

## Component authorization

`ComponentRoute` parameters are routing data only. Ownership (`owner_param`), permission masks (`require_permission`) and `Check`s are evaluated server-side before the handler runs. Handlers must still verify resource ownership and authorization through their own server-side lookups; custom-id parameters never replace those checks.

## Verification

- `blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello`
- `blood check apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench`
- `blood lint apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench`
- `blood bench apps/bdiscord-bench`
- Fresh consumer install from the candidate tag before release.
