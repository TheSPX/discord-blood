# Developer-experience tour

Offline tour of the 0.13 SDK additions: config validation, typed commands, middleware, bounded state, component routing with owner/permission checks, declarative scheduled tasks, structured logging redaction and diagnostics.

This is a small SDK example, not a functional bot. It uses no token, network request or Discord connection.

This folder is a template for an independent Blood project (not a workspace member). Follow [docs/INSTALL.md](../../docs/INSTALL.md), then copy `package.blood` and `main.blood` into the project and run:

```sh
blood pkg lock
blood check
blood build --dev dx_tour.main -o dx-tour
./dx-tour
```

The program prints the dispatched command reply, component reply, redacted log JSON, client description and diagnostics JSON, then exits 0.

The manifest targets the `v0.13.1-preview` hotfix candidate tag. Until that tag is published, use the published `v0.13.0-preview` tag or the workspace package as described in [docs/INSTALL.md](../../docs/INSTALL.md).
