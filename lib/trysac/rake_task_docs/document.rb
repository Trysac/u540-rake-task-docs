# frozen_string_literal: true

module Trysac
  module RakeTaskDocs
    # The generated Markdown. It is a frozen String, so it can be written to a file or compared as is, and it
    # carries the warnings found while it was built.
    class Document < String
      # @return [Array<String>] warnings about the documentation comments, frozen
      attr_reader :warnings

      # @param markdown [String] the Markdown text
      # @param warnings [Array<String>] the warnings
      def initialize(markdown = "", warnings: [])
        super(markdown)
        @warnings = warnings.dup.freeze
        freeze
      end
    end
  end
end
