# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Trysac::RakeTaskDocs::Loader failures" do
  it "rejects a Rakefile larger than the limit" do
    stub_const("Trysac::RakeTaskDocs::MAX_RAKEFILE_BYTES", 5)
    error = capture_error { generate_from("desc 'x'\ntask :a\n") }

    expect(error.code).to eq("rakefile_too_large")
  end

  it "rejects a Rakefile that defines too many tasks" do
    stub_const("Trysac::RakeTaskDocs::MAX_TASKS", 2)
    error = capture_error { generate_from("task :a\ntask :b\ntask :c\n") }

    expect(error.code).to eq("too_many_tasks")
  end

  it "gives a stable code for a missing Rakefile" do
    error = capture_error { Trysac::RakeTaskDocs.generate(rakefile: File.join(tmp_dir, "nope")) }

    expect(error.code).to eq("rakefile_not_found")
  end

  it "treats a directory as a missing Rakefile" do
    error = capture_error { Trysac::RakeTaskDocs.generate(rakefile: tmp_dir) }

    expect(error.message).to start_with("Rakefile not found: ")
  end

  it "wraps a syntax error without echoing the source" do
    error = capture_error { generate_from("task :a do\n") }

    expect([error.code, error.message]).to eq(["rakefile_load_failed", "Rakefile could not be loaded: SyntaxError"])
  end

  it "wraps an exception raised by the Rakefile" do
    error = capture_error { generate_from("raise 'boom'\n") }

    expect(error.message).to eq("Rakefile could not be loaded: RuntimeError")
  end

  describe "global state" do
    def state
      [Rake.application, $VERBOSE, Rake::TaskManager.record_task_metadata]
    end

    it "restores Rake and Ruby settings after loading" do
      before_state = state
      generate_from("task :a\n")

      expect(state).to eq(before_state)
    end

    it "restores them when the Rakefile fails" do
      before_state = state
      capture_error { generate_from("raise 'boom'\n") }

      expect(state).to eq(before_state)
    end

    it "does not leak tasks into the global Rake application" do
      generate_from("task :leak_probe_task\n")

      expect(Rake::Task.task_defined?("leak_probe_task")).to be(false)
    end
  end

  describe "comments" do
    it "reads indented comments above a desc inside a namespace" do
      document = generate_from(<<~RAKE)
        namespace :db do
          # @arg env [String] environment
          desc 'Migrate'
          task :migrate, [:env]
        end
      RAKE

      expect(document).to include("| env | String | environment |  |")
    end

    it "ignores comments separated from desc by a blank line" do
      document = generate_from("# @arg nme [String] typo\n\ndesc 'Hi'\ntask :hello\n")

      expect(document.warnings).to eq([])
    end

    it "ignores comments when desc is not directly above the task" do
      document = generate_from("# @arg nme [String] typo\ndesc 'Hi'\n\ntask :hello\n")

      expect(document.warnings).to eq([])
    end

    it "reads only the nearest comment lines up to the limit" do
      stub_const("Trysac::RakeTaskDocs::MAX_COMMENT_LINES", 2)
      text = "# @arg a [S] x\n# @arg b [S] y\n# @arg c [S] z\ndesc 'Hi'\ntask :hello, [:b, :c]\n"

      expect(generate_from(text).warnings).to eq([])
    end

    it "warns about the far comment lines when no limit applies" do
      text = "# @arg a [S] x\n# @arg b [S] y\n# @arg c [S] z\ndesc 'Hi'\ntask :hello, [:b, :c]\n"

      expect(generate_from(text).warnings).to eq(["hello: @arg a is not an argument of the task"])
    end
  end
end
