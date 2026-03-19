# frozen_string_literal: true

require "test_helper"
require "rails/generators/test_case"
require "generators/token_gate/install/install_generator"

class InstallGeneratorTest < Rails::Generators::TestCase
  tests TokenGate::Generators::InstallGenerator
  destination File.expand_path("../../tmp/generator_test", __dir__)

  setup do
    prepare_destination
  end

  test "creates the migration file" do
    run_generator

    assert_migration "db/migrate/create_token_gate_api_tokens.rb"
  end
end
