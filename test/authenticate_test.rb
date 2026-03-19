# frozen_string_literal: true

require "test_helper"

class AuthenticateTest < ActiveSupport::TestCase
  setup do
    @record, @raw_token = TokenGate.create!(name: "auth-test")
  end

  # --- authenticate (soft) ---

  test "authenticate returns record for valid token" do
    result = TokenGate.authenticate(@raw_token)

    assert_equal @record.id, result.id
  end

  test "authenticate updates last_used_at" do
    assert_nil @record.last_used_at
    TokenGate.authenticate(@raw_token)
    @record.reload

    assert_not_nil @record.last_used_at
  end

  test "authenticate returns nil for invalid token" do
    assert_nil TokenGate.authenticate("bad-token")
  end

  test "authenticate returns nil for blank token" do
    assert_nil TokenGate.authenticate("")
    assert_nil TokenGate.authenticate(nil)
  end

  test "authenticate returns nil for revoked token" do
    TokenGate.revoke!("auth-test")
    assert_nil TokenGate.authenticate(@raw_token)
  end

  test "authenticate returns nil for expired token" do
    @record.update_column(:expires_at, 1.hour.ago)
    assert_nil TokenGate.authenticate(@raw_token)
  end

  test "authenticate succeeds for non-expired token" do
    @record.update_column(:expires_at, 1.hour.from_now)
    result = TokenGate.authenticate(@raw_token)

    assert_equal @record.id, result.id
  end

  # --- authenticate! (bang) ---

  test "authenticate! returns record for valid token" do
    result = TokenGate.authenticate!(@raw_token)

    assert_equal @record.id, result.id
  end

  test "authenticate! raises AuthenticationError for invalid token" do
    error = assert_raises(TokenGate::AuthenticationError) do
      TokenGate.authenticate!("bad-token")
    end
    assert_match(/Invalid/, error.message)
  end

  test "authenticate! raises AuthenticationError for blank token" do
    assert_raises(TokenGate::AuthenticationError) { TokenGate.authenticate!("") }
    assert_raises(TokenGate::AuthenticationError) { TokenGate.authenticate!(nil) }
  end

  test "authenticate! raises TokenExpiredError for expired token" do
    @record.update_column(:expires_at, 1.hour.ago)

    error = assert_raises(TokenGate::TokenExpiredError) do
      TokenGate.authenticate!(@raw_token)
    end
    assert_match(/expired/, error.message)
  end

  test "authenticate! raises AuthenticationError for revoked token" do
    TokenGate.revoke!("auth-test")

    assert_raises(TokenGate::AuthenticationError) do
      TokenGate.authenticate!(@raw_token)
    end
  end
end
