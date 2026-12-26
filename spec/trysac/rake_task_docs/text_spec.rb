# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::RakeTaskDocs::Text do
  describe ".truncate" do
    it "keeps text that fits" do
      expect(described_class.truncate("abc", 5)).to eq("abc")
    end

    it "shortens long text to the limit with an ellipsis" do
      filler = "a" * 197
      expect(described_class.truncate("a" * 300)).to eq("#{filler}...")
    end

    it "never goes below the length of the ellipsis" do
      expect(described_class.truncate("abcdef", 1)).to eq("...")
    end

    it "accepts nil" do
      expect(described_class.truncate(nil)).to eq("")
    end
  end

  describe ".cell" do
    it "escapes pipes" do
      expect(described_class.cell("a | b")).to eq("a \\| b")
    end

    it "turns line breaks into one space" do
      expect(described_class.cell("  x \r\n y ")).to eq("x y")
    end

    it "accepts nil" do
      expect(described_class.cell(nil)).to eq("")
    end
  end

  describe ".fence and .inline_code" do
    it "uses three backticks for plain text" do
      expect(described_class.fence("plain")).to eq("```")
    end

    it "lengthens the fence past a backtick run in the text" do
      expect(described_class.fence("a ```` b")).to eq("`````")
    end

    it "wraps simple code in single backticks" do
      expect(described_class.inline_code("x")).to eq("`x`")
    end

    it "lengthens the delimiter past a backtick run and pads edges" do
      expect(described_class.inline_code("a`b")).to eq("``a`b``")
      expect(described_class.inline_code("`a")).to eq("`` `a ``")
    end
  end
end
