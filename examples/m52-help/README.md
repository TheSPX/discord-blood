# M5.2 automatic help generation

Demonstrates help text generated from derived command declarations and doc comments. `inspect --json` also exposes the generated schemas and read-only deployment plan.

```sh
blood check examples/m52-help
blood run examples/m52-help -- try ping --json
blood run examples/m52-help -- inspect --json
blood test --engine native examples/m52-help
```
