# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Trysac::RakeTaskDocs::Renderer content" do
  it "lists prerequisites" do
    document = generate_from("desc 'Build'\ntask build: %i[compile lint]\n")

    expect(document).to include("Prerequisites: `compile`, `lint`")
  end

  it "puts every declared argument in the usage and the table" do
    document = generate_from("# @arg name [String] who\ndesc 'Greet'\ntask :greet, [:name, :greeting]\n")

    expect(document).to include("rake greet[name,greeting]", "| name | String | who |  |", "| greeting |  |  |  |")
  end

  it "escapes pipes in table cells" do
    document = generate_from("# @arg name [String] a | b\ndesc 'Greet'\ntask :greet, [:name]\n")

    expect(document).to include("| name | String | a \\| b |  |")
  end

  it "uses a longer fence when an example contains backticks" do
    document = generate_from("# @example echo ``` x\ndesc 'Echo'\ntask :echo\n")

    expect(document).to include("````\necho ``` x\n````")
  end

  it "documents a task without arguments as a bare command" do
    expect(generate_from("desc 'Hi'\ntask :hi\n")).to include("Usage: `rake hi`")
  end

  describe "empty and warning cases" do
    it "says so when there is nothing to document" do
      expect(generate_from("task :a\n")).to eq("# Rake tasks\n\nNo tasks to document.\n")
    end

    it "warns about malformed, repeated and empty tags with the task name" do
      text = "# @arg\n# @arg a [S] one\n# @arg a [S] two\n# @example\ndesc 'Hi'\ntask :hello, [:a]\n"

      expect(generate_from(text).warnings).to eq(
        ["hello: @arg line is malformed", "hello: @arg a is documented more than once", "hello: @example is empty"]
      )
    end

    it "returns a frozen document" do
      expect(generate_from("task :a\n")).to be_frozen
    end
  end
end
