# frozen_string_literal: true

require "test_helper"

class ApiTokenTest < ActiveSupport::TestCase
  test "validates presence of name" do
    token = TokenGate::ApiToken.new(token_digest: "abc")
    assert_not token.valid?
    assert_includes token.errors[:name], "can't be blank"
  end

  test "validates presence of token_digest" do
    token = TokenGate::ApiToken.new(name: "test")
    assert_not token.valid?
    assert_includes token.errors[:token_digest], "can't be blank"
  end

  test "validates uniqueness of name" do
    TokenGate::ApiToken.create!(name: "unique", token_digest: "aaa")
    dup = TokenGate::ApiToken.new(name: "unique", token_digest: "bbb")
    assert_not dup.valid?
    assert_includes dup.errors[:name], "has already been taken"
  end

  test "validates uniqueness of token_digest" do
    TokenGate::ApiToken.create!(name: "a", token_digest: "same")
    dup = TokenGate::ApiToken.new(name: "b", token_digest: "same")
    assert_not dup.valid?
    assert_includes dup.errors[:token_digest], "has already been taken"
  end

  test "active scope returns only active tokens" do
    TokenGate.create!(name: "active-one")
    TokenGate.create!(name: "revoked-one")
    TokenGate.revoke!("revoked-one")

    names = TokenGate::ApiToken.active.map(&:name)
    assert_includes names, "active-one"
    assert_not_includes names, "revoked-one"
  end

  test "expired scope returns only expired tokens" do
    TokenGate.create!(name: "valid", expires_at: 1.day.from_now)
    record, _ = TokenGate.create!(name: "old")
    record.update_column(:expires_at, 1.day.ago)

    names = TokenGate::ApiToken.expired.map(&:name)
    assert_includes names, "old"
    assert_not_includes names, "valid"
  end

  test "expired? returns true when past expires_at" do
    record, _ = TokenGate.create!(name: "exp")
    record.update_column(:expires_at, 1.hour.ago)

    assert record.expired?
  end

  test "expired? returns false when no expires_at" do
    record, _ = TokenGate.create!(name: "noexp")
    assert_not record.expired?
  end

  test "revoked? returns true when inactive" do
    record, _ = TokenGate.create!(name: "rev")
    record.update!(active: false)

    assert record.revoked?
  end

  test "revoked? returns false when active" do
    record, _ = TokenGate.create!(name: "act")
    assert_not record.revoked?
  end
end
