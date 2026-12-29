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

Run it offline from this directory (or from the repository root):

```sh
blood run .
```

The dependency uses the workspace-relative `.Path { path: "../../apps/bdiscord" }` so the example
checks and runs without a network fetch or a local-only Git tag. When the milestone is published,
replace it with the published release tag if you want to run the example outside this repository.
