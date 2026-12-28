# Developer-experience tour

Offline tour of the SDK additions: config validation, typed commands, middleware, bounded state, component routing with owner/permission checks, declarative scheduled tasks, structured logging redaction (including the 0.15 credential keys), application-permission checks and diagnostics.

This is a small SDK example, not a functional bot. It uses no token, network request or Discord connection.

This folder is a template for an independent Blood project (not a workspace member). Follow [docs/INSTALL.md](../../docs/INSTALL.md), then copy `package.blood` and `main.blood` into the project and run:

```sh
blood pkg lock
blood check
blood build --dev dx_tour.main -o dx-tour
./dx-tour
```

The program prints the dispatched command reply, application-permission check, component reply, redacted log JSON, client description and diagnostics JSON, then exits 0.

The manifest targets the `v0.15.0-preview` release-candidate tag (local tag; not yet published). See [docs/INSTALL.md](../../docs/INSTALL.md) for the full installation steps.
