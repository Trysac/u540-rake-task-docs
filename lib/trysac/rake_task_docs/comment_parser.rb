# frozen_string_literal: true

module Trysac
  module RakeTaskDocs
    # Parses the documentation comments written directly above a +desc+ line.
    module CommentParser
      # One documented argument of a task.
      ArgDoc = Data.define(:name, :type, :description, :default)

      # The documentation found in a comment block.
      Parsed = Data.define(:args, :examples, :problems)

      # Mutable accumulator used while a block is parsed.
      State = Struct.new(:args, :examples, :problems)

      # Matches a line that starts an +@arg+ tag.
      ARG_LINE = /\A@arg(?:\s|\z)/

      # Matches a well-formed +@arg+ tag: a name, an optional +[Type]+ and an optional text.
      ARG_PATTERN = /\A@arg\s+(?<name>\w+)(?:\s+\[(?<type>[^\]]*)\])?(?:\s+(?<rest>.*))?\z/

      # Splits +text (default: value)+ into the text and the default.
      DEFAULT_PATTERN = /\A(?<text>.*?)\s*\(default:\s*(?<default>.*)\)\z/

      # Matches a line that starts an +@example+ tag.
      EXAMPLE_LINE = /\A@example(?:\s|\z)/

      # Extracts the command of an +@example+ tag.
      EXAMPLE_PATTERN = /\A@example\s*(?<command>.*)\z/

      # Parses the comment lines of one task.
      #
      # @param lines [Array<String>] raw comment lines, with their leading +#+
      # @return [Parsed] arguments and examples in the order written, plus problem messages
      def self.parse(lines)
        state = State.new([], [], [])
        lines.each { |line| consume(normalize(line), state) }
        Parsed.new(args: state.args.freeze, examples: state.examples.freeze, problems: state.problems.freeze)
      end

      # @api private
      # @param line [#to_s] a raw comment line
      # @return [String] the line without its comment marker, capped in length
      def self.normalize(line)
        line.to_s[0, MAX_COMMENT_LINE_LENGTH].strip.sub(/\A#+/, "").strip
      end

      # @api private
      # @param text [String] a normalized line
      # @param state [State] the accumulator
      # @return [void]
      def self.consume(text, state)
        if ARG_LINE.match?(text)
          add_arg(text, state)
        elsif EXAMPLE_LINE.match?(text)
          add_example(text, state)
        end
      end

      # @api private
      # @param text [String] an +@arg+ line
      # @param state [State] the accumulator
      # @return [void]
      def self.add_arg(text, state)
        match = ARG_PATTERN.match(text)
        if match.nil?
          state.problems << "@arg line is malformed"
        elsif state.args.any? { |arg| arg.name == match[:name] }
          state.problems << "@arg #{Text.truncate(match[:name], 64)} is documented more than once"
        else
          state.args << build_arg(match)
        end
      end

      # @api private
      # @param match [MatchData] a match of {ARG_PATTERN}
      # @return [ArgDoc] the documented argument
      def self.build_arg(match)
        rest = match[:rest].to_s.strip
        split = DEFAULT_PATTERN.match(rest)
        description, default = split ? [split[:text], split[:default].strip] : [rest, ""]
        ArgDoc.new(name: match[:name], type: match[:type].to_s.strip, description:, default:)
      end

      # @api private
      # @param text [String] an +@example+ line
      # @param state [State] the accumulator
      # @return [void]
      def self.add_example(text, state)
        command = EXAMPLE_PATTERN.match(text)[:command].strip
        if command.empty?
          state.problems << "@example is empty"
        else
          state.examples << command
        end
      end
    end
  end
end
