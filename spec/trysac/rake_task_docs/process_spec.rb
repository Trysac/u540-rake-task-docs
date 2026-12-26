# frozen_string_literal: true

require "spec_helper"

RSpec.describe "docs tasks run by rake in a separate process" do
  let(:lib_dir) { File.expand_path("../../../lib", __dir__) }
  let(:output) { File.join(tmp_dir, "TASKS.md") }

  before do
    write_file("Rakefile", <<~RAKE)
      $LOAD_PATH.unshift(#{lib_dir.inspect})
      require "trysac/rake_task_docs"
      desc "Greet a person"
      task :hello, [:name]
      Trysac::RakeTaskDocs::Tasks.new(rakefile: "Rakefile", output: "TASKS.md")
    RAKE
  end

  def run_rake(task)
    Open3.capture3(RbConfig.ruby, Gem.bin_path("rake", "rake"), task, chdir: tmp_dir)
  end

  it "exits with 0 when the file is current" do
    _out, _err, generated = run_rake("docs:generate")
    _out, _err, checked = run_rake("docs:check")

    expect([generated.exitstatus, checked.exitstatus]).to eq([0, 0])
  end

  it "runs rake docs:check as a separate process" do
    run_rake("docs:generate")
    _out, _err, status = run_rake("docs:check")

    expect(status.exitstatus).to eq(0)
  end

  it "documents the tasks of the Rakefile in the written file" do
    run_rake("docs:generate")

    expect(File.read(output)).to include("### hello", "Greet a person", "### docs:generate")
  end

  it "exits with 1 and writes nothing when the file is out of date" do
    run_rake("docs:generate")
    File.write(output, "stale\n")
    _out, err, status = run_rake("docs:check")

    expect([status.exitstatus, err.include?("TASKS.md is out of date"), File.read(output)]).to eq([1, true, "stale\n"])
  end

  it "never runs the tasks of the Rakefile" do
    marker = File.join(tmp_dir, "created.txt")
    File.write(File.join(tmp_dir, "Rakefile"), File.read(File.join(tmp_dir, "Rakefile")) +
      "task :make do\n  File.write(#{marker.inspect}, 'x')\nend\n")
    run_rake("docs:generate")

    expect(File.exist?(marker)).to be(false)
  end
end
