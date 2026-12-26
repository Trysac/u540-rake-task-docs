# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::RakeTaskDocs::CommentParser do
  def parse(*lines)
    described_class.parse(lines)
  end

  it "parses an argument with type, description and default" do
    arg = parse("# @arg name [String] person to greet (default: world)").args.first

    expect(arg.to_h).to eq(name: "name", type: "String", description: "person to greet", default: "world")
  end

  it "parses an argument without type and default" do
    arg = parse("# @arg name person").args.first

    expect(arg.to_h).to eq(name: "name", type: "", description: "person", default: "")
  end

  it "parses an argument with only a type" do
    expect(parse("# @arg count [Integer]").args.first.to_h).to eq(name: "count", type: "Integer", description: "",
                                                                  default: "")
  end

  it "keeps parentheses inside the default" do
    expect(parse("# @arg n [S] text (default: a (b))").args.first.default).to eq("a (b)")
  end

  describe "examples and problems" do
    def parse(*lines)
      described_class.parse(lines)
    end

    it "keeps examples in the order written" do
      expect(parse("# @example rake hello[Ana]",
                   "# @example rake hello").examples).to eq(["rake hello[Ana]", "rake hello"])
    end

    it "ignores plain comments and look-alike tags" do
      parsed = parse("# just a note", "# @argument x", "# @examples y", "")

      expect([parsed.args, parsed.examples, parsed.problems]).to eq([[], [], []])
    end

    it "reports malformed, repeated and empty tags" do
      parsed = parse("# @arg", "# @arg na-me x", "# @arg a [S] one", "# @arg a [S] two", "# @example")

      expect(parsed.problems).to eq(
        ["@arg line is malformed", "@arg line is malformed", "@arg a is documented more than once", "@example is empty"]
      )
    end

    it "keeps the first of two arguments with the same name" do
      expect(parse("# @arg a [S] one", "# @arg a [S] two").args.map(&:description)).to eq(["one"])
    end

    it "ignores the end of a very long line" do
      long = "# @example #{"x" * 3000}"

      expect(parse(long).examples.first.length).to be < 2000
    end
  end
end
