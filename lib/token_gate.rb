# frozen_string_literal: true

require_relative "token_gate/version"
require_relative "token_gate/engine" if defined?(Rails)

module TokenGate
  class Error < StandardError; end
  class AuthenticationError < Error; end
  class TokenExpiredError < AuthenticationError; end
  class TokenRevokedError < AuthenticationError; end

  module Controller
    autoload :Authenticatable, File.expand_path("token_gate/controller/authenticatable", __dir__)
  end

  class << self
    # Generate a new raw token (64-char hex string)
    def generate_token
      SecureRandom.hex(32)
    end

    # Hash a raw token for storage
    def digest(raw_token)
      Digest::SHA256.hexdigest(raw_token.to_s)
    end

    # Create a new token record. Returns [model, raw_token].
    # The raw token is only available at creation time.
    def create!(name:, expires_at: nil)
      raw_token = generate_token
      record = TokenGate::ApiToken.create!(
        name: name,
        token_digest: digest(raw_token),
        active: true,
        expires_at: expires_at
      )
      [record, raw_token]
    end

    # Authenticate a raw token. Returns the ApiToken record or nil.
    def authenticate(raw_token)
      return nil if raw_token.blank?

      record = TokenGate::ApiToken.find_by(
        token_digest: digest(raw_token),
        active: true
      )
      return nil unless record
      return nil if record.expires_at.present? && record.expires_at < Time.current

      record.update_column(:last_used_at, Time.current)
      record
    end

    # Authenticate or raise
    def authenticate!(raw_token)
      raise AuthenticationError, "Invalid or missing API token" if raw_token.blank?

      record = TokenGate::ApiToken.find_by(
        token_digest: digest(raw_token),
        active: true
      )
      raise AuthenticationError, "Invalid or missing API token" unless record

      if record.expires_at.present? && record.expires_at < Time.current
        raise TokenExpiredError, "Token '#{record.name}' has expired"
      end

      record.update_column(:last_used_at, Time.current)
      record
    end

    # Revoke a token by name
    def revoke!(name)
      token = TokenGate::ApiToken.find_by!(name: name)
      token.update!(active: false)
      token
    end

    # List all tokens (never exposes the raw token)
    def list
      TokenGate::ApiToken.order(:name)
    end
  end
end
