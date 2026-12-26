# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::RakeTaskDocs::Tasks do
  let(:content) { "desc 'Greet a person'\ntask :hello, [:name]\n" }
  let(:rakefile) { write_file("Rakefile", content) }
  let(:output) { File.join(tmp_dir, "TASKS.md") }
  let(:err) { StringIO.new }

  def with_tasks(**)
    Rake.with_application(Rake::Application.new) do
      described_class.new(rakefile:, output:, err:, **)
      yield
    end
  end

  def invoke(name)
    Rake::Task[name].invoke
  end

  it "defines docs:generate and docs:check" do
    with_tasks { expect(Rake::Task.tasks.map(&:name)).to include("docs:generate", "docs:check") }
  end

  it "exposes its paths and has defaults" do
    Rake.with_application(Rake::Application.new) do
      tasks = described_class.new

      expect([tasks.rakefile, tasks.output]).to eq(["Rakefile", "TASKS.md"])
    end
  end

  it "writes the generated file with docs:generate" do
    with_tasks { invoke("docs:generate") }

    expect(File.binread(output)).to eq(Trysac::RakeTaskDocs.generate(rakefile:).b)
  end

  it "passes when docs:check finds the file current" do
    File.binwrite(output, Trysac::RakeTaskDocs.generate(rakefile:))

    expect { with_tasks { invoke("docs:check") } }.not_to raise_error
  end

  describe "when the file is not current" do
    let(:rakefile) { write_file("Rakefile", "desc 'Greet a person'\ntask :hello\n") }
    let(:output) { File.join(tmp_dir, "TASKS.md") }
    let(:err) { StringIO.new }

    def run_task(name, **)
      Rake.with_application(Rake::Application.new) do
        described_class.new(rakefile:, output:, err:, **)
        Rake::Task[name].invoke
      end
    end

    it "fails docs:check and leaves a differing file untouched" do
      File.write(output, "stale")
      error = capture_error { run_task("docs:check") }

      expect([error.message, error.code, File.read(output)]).to eq(["#{output} is out of date", "out_of_date", "stale"])
    end

    it "fails docs:check for a missing file without creating it" do
      error = capture_error { run_task("docs:check") }

      expect([error.code, File.exist?(output)]).to eq(["out_of_date", false])
    end

    it "fails docs:check for a file of another size" do
      File.write(output, "x" * 10_000)

      expect { run_task("docs:check") }.to raise_error(Trysac::RakeTaskDocs::Error)
    end
  end

  describe "with comment warnings" do
    let(:rakefile) { write_file("Rakefile", "# @arg nme [String] typo\ndesc 'Hi'\ntask :hello, [:name]\n") }
    let(:output) { File.join(tmp_dir, "TASKS.md") }
    let(:err) { StringIO.new }

    def run_task(name, **)
      Rake.with_application(Rake::Application.new) do
        described_class.new(rakefile:, output:, err:, **)
        Rake::Task[name].invoke
      end
    end

    it "prints the warnings to the error stream" do
      run_task("docs:generate")

      expect(err.string).to include("warning: hello: @arg nme is not an argument of the task")
    end

    it "raises StrictError in strict mode and writes nothing" do
      expect { run_task("docs:generate", strict: true) }.to raise_error(Trysac::RakeTaskDocs::StrictError)
      expect(File.exist?(output)).to be(false)
    end

    it "documents tasks without desc when all: true is given" do
      File.write(rakefile, "desc 'Hi'\ntask :hello\ntask :hidden\n")
      run_task("docs:generate", all: true)

      expect(File.read(output)).to include("### hidden")
    end
  end
end
