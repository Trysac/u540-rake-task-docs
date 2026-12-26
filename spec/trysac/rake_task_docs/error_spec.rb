# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::RakeTaskDocs::Error do
  it "is an ArgumentError with a stable code" do
    error = described_class.new("boom", code: "x")

    expect([error.is_a?(ArgumentError), error.message, error.code]).to eq([true, "boom", "x"])
  end

  it "has a default message and code" do
    error = described_class.new

    expect([error.message, error.code]).to eq(["rake-task-docs error", "error"])
  end

  describe Trysac::RakeTaskDocs::StrictError do
    it "joins the warnings into its message" do
      error = described_class.new(["a: x", "b: y"])

      expect([error.message, error.code, error.warnings]).to eq(["a: x\nb: y", "strict", ["a: x", "b: y"]])
    end

    it "is an Error with frozen warnings" do
      error = described_class.new(["a: x"])

      expect([error.is_a?(Trysac::RakeTaskDocs::Error), error.warnings.frozen?]).to eq([true, true])
    end
  end

  describe Trysac::RakeTaskDocs::Document do
    it "is a frozen string that carries frozen warnings" do
      document = described_class.new("text", warnings: ["w"])

      expect([document, document.frozen?, document.warnings,
              document.warnings.frozen?]).to eq(["text", true, ["w"], true])
    end

    it "defaults to an empty document" do
      expect([described_class.new, described_class.new.warnings]).to eq(["", []])
    end
  end

  describe "rake_task_docs/tasks entry point" do
    it "makes Tasks available" do
      require "rake_task_docs/tasks"

      expect(defined?(Trysac::RakeTaskDocs::Tasks)).to eq("constant")
    end
  end
end
