# frozen_string_literal: true

require "test_helper"

class ProtectedController < ActionController::API
  include TokenGate::Controller::Authenticatable
  skip_before_action :authenticate_api_token!, only: [:open]

  def show
    render json: { name: current_api_token.name }
  end

  def open
    render json: { message: "public" }
  end
end

class AuthenticatableTest < ActionDispatch::IntegrationTest
  setup do
    @record, @raw_token = TokenGate.create!(name: "ctrl-test")

    Rails.application.routes.draw do
      get "/protected", to: "protected#show"
      get "/open", to: "protected#open"
    end
  end

  teardown do
    Rails.application.routes_reloader.reload!
  end

  test "returns 200 with valid bearer token" do
    get "/protected", headers: { "Authorization" => "Bearer #{@raw_token}" }

    assert_response :ok
    body = JSON.parse(response.body)
    assert_equal "ctrl-test", body["name"]
  end

  test "returns 401 without authorization header" do
    get "/protected"

    assert_response :unauthorized
    body = JSON.parse(response.body)
    assert_match(/Invalid/, body["error"])
  end

  test "returns 401 with invalid token" do
    get "/protected", headers: { "Authorization" => "Bearer bad-token" }

    assert_response :unauthorized
  end

  test "returns 401 with expired token" do
    @record.update_column(:expires_at, 1.hour.ago)

    get "/protected", headers: { "Authorization" => "Bearer #{@raw_token}" }

    assert_response :unauthorized
    body = JSON.parse(response.body)
    assert_match(/expired/, body["error"])
  end

  test "returns 401 with revoked token" do
    TokenGate.revoke!("ctrl-test")

    get "/protected", headers: { "Authorization" => "Bearer #{@raw_token}" }

    assert_response :unauthorized
  end

  test "skip_before_action allows public endpoints" do
    get "/open"

    assert_response :ok
    body = JSON.parse(response.body)
    assert_equal "public", body["message"]
  end

  test "handles malformed authorization header" do
    get "/protected", headers: { "Authorization" => "Token #{@raw_token}" }

    assert_response :unauthorized
  end
end
