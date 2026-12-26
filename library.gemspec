# frozen_string_literal: true

# Factory-owned file: agents must not edit it. The gem's runtime dependencies are added by
# `ruby scripts/add_dependency.rb`; its version lives in lib/trysac/rake_task_docs/version.rb (the release manager).
#
# The version is read from the file, not required: Bundler evaluates this gemspec before SimpleCov starts, and a
# required version.rb would count as uncovered. The optional carriage return keeps the match on a CRLF checkout.
Gem::Specification.new do |spec|
  spec.name = "u540-rake-task-docs"
  spec.version = File.read(File.join(__dir__, "lib/trysac/rake_task_docs/version.rb"))[/^\s*VERSION = "([^"]+)"\r?$/, 1]
  spec.authors = ["Miguel Gomez"]
  spec.summary = <<~SUMMARY.strip
    Generates Markdown documentation for Rake tasks: arguments with defaults, prerequisites and runnable examples taken from the Rakefile
  SUMMARY
  # `gem build --strict` (the lint gate) warns when the description repeats the summary.
  spec.description = "#{spec.summary} A Ruby library built by the Trysac software factory."
  spec.homepage = "https://github.com/Trysac/u540-rake-task-docs"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 4.0"

  spec.metadata["source_code_uri"] = "https://github.com/Trysac/u540-rake-task-docs"
  spec.metadata["changelog_uri"] = "https://github.com/Trysac/u540-rake-task-docs/blob/main/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir["lib/**/*.rb", "CHANGELOG.md", "LICENSE", "README.md"]
  spec.require_paths = ["lib"]

  spec.add_dependency "rake", ">=13", "<14"
end
