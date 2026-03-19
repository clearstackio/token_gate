# frozen_string_literal: true

module TokenGate
  class ApiToken < ActiveRecord::Base
    self.table_name = "token_gate_api_tokens"

    validates :name, presence: true, uniqueness: true
    validates :token_digest, presence: true, uniqueness: true

    scope :active, -> { where(active: true) }
    scope :expired, -> { where("expires_at IS NOT NULL AND expires_at < ?", Time.current) }

    def expired?
      expires_at.present? && expires_at < Time.current
    end

    def revoked?
      !active
    end
  end
end
