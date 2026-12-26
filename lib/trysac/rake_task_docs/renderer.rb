# frozen_string_literal: true

module Trysac
  module RakeTaskDocs
    # Turns the facts of the tasks into the Markdown document.
    module Renderer
      # Header of the argument table.
      TABLE_HEADER = ["| Argument | Type | Description | Default |", "| --- | --- | --- | --- |"].freeze

      # Heading of the group that holds the tasks outside any namespace.
      ROOT_HEADING = "Top-level tasks"

      # Renders the document.
      #
      # @param infos [Array<Loader::TaskInfo>] the tasks
      # @param all [Boolean] also render tasks that have no description
      # @return [Document] the Markdown, with the warnings found in the comments
      def self.render(infos, all: false)
        warnings = []
        tasks = infos.select { |info| all || !info.description.strip.empty? }.sort_by(&:name)
        blocks = ["# Rake tasks"] + group_blocks(tasks, warnings)
        body = blocks.join("\n\n")
        Document.new("#{body}\n", warnings:)
      end

      # @api private
      # @param tasks [Array<Loader::TaskInfo>] the sorted tasks
      # @param warnings [Array<String>] collects warnings
      # @return [Array<String>] Markdown blocks, grouped by namespace
      def self.group_blocks(tasks, warnings)
        return ["No tasks to document."] if tasks.empty?

        groups = tasks.group_by { |task| task.name.rpartition(":").first }
        groups.keys.sort_by { |key| [key.empty? ? 0 : 1, key] }.flat_map do |key|
          [group_heading(key)] + groups[key].flat_map { |task| task_blocks(task, warnings) }
        end
      end

      # @api private
      # @param key [String] a namespace, empty for top-level tasks
      # @return [String] the group heading
      def self.group_heading(key)
        title = key.empty? ? ROOT_HEADING : key
        "## #{title}"
      end

      # @api private
      # @param task [Loader::TaskInfo] the task
      # @param warnings [Array<String>] collects warnings
      # @return [Array<String>] the Markdown blocks of the task
      def self.task_blocks(task, warnings)
        parsed = CommentParser.parse(task.doc_lines)
        warnings.concat(warnings_for(task, parsed))
        [
          "### #{task.name}", presence(task.description.strip), "Usage: #{Text.inline_code(usage(task))}",
          prerequisites(task), argument_table(task, parsed), examples(parsed.examples)
        ].compact
      end

      # @api private
      # @param text [String] a text
      # @return [String, nil] the text, or nil when it is empty
      def self.presence(text)
        text unless text.empty?
      end

      # @api private
      # @param task [Loader::TaskInfo] the task
      # @return [String] the command line that runs the task
      def self.usage(task)
        return "rake #{task.name}" if task.arg_names.empty?

        names = task.arg_names.join(",")
        "rake #{task.name}[#{names}]"
      end

      # @api private
      # @param task [Loader::TaskInfo] the task
      # @return [String, nil] the prerequisites line, or nil when there are none
      def self.prerequisites(task)
        return if task.prerequisites.empty?

        names = task.prerequisites.map { |name| Text.inline_code(name) }.join(", ")
        "Prerequisites: #{names}"
      end

      # @api private
      # @param task [Loader::TaskInfo] the task
      # @param parsed [CommentParser::Parsed] its documentation comments
      # @return [String, nil] the table of arguments, or nil when the task has none
      def self.argument_table(task, parsed)
        return if task.arg_names.empty?

        docs = parsed.args.to_h { |doc| [doc.name, doc] }
        rows = task.arg_names.map { |name| argument_row(name, docs[name]) }
        (TABLE_HEADER + rows).join("\n")
      end

      # @api private
      # @param name [String] the declared argument
      # @param doc [CommentParser::ArgDoc, nil] its documentation
      # @return [String] one table row
      def self.argument_row(name, doc)
        cells = [name, doc&.type, doc&.description, doc&.default].map { |cell| Text.cell(cell) }
        separator = " | "
        "| #{cells.join(separator)} |"
      end

      # @api private
      # @param list [Array<String>] the example commands in the order written
      # @return [String, nil] the fenced block, or nil when there are no examples
      def self.examples(list)
        return if list.empty?

        body = list.join("\n")
        fence = Text.fence(body)
        "Examples:\n\n#{fence}\n#{body}\n#{fence}"
      end

      # @api private
      # @param task [Loader::TaskInfo] the task
      # @param parsed [CommentParser::Parsed] its documentation comments
      # @return [Array<String>] warnings prefixed with the task name
      def self.warnings_for(task, parsed)
        name = Text.truncate(task.name, 64)
        unknown = parsed.args.map(&:name).reject { |arg| task.arg_names.include?(arg) }
        messages = unknown.map { |arg| "@arg #{Text.truncate(arg, 64)} is not an argument of the task" }
        (messages + parsed.problems).map { |message| "#{name}: #{message}" }
      end
    end
  end
end
