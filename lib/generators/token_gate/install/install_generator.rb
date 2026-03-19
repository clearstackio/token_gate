# frozen_string_literal: true

require "rails/generators"
require "rails/generators/active_record"

module TokenGate
  module Generators
    class InstallGenerator < Rails::Generators::Base
      include ActiveRecord::Generators::Migration

      source_root File.expand_path("templates", __dir__)

      desc "Creates the token_gate_api_tokens migration"

      def copy_migration
        migration_template "create_token_gate_api_tokens.rb.erb",
          "db/migrate/create_token_gate_api_tokens.rb"
      end
    end
  end
end
