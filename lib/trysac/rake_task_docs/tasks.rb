# frozen_string_literal: true

module Trysac
  module RakeTaskDocs
    # Defines the Rake tasks +docs:generate+, which writes the documentation file, and +docs:check+, which fails
    # when the file differs from what would be generated and writes nothing.
    class Tasks
      include Rake::DSL

      # @return [String] path of the Rakefile that is documented
      attr_reader :rakefile

      # @return [String] path of the Markdown file that is written or checked
      attr_reader :output

      # Defines the tasks in the current Rake application.
      #
      # @param rakefile [String] path of the Rakefile to document
      # @param output [String] path of the Markdown file
      # @param all [Boolean] also document tasks without +desc+
      # @param strict [Boolean] fail on warnings about the comments
      # @param err [#puts] where warnings are printed
      def initialize(rakefile: "Rakefile", output: "TASKS.md", all: false, strict: false, err: $stderr)
        @rakefile = rakefile
        @output = output
        @all = all
        @strict = strict
        @err = err
        define
      end

      # Generates the documentation and writes it to the output file.
      #
      # @return [Document] what was written
      # @raise [Error] when the Rakefile cannot be documented
      # @raise [StrictError] in strict mode when a comment produced a warning
      def write
        document = build_document
        File.binwrite(output, document)
        document
      end

      # Compares the output file with the generated documentation; writes nothing.
      #
      # @return [Document] the generated documentation, when the file is current
      # @raise [Error] with code +out_of_date+ when the file is missing or differs
      def check
        document = build_document
        return document if current?(document)

        raise Error.new("#{Text.truncate(output, 150)} is out of date", code: "out_of_date")
      end

      private

      def define
        namespace :docs do
          desc "Write #{output} from the Rakefile"
          task(:generate) { write }
          desc "Fail when #{output} is out of date"
          task(:check) { check }
        end
      end

      def build_document
        document = RakeTaskDocs.generate(rakefile:, all: @all, strict: @strict)
        document.warnings.each { |warning| @err.puts("warning: #{warning}") }
        document
      end

      def current?(document)
        File.file?(output) && File.size(output) == document.bytesize && File.binread(output) == document.b
      end
    end
  end
end
