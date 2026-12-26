# frozen_string_literal: true

require_relative "rake_task_docs/version"
require_relative "rake_task_docs/blank_input_error"
require_relative "rake_task_docs/text"

# The namespace of the Trysac factory's Ruby libraries.
module Trysac
  # Generates Markdown documentation for Rake tasks: arguments with defaults, prerequisites and runnable examples taken from the Rakefile
  module RakeTaskDocs
  end
end
