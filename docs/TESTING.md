# Testing

## Running

```sh
bundle exec rspec        # specs, property specs included
ruby scripts/check.rb    # every gate, as CI runs it
```

## Layout

Specs live in `spec/`, mirroring `lib/` (`spec/trysac/rake_task_docs/*_spec.rb`), and start with `require "spec_helper"`. Fixtures and golden files go in `spec/fixtures/`.

## Coverage

The specs cover the public API: `generate` (output, warnings, strict mode, missing Rakefile errors), `Loader` (load failures, size and task-count limits, restoration of Rake state), `CommentParser` (valid and malformed tags), `Renderer` (grouping, sorting, determinism) and `Tasks` (`docs:generate` and `docs:check`, including a separate-process check of exit codes 0 and 1).

## Policy

- Specs are deterministic: no network, and no dependence on test order.
- Each bug fix starts with a failing spec that reproduces it.
