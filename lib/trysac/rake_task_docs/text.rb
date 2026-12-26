# frozen_string_literal: true

module Trysac
  module RakeTaskDocs
    # Small helpers that keep untrusted text safe inside Markdown and error messages.
    module Text
      # Marker appended to truncated text.
      ELLIPSIS = "..."

      # Shortens text to at most +max+ characters (never fewer than the length of the ellipsis).
      #
      # @param text [#to_s] the text
      # @param max [Integer] the longest result
      # @return [String] the text, or its start followed by an ellipsis
      def self.truncate(text, max = 200)
        string = text.to_s
        limit = [max, ELLIPSIS.length].max
        return string if string.length <= limit

        "#{string[0, limit - ELLIPSIS.length]}#{ELLIPSIS}"
      end

      # Makes text safe for one cell of a Markdown table: line breaks become spaces, pipes are escaped.
      #
      # @param text [#to_s] the text
      # @return [String] the cell content
      def self.cell(text)
        text.to_s.strip.gsub(/\s*[\r\n]+\s*/, " ").gsub("|") { "\\|" }
      end

      # Returns a code fence longer than every backtick run of the text.
      #
      # @param text [#to_s] the fenced text
      # @return [String] at least three backticks
      def self.fence(text)
        "`" * [3, longest_backtick_run(text) + 1].max
      end

      # Wraps text in an inline code span that the text cannot close early.
      #
      # @param text [#to_s] the text
      # @return [String] the code span
      def self.inline_code(text)
        string = text.to_s
        ticks = "`" * (longest_backtick_run(string) + 1)
        padded = string.match?(/\A`|`\z/)
        pad = padded ? " " : ""
        "#{ticks}#{pad}#{string}#{pad}#{ticks}"
      end

      # @api private
      # @param text [#to_s] the text
      # @return [Integer] the length of the longest run of backticks
      def self.longest_backtick_run(text)
        text.to_s.scan(/`+/).map(&:length).max || 0
      end
    end
  end
end
