# Feature tour

Offline tour of the 0.10.0 additions: context menu dispatch, modern modal controls, extended select/button rows, advanced Components V2, polls, webhook URL parsing, thread parsing and slash metadata/localization.

This folder is a template for an independent Blood project (not a workspace member). Follow [docs/INSTALL.md](../../docs/INSTALL.md), then copy `package.blood` and `main.blood` into the project and run:

```sh
blood pkg lock
blood check
blood build --dev feature_tour.main -o feature-tour
./feature-tour
```

The program prints one line per feature and exits 0. It makes no network request and needs no Discord token.
