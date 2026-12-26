# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Trysac::RakeTaskDocs::CommentParser properties" do
  let(:parser) { Trysac::RakeTaskDocs::CommentParser }
  let(:rng) { Random.new(7) }
  let(:words) { %w[alpha beta gamma delta] }
  let(:types) { %w[String Integer Boolean] }

  def pick(list)
    list.sample(random: rng)
  end

  def arg_entry(name)
    type = pick(types)
    text = "#{pick(words)} #{pick(words)}"
    default = pick(words)
    [:arg, "# @arg #{name} [#{type}] #{text} (default: #{default})", [name, type, text, default]]
  end

  def entries
    (arg_entries + example_entries + note_entries).shuffle(random: rng)
  end

  def arg_entries
    %w[a b c d e].sample(rng.rand(0..4), random: rng).map { |name| arg_entry(name) }
  end

  def example_entries
    Array.new(rng.rand(0..3)) { |index| [:example, "# @example rake t[#{index}]", "rake t[#{index}]"] }
  end

  def note_entries
    Array.new(rng.rand(0..2)) { [:note, "# note #{pick(words)}", nil] }
  end

  it "recovers exactly the generated tags in the order written" do
    100.times do
      list = entries
      parsed = parser.parse(list.map { |entry| entry[1] })
      expected_args = list.select { |entry| entry[0] == :arg }.map { |entry| entry[2] }
      expected_examples = list.select { |entry| entry[0] == :example }.map { |entry| entry[2] }

      expect(parsed.args.map { |arg| [arg.name, arg.type, arg.description, arg.default] }).to eq(expected_args)
      expect(parsed.examples).to eq(expected_examples)
      expect(parsed.problems).to be_empty
    end
  end
end
