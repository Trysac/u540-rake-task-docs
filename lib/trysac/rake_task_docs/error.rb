# frozen_string_literal: true

module Trysac
  module RakeTaskDocs
    # Base class of every error raised by this library; invalid input never yields nil or a sentinel.
    class Error < ArgumentError
      # @return [String] stable machine-readable code of the failure
      attr_reader :code

      # @param message [String] human-readable description, never more than 200 characters of input
      # @param code [String] stable machine-readable code
      def initialize(message = "rake-task-docs error", code: "error")
        super(message)
        @code = code
      end
    end

    # Raised in strict mode when the documentation comments produced warnings.
    class StrictError < Error
      # @return [Array<String>] the warnings that made the run fail
      attr_reader :warnings

      # @param warnings [Array<String>] the warnings, one per line of the message
      def initialize(warnings)
        super(warnings.join("\n"), code: "strict")
        @warnings = warnings.dup.freeze
      end
    end
  end
end
