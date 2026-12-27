## Summary

Describe the change and why it is needed.

## Type of change

- [ ] Security fix
- [ ] Bug fix
- [ ] Feature / API addition
- [ ] Documentation / presentation
- [ ] Tests
- [ ] CI / tooling

## Compatibility

- [ ] Public API changes are additive and source-compatible
- [ ] All existing tests are preserved
- [ ] No dependency changes (or explain below)
- [ ] Blood-native implementation and tests

## Verification

Report the actual commands and results:

```sh
blood check apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench
blood lint apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench
blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello
blood build --dev apps/bdiscord-cli -o bdiscord
blood build --dev apps/hello -o showcase
```

## Security and privacy

- [ ] No tokens, private IDs, personal paths, logs or `.env` files added
- [ ] Security implications documented in `SECURITY.md` / `docs/API.md` where relevant
- [ ] No history rewrite, release deletion, billing change or publication in this PR

## Documentation and presentation

- [ ] Current-facing version references, installation commands and links updated
- [ ] README or documentation rendered/previewed where relevant
- [ ] Historical records placed in `docs/history/` where appropriate

## Remaining limitations

List any unverified behavior or follow-up work.
