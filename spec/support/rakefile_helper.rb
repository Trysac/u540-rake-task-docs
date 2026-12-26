# frozen_string_literal: true

# Helpers shared by the specs: a temporary directory per example and Rakefile generation.
module RakefileHelper
  def tmp_dir
    @tmp_dir ||= Dir.mktmpdir("rake-task-docs")
  end

  def cleanup_tmp_dir
    FileUtils.remove_entry(@tmp_dir) if @tmp_dir
  end

  def write_file(name, content)
    path = File.join(tmp_dir, name)
    File.write(path, content)
    path
  end

  def generate_from(content, **)
    Trysac::RakeTaskDocs.generate(rakefile: write_file("Rakefile", content), **)
  end

  def capture_error
    yield
    nil
  rescue Trysac::RakeTaskDocs::Error => e
    e
  end
end
