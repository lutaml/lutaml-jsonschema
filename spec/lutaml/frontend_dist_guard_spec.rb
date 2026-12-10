# frozen_string_literal: true

require "spec_helper"

# The frontend/dist skip must only cover examples that render the SPA
# bundle, not whole groups.
RSpec.describe "frontend/dist skip guard" do
  def example_named(group_pattern, description)
    RSpec.world.all_examples.find do |ex|
      ex.full_description.match?(group_pattern) &&
        ex.description == description
    end
  end

  it "does not guard the stub-strategy generator example" do
    ex = example_named(/Generator#generate/, "accepts a custom output strategy")
    expect(ex).not_to be_nil
    expect(ex.metadata[:needs_frontend_dist]).to be_falsey
  end

  it "does not guard the CLI no-schema-files example" do
    ex = example_named(/Cli spa/, "raises error with no schema files")
    expect(ex).not_to be_nil
    expect(ex.metadata[:needs_frontend_dist]).to be_falsey
  end

  it "guards an example that renders the SPA" do
    ex = example_named(/Cli spa/, "generates SPA documentation")
    expect(ex.metadata[:needs_frontend_dist]).to be_truthy
  end
end
