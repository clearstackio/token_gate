# frozen_string_literal: true

ENV["RAILS_ENV"] = "test"
ENV["DATABASE_URL"] = "sqlite3::memory:"

require_relative "dummy/config/environment"
require "rails/test_help"

ActiveRecord::Schema.define do
  create_table :token_gate_api_tokens, force: true do |t|
    t.string :name, null: false
    t.string :token_digest, null: false
    t.boolean :active, null: false, default: true
    t.datetime :expires_at
    t.datetime :last_used_at
    t.timestamps
  end

  add_index :token_gate_api_tokens, :name, unique: true
  add_index :token_gate_api_tokens, :token_digest, unique: true
end

class ActiveSupport::TestCase
  setup do
    TokenGate::ApiToken.delete_all
  end
end
