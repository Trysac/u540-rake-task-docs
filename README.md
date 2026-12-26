# rake-task-docs

[![CI](https://github.com/Trysac/u540-rake-task-docs/actions/workflows/ci.yml/badge.svg)](https://github.com/Trysac/u540-rake-task-docs/actions/workflows/ci.yml)

Generates Markdown documentation for Rake tasks: arguments with defaults, prerequisites and runnable examples taken from the Rakefile.

`rake -T` shows one line per task and hides arguments, defaults and prerequisites, so team documentation is written by hand and goes stale. This gem builds it from the loaded Rakefile and can fail CI when it is out of date.

## Installation

The package is not published. Install it from the repository by adding this line to your `Gemfile`:

```ruby
gem "u540-rake-task-docs", git: "https://github.com/Trysac/u540-rake-task-docs"
```

Then run `bundle install`. Ruby 4.0 or newer and the `rake` gem (13.x) are required.

## Usage

### From Ruby

```ruby
require "trysac/rake_task_docs"
require "tmpdir"
Dir.mktmpdir do |dir|
  path = File.join(dir, "Rakefile")
  File.write(path, "desc 'Greet a person'\ntask :hello, [:name]\n")
  puts Trysac::RakeTaskDocs.generate(rakefile: path)
end
```

`generate(rakefile: "Rakefile", all: false, strict: false)` returns a frozen `String` (`Trysac::RakeTaskDocs::Document`) whose `warnings` method lists problems found in the comments. With `strict: true` it raises `Trysac::RakeTaskDocs::StrictError` instead. A missing Rakefile raises `Trysac::RakeTaskDocs::Error` with `Rakefile not found: <path>`.

### Documenting a task

Comment lines directly above `desc` describe the arguments and give examples:

```ruby
# @arg name [String] person to greet (default: world)
# @example rake hello[Ana]
desc "Greet a person"
task :hello, [:name]
```

This gives a section headed `hello` with the description, the usage `rake hello[name]`, a table with the columns Argument, Type, Description and Default, and a fenced block listing the examples in the order written.

Tasks are grouped by namespace (top-level tasks first) and sorted by name. Tasks without `desc` are left out unless `all: true` is given. Two runs give identical bytes. An `@arg` the task does not declare gives a warning such as `hello: @arg nme is not an argument of the task`.

### Rake tasks

Add the tasks to your Rakefile:

```ruby
require "trysac/rake_task_docs"

Trysac::RakeTaskDocs::Tasks.new(rakefile: "Rakefile", output: "TASKS.md")
```

- `rake docs:generate` writes `TASKS.md`.
- `rake docs:check` fails with `TASKS.md is out of date` when the file differs and writes nothing, so it can run in CI.

`Tasks.new` also accepts `all:`, `strict:` and `err:` (where warnings are printed, default `$stderr`). The gem installs no program.

## Limits

A Rakefile larger than 1 MiB, with more than 5000 tasks, or that fails to load raises `Trysac::RakeTaskDocs::Error` with a stable `code`. Comment blocks above `desc` are read up to 200 lines, each line up to 2000 characters.

## Security note

Loading a Rakefile evaluates its top-level Ruby code, exactly like `rake` does. Tasks are never run, but only document Rakefiles you trust. Output, HTML and web-framework integrations are out of scope. See [docs/SECURITY.md](docs/SECURITY.md).

## How to verify

```sh
bundle install
bundle exec rspec
ruby scripts/check.rb
```

The specs use no network. One spec starts `rake docs:check` as a separate process and checks exit code 0 when the file is current and 1 when it is out of date.

## License

MIT.
