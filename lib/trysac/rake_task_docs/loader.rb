# frozen_string_literal: true

module Trysac
  module RakeTaskDocs
    # Loads a Rakefile into a private Rake application and reads the facts of its tasks. A task is never run.
    module Loader
      # Facts about one task that are needed to document it.
      TaskInfo = Data.define(:name, :description, :arg_names, :prerequisites, :doc_lines)

      # Matches a line that starts a +desc+ call.
      DESC_LINE = /\A\s*desc[\s(]/

      # Matches a comment line.
      COMMENT_LINE = /\A\s*#/

      # A Rake application that remembers the Rakefile line on which each task was defined.
      class RecordingApplication < Rake::Application
        # @return [Hash{String => Array<Integer>}] Rakefile line numbers by task name
        attr_reader :definitions

        # @param source [String] absolute path of the Rakefile that will be loaded
        def initialize(source)
          super()
          @docs_source = source
          @definitions = Hash.new { |hash, name| hash[name] = [] }
        end

        # Defines the task like Rake does and records where the Rakefile asked for it.
        #
        # @api private
        # @return [Rake::Task] the task
        def define_task(*)
          task = super
          line = definition_line
          definitions[task.name] << line if line
          task
        end

        private

        def definition_line
          frame = caller_locations.find { |loc| loc.path == @docs_source || loc.absolute_path == @docs_source }
          frame&.lineno
        end
      end

      # Loads the Rakefile and describes its tasks.
      #
      # @param path [String, Pathname] path of the Rakefile
      # @return [Array<TaskInfo>] one entry per defined task
      # @raise [Error] when the Rakefile is missing, too large, defines too many tasks or fails to load
      def self.tasks(path)
        source = resolve(path)
        app = RecordingApplication.new(source)
        evaluate(app, source)
        tasks = app.tasks
        if tasks.size > MAX_TASKS
          raise Error.new("Rakefile defines more than #{MAX_TASKS} tasks",
                          code: "too_many_tasks")
        end

        lines = File.read(source, encoding: "UTF-8").scrub.lines
        tasks.map { |task| info(task, app.definitions.fetch(task.name, []), lines) }
      end

      # @api private
      # @param path [String, Pathname] the path given by the caller
      # @return [String] the absolute path of a readable Rakefile of acceptable size
      def self.resolve(path)
        source = File.expand_path(path.to_s)
        unless File.file?(source)
          raise Error.new("Rakefile not found: #{Text.truncate(path, 150)}", code: "rakefile_not_found")
        end
        if File.size(source) > MAX_RAKEFILE_BYTES
          raise Error.new("Rakefile is larger than #{MAX_RAKEFILE_BYTES} bytes", code: "rakefile_too_large")
        end

        source
      end

      # Loads the file into the application with task metadata on and Ruby warnings off, then restores both.
      #
      # @api private
      # @param app [RecordingApplication] the private application
      # @param source [String] absolute path of the Rakefile
      # @return [void]
      def self.evaluate(app, source)
        previous = [Rake::TaskManager.record_task_metadata, $VERBOSE]
        Rake::TaskManager.record_task_metadata = true
        $VERBOSE = nil
        Rake.with_application(app) { Kernel.load(source) }
      rescue StandardError, ScriptError => e
        raise Error.new("Rakefile could not be loaded: #{e.class}", code: "rakefile_load_failed")
      ensure
        Rake::TaskManager.record_task_metadata, $VERBOSE = previous
      end

      # @api private
      # @param task [Rake::Task] the task
      # @param definition_lines [Array<Integer>] lines on which the Rakefile defined the task
      # @param source_lines [Array<String>] the lines of the Rakefile
      # @return [TaskInfo] the facts of the task
      def self.info(task, definition_lines, source_lines)
        TaskInfo.new(
          name: task.name,
          description: task.full_comment.to_s,
          arg_names: task.arg_names.map(&:to_s),
          prerequisites: task.prerequisites.map(&:to_s),
          doc_lines: doc_lines(definition_lines, source_lines)
        )
      end

      # Finds the comment block directly above the +desc+ line that directly precedes a task definition.
      #
      # @api private
      # @param definition_lines [Array<Integer>] 1-based lines of the task definitions
      # @param source_lines [Array<String>] the lines of the Rakefile
      # @return [Array<String>] the comment lines, in file order
      def self.doc_lines(definition_lines, source_lines)
        lineno = definition_lines.find { |number| desc_line?(source_lines, number - 2) }
        lineno ? comment_block(source_lines, lineno - 3) : []
      end

      # @api private
      # @param source_lines [Array<String>] the lines of the Rakefile
      # @param index [Integer] 0-based line index
      # @return [Boolean] whether the line starts a +desc+ call
      def self.desc_line?(source_lines, index)
        index.between?(0, source_lines.size - 1) && source_lines[index].match?(DESC_LINE)
      end

      # @api private
      # @param source_lines [Array<String>] the lines of the Rakefile
      # @param start [Integer] 0-based index of the line directly above the +desc+ line
      # @return [Array<String>] up to {MAX_COMMENT_LINES} contiguous comment lines ending at +start+
      def self.comment_block(source_lines, start)
        block = []
        index = start
        while index >= 0 && block.size < MAX_COMMENT_LINES && source_lines[index].match?(COMMENT_LINE)
          block.unshift(source_lines[index])
          index -= 1
        end
        block
      end
    end
  end
end
