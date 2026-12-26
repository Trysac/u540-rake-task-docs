# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Trysac::RakeTaskDocs::Text properties" do
  let(:text_module) { Trysac::RakeTaskDocs::Text }
  let(:alphabet) { ["a", "`", "|", " ", "\n", "#"] }
  let(:rng) { Random.new(20_240_601) }

  def random_text
    Array.new(rng.rand(0..30)) { alphabet.sample(random: rng) }.join
  end

  it "truncates within the limit" do
    200.times do
      limit = rng.rand(3..20)
      expect(text_module.truncate(random_text, limit).length).to be <= limit
    end
  end

  it "never leaves an unescaped pipe or a line break in a cell" do
    200.times do
      cell = text_module.cell(random_text)
      expect(cell).not_to match(/(?<!\\)\|/)
      expect(cell).not_to match(/[\r\n]/)
    end
  end

  it "fences longer than any backtick run" do
    200.times do
      text = random_text
      longest = text.scan(/`+/).map(&:length).max || 0
      expect(text_module.fence(text).length).to be > longest
    end
  end

  it "delimits inline code with a run absent from the text" do
    200.times do
      text = random_text
      ticks = text_module.inline_code(text)[/\A`+/]
      expect(text.scan(/`+/).map(&:length)).not_to include(ticks.length)
    end
  end
end
