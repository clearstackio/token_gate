# frozen_string_literal: true

require "test_helper"

class TokenGateTest < ActiveSupport::TestCase
  # --- digest ---

  test "digest returns SHA256 hex of the input" do
    raw = "abc123"
    assert_equal Digest::SHA256.hexdigest(raw), TokenGate.digest(raw)
  end

  test "digest is deterministic" do
    assert_equal TokenGate.digest("same"), TokenGate.digest("same")
  end

  # --- create! ---

  test "create! returns record and raw token" do
    record, raw_token = TokenGate.create!(name: "svc-one")

    assert_kind_of TokenGate::ApiToken, record
    assert_equal "svc-one", record.name
    assert record.active
    assert_nil record.expires_at
    assert_equal 64, raw_token.length
    assert_equal TokenGate.digest(raw_token), record.token_digest
  end

  test "create! with expires_at stores it" do
    future = 1.day.from_now
    record, _raw = TokenGate.create!(name: "temp", expires_at: future)

    assert_in_delta future.to_i, record.expires_at.to_i, 1
  end

  test "create! raises on duplicate name" do
    TokenGate.create!(name: "dup")
    assert_raises(ActiveRecord::RecordInvalid) { TokenGate.create!(name: "dup") }
  end

  # --- revoke! ---

  test "revoke! sets active to false" do
    TokenGate.create!(name: "to-revoke")
    token = TokenGate.revoke!("to-revoke")

    assert_equal false, token.active
    assert token.revoked?
  end

  test "revoke! raises for unknown name" do
    assert_raises(ActiveRecord::RecordNotFound) { TokenGate.revoke!("nope") }
  end

  # --- list ---

  test "list returns tokens ordered by name" do
    TokenGate.create!(name: "bravo")
    TokenGate.create!(name: "alpha")
    TokenGate.create!(name: "charlie")

    names = TokenGate.list.map(&:name)
    assert_equal %w[alpha bravo charlie], names
  end

  test "list returns empty relation when no tokens" do
    assert_empty TokenGate.list
  end
end
