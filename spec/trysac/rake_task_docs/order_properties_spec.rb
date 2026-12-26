# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Trysac::RakeTaskDocs.generate order independence" do
  let(:names) { %w[alpha beta gamma delta epsilon zeta] }
  let(:rng) { Random.new(42) }

  def rakefile_in_order(order)
    order.map { |name| "desc 'Task #{name}'\ntask :#{name}\n" }.join
  end

  it "gives identical bytes whatever the definition order" do
    outputs = Array.new(12) { generate_from(rakefile_in_order(names.shuffle(random: rng))).b }

    expect(outputs.uniq.size).to eq(1)
  end
end
