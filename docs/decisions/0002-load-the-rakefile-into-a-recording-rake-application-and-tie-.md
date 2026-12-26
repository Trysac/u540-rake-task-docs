# Load the Rakefile into a recording Rake application and tie doc comments to tasks by position

Status: accepted (generated, pending human review)

## Context

The gem must document tasks (arguments, prerequisites, descriptions) from a Rakefile without running any task, and must read @arg and @example comments that Rake itself discards. Rake's own task location tracking relies on parsing backtrace text and breaks across Ruby versions, and parsing the Rakefile by hand cannot reliably find namespaces, argument lists or prerequisites.

## Decision

Load the Rakefile with Kernel.load inside Rake.with_application, using a Rake::Application subclass that overrides define_task to record the Rakefile line from caller_locations. Task names, descriptions, arguments and prerequisites come from the loaded Rake tasks. A task's comment block is the contiguous comment lines above the desc line that directly precedes the recorded definition line. The result is a frozen String subclass (Document) that also carries the warnings.

## Consequences

No task runs and the caller's Rake application is untouched, but the Rakefile's top-level Ruby code is evaluated, so only trusted Rakefiles should be documented. Doc comments only count when desc is directly above the task and the comments are directly above desc. The runtime dependency on rake (>=13,<14) is required. Tasks defined through helper code in another file get no doc comments because no frame of the Rakefile matches.
