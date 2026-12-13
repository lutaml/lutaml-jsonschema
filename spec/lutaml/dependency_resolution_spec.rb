# frozen_string_literal: true

require "spec_helper"
require "rubygems/resolver"

RSpec.describe "OpenAPI consumer dependency resolution" do
  # Regression guard for the Standoc conflict (metanorma-ogc#605,
  # metanorma/standoc#569): a consumer bundle carrying `lutaml ~> 0.12.0`
  # (the hub the absorbed model ships in) alongside lutaml-openapi's
  # `lutaml-jsonschema ~> 0.1.30` range must resolve to THIS release —
  # any release still pinning `lutaml ~> 0.11.9` deadlocks that bundle.
  it "resolves this release alongside lutaml 0.12 within OpenAPI's range" do
    dependencies = [
      Gem::Dependency.new("lutaml", "~> 0.12.0"),
      Gem::Dependency.new("lutaml-jsonschema", "~> 0.1.30"),
    ]
    resolver = Gem::Resolver.new(dependencies, Gem::Resolver::CurrentSet.new)
    resolved = resolver.resolve.to_h { |request| [request.name, request.version] }

    expect(resolved.fetch("lutaml-jsonschema"))
      .to eq(Gem::Version.new(Lutaml::Jsonschema::VERSION))
    expect(resolved.fetch("lutaml")).to(
      satisfy { |version| Gem::Requirement.new("~> 0.12.0").satisfied_by?(version) },
    )
  end
end
