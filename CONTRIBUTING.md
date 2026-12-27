# Contributing

Thanks for helping improve Discord Blood. The SDK, examples and tests are Blood-native.

## Ground rules

- Everything in the SDK and tests is Blood: no Python, JavaScript, Rust, Go or extra C.
- Keep `blood lint` at 0 findings: every public function must be reached by production code (the example app counts) and covered by a test.
- Never add a test that needs a real token or hits Discord. Use deterministic Blood-native tests and HTTP/Gateway stubs.
- Document every limit you enforce in a builder with a constant and a test.
- Do not include tokens, private server/channel IDs, personal filesystem paths, logs or `.env` files in commits, issues or pull requests.
- Use the GitHub noreply address for commit author email when possible.
- Do not rewrite history, delete published releases or change billing settings as part of a normal contribution.

## Build and verify

Run these commands from the workspace root (the directory containing `workspace.blood`) with Blood 0.0.24 and a native linker:

```sh
blood check apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench
blood lint apps/bdiscord apps/bdiscord-cli apps/hello apps/bdiscord-bench
blood test --engine native apps/bdiscord apps/bdiscord-cli apps/hello
blood build --dev apps/bdiscord-cli -o bdiscord
blood build --dev apps/hello -o showcase
./bdiscord --version
./showcase --demo
```

On Windows use `.\bdiscord.exe` and `.\showcase.exe`. The CLI entry point is `apps/bdiscord-cli`; `apps/bdiscord` is the library package. Benchmarks live in `apps/bdiscord-bench` and are run separately with `blood bench apps/bdiscord-bench --samples 10 --min-ms 200 --json`.

## Tests and security fixes

- Preserve existing tests; add focused regression tests for every security or behavior fix.
- Keep public API changes additive and source-compatible. New public struct fields must have defaults.
- For security issues, follow [SECURITY.md](SECURITY.md) and avoid posting exploit details or secrets publicly.
- When changing authorization, logging, transport, rate-limit or input-validation behavior, update [SECURITY.md](SECURITY.md), [docs/API.md](docs/API.md), [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) and [CHANGELOG.md](CHANGELOG.md) as appropriate.

## Documentation

- Keep Markdown valid UTF-8 and use proper Unicode punctuation.
- Update current-facing version references, installation commands and links when preparing a release.
- Historical release notes and migration sections should remain accurate for their version; do not rewrite published history.

## Pull requests

1. Create a focused branch from the current release or hotfix base.
2. Make small, reviewable commits with clear messages.
3. Run the verification commands above and report the actual results.
4. Describe behavior changes, compatibility impact, security implications and any remaining limitations.
5. Do not tag, package or publish a release without separate approval.
