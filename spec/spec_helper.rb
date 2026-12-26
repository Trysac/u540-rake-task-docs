# frozen_string_literal: true

require "fileutils"
require "open3"
require "rbconfig"
require "stringio"
require "tmpdir"
require "trysac/rake_task_docs"
require_relative "support/rakefile_helper"

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end
  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end
  config.disable_monkey_patching!
  config.warnings = true
  config.order = :random
  Kernel.srand config.seed

  config.include RakefileHelper
  config.after { cleanup_tmp_dir }
end
