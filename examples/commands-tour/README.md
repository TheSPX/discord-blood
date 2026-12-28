# Commands tour (0.16.0 M3)

An offline, general-purpose tour of the M3 additions. It builds payloads and parses a sample
interaction without a token, network request or Discord connection:

- typed `ApplicationCommandSpec` with localization, contexts, integration types and options;
- `CommandDeploymentConfig` read-only planning defaults;
- interaction metadata, authorizing integration owners and resolved data;
- autocomplete `suggestions_pairs`;
- modal text display and described inputs;
- Components V2 File, Collapsible, Overflow Menu, Menu Action Item, media gallery and thumbnail
  builders;
- deferred ephemeral replies and builder-based follow-ups.

Run it from this directory after the M3 candidate tag exists:

```sh
blood run .
```

The dependency points at the local M3 candidate tag `v0.16.0-m3-candidate`; replace it with the
published release tag once the milestone is released.
