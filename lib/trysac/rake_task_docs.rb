# frozen_string_literal: true

require "rake"
require_relative "rake_task_docs/version"
require_relative "rake_task_docs/error"
require_relative "rake_task_docs/text"
require_relative "rake_task_docs/document"
require_relative "rake_task_docs/comment_parser"
require_relative "rake_task_docs/loader"
require_relative "rake_task_docs/renderer"
require_relative "rake_task_docs/tasks"

# Namespace of the gems published under the Trysac name.
module Trysac
  # Generates Markdown documentation for the tasks of a Rakefile: arguments with defaults, prerequisites and
  # runnable examples. The Rakefile is loaded into a private Rake application and no task is ever run.
  module RakeTaskDocs
    # Largest Rakefile, in bytes, that is loaded.
    MAX_RAKEFILE_BYTES = 1_048_576

    # Largest number of tasks a Rakefile may define.
    MAX_TASKS = 5_000

    # Largest number of comment lines read above one +desc+ line.
    MAX_COMMENT_LINES = 200

    # Longest comment line, in characters, that is parsed; the rest of a longer line is ignored.
    MAX_COMMENT_LINE_LENGTH = 2_000

    # Generates the Markdown documentation of a Rakefile.
    #
    # @param rakefile [String, Pathname] path of the Rakefile
    # @param all [Boolean] also document tasks that have no +desc+
    # @param strict [Boolean] raise {StrictError} instead of returning warnings
    # @return [Document] the Markdown text; its +warnings+ list the problems found in the comments
    # @raise [Error] when the Rakefile is missing, too large, too big in tasks or cannot be loaded
    # @raise [StrictError] in strict mode when a comment produced a warning
    def self.generate(rakefile: "Rakefile", all: false, strict: false)
      document = Renderer.render(Loader.tasks(rakefile), all:)
      raise StrictError, document.warnings if strict && !document.warnings.empty?

      document
    end
  end
end
