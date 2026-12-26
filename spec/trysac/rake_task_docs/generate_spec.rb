# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Trysac::RakeTaskDocs.generate sections" do
  it "documents a task with its description and usage" do
    document = generate_from(<<~RAKE)
      desc 'Greet a person'
      task :hello, [:name]
    RAKE

    expect(document).to include("### hello", "Greet a person", "rake hello[name]")
  end

  it "fills an argument table from @arg comments" do
    document = generate_from(<<~RAKE)
      # @arg name [String] person to greet (default: world)
      desc 'Greet a person'
      task :hello, [:name]
    RAKE

    expect(document).to include(
      "| Argument | Type | Description | Default |",
      "| name | String | person to greet | world |"
    )
  end

  it "lists examples in a fenced block in the order written" do
    document = generate_from(<<~RAKE)
      # @example rake hello[Ana]
      # @example rake hello
      desc 'Greet a person'
      task :hello, [:name]
    RAKE

    expect(document).to include("```\nrake hello[Ana]\nrake hello\n```")
  end

  describe "warnings" do
    let(:message) { "hello: @arg nme is not an argument of the task" }
    let(:rakefile_text) do
      <<~RAKE
        # @arg nme [String] person to greet
        desc 'Greet a person'
        task :hello, [:name]
      RAKE
    end

    it "returns a warning for an @arg the task does not declare" do
      expect(generate_from(rakefile_text).warnings).to eq([message])
    end

    it "raises StrictError with that text in strict mode" do
      expect { generate_from(rakefile_text, strict: true) }
        .to raise_error(Trysac::RakeTaskDocs::StrictError, message)
    end

    it "returns the document in strict mode when there is no warning" do
      expect(generate_from("desc 'Hi'\ntask :hi\n", strict: true).warnings).to eq([])
    end
  end

  describe "selection and order" do
    let(:rakefile_text) do
      <<~RAKE
        desc 'Zed'
        task :zed
        namespace :db do
          desc 'Migrate'
          task :migrate
          desc 'Backup'
          task :backup
        end
        desc 'Alpha'
        task :alpha
        task :hidden
      RAKE
    end

    def headings(document)
      document.lines.grep(/\A#/).map(&:chomp)
    end

    it "groups by namespace, sorts by name and leaves out tasks without desc" do
      expect(headings(generate_from(rakefile_text))).to eq(
        ["# Rake tasks", "## Top-level tasks", "### alpha", "### zed", "## db", "### db:backup", "### db:migrate"]
      )
    end

    it "includes tasks without desc when all: true is given" do
      expect(headings(generate_from(rakefile_text, all: true))).to include("### hidden")
    end

    it "gives identical bytes on two runs" do
      first = generate_from(rakefile_text)
      second = generate_from(rakefile_text)

      expect(first.b).to eq(second.b)
    end

    it "ends with exactly one newline" do
      expect(generate_from(rakefile_text)).to end_with("`rake db:migrate`\n")
    end
  end

  describe "errors" do
    it "raises Error with 'Rakefile not found: <path>' when the Rakefile is missing" do
      path = File.join(tmp_dir, "Missing")

      expect { Trysac::RakeTaskDocs.generate(rakefile: path) }
        .to raise_error(Trysac::RakeTaskDocs::Error, "Rakefile not found: #{path}")
    end

    it "never runs a task while loading" do
      marker = File.join(tmp_dir, "created.txt")
      generate_from("desc 'Make'\ntask :make do\n  File.write(#{marker.inspect}, 'x')\nend\n")

      expect(File.exist?(marker)).to be(false)
    end
  end
end
