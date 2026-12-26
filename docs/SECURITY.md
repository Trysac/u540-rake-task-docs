# Security notes

## Threat model

The gem `u540-rake-task-docs` reads a Rakefile and writes Markdown. The main risks are:

- **Defended, supply chain**: the gem depends only on `rake` (13.x); the lockfile is committed and installs are frozen; bundler-audit and OSV-Scanner run over `Gemfile.lock`; actions are pinned by commit SHA.
- **Defended, untrusted task text**: table cells escape pipes, and code fences and spans are longer than any backtick run, so comment text cannot break the Markdown structure.
- **Defended, error leakage**: messages never contain more than 200 characters of input and a failed load never echoes the Rakefile source.
- **Defended, size and resource use**: Rakefiles above 1 MiB, more than 5000 tasks, and comment blocks beyond 200 lines or 2000 characters per line are rejected or cut off.
- **Not defended, code evaluation**: loading a Rakefile evaluates its top-level Ruby code exactly as `rake` does. Only document Rakefiles you trust.
- **Not defended, secrets in output**: any text written in a comment or example is copied into the generated file.
- **Not defended, output consumers**: HTML escaping and web-framework integration are out of scope.

To report a vulnerability, see [SECURITY.md](../SECURITY.md).
