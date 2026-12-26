# Architecture

`rake-task-docs` turns a Rakefile into Markdown. It never runs a task.

## Flow

1. `Trysac::RakeTaskDocs.generate` calls `Loader.tasks(path)`.
2. `Loader` checks the file (exists, at most `MAX_RAKEFILE_BYTES`) and loads it with `Kernel.load` inside `Rake.with_application`, using a private `RecordingApplication` (a `Rake::Application` subclass). Task metadata recording is switched on and Ruby warnings are silenced during the load; both are restored afterwards. Failures become `Error` with code `rakefile_load_failed` and never echo the source.
3. `RecordingApplication#define_task` records the Rakefile line of each definition, found from `caller_locations`.
4. For each task, `Loader` looks at the line above the definition. If it is a `desc` line, the contiguous comment lines above it (at most `MAX_COMMENT_LINES`) are the documentation block.
5. `CommentParser` reads `@arg name [Type] text (default: value)` and `@example command` tags, and reports malformed, repeated or empty tags as problems.
6. `Renderer` selects tasks (those with a description, or all with `all: true`), sorts them by name, groups them by namespace (top-level first) and renders Markdown. It returns a `Document`, a frozen `String` with a `warnings` list. `Text` escapes untrusted text: table cells escape pipes, and code fences and spans are longer than any backtick run.
7. `Tasks` defines `docs:generate` (writes the file with `File.binwrite`) and `docs:check` (byte comparison, raises `Error` with code `out_of_date`, writes nothing).

## Errors

`Error` (an `ArgumentError`) is the single base class and carries a stable `code`: `rakefile_not_found`, `rakefile_too_large`, `too_many_tasks`, `rakefile_load_failed`, `out_of_date`. `StrictError` (code `strict`) carries the warnings. Messages never contain more than 200 characters of input.

## Determinism

Tasks and groups are sorted, the output has no timestamps and ends with one newline, so two runs give identical bytes.

## Decisions

- A Rakefile is loaded into its own application so the caller's Rake state is untouched; the specs check that the application, `$VERBOSE` and the metadata flag are restored.
- The comment block is tied to a task by position (the `desc` line directly above the definition), not by name.
- `blank_input_error.rb` is an empty placeholder left from the template and is not required by anything.
