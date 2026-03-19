# frozen_string_literal: true

module TokenGate
  module Controller
    module Authenticatable
      extend ActiveSupport::Concern

      included do
        before_action :authenticate_api_token!
      end

      private

      def authenticate_api_token!
        raw_token = extract_bearer_token
        @current_api_token = TokenGate.authenticate!(raw_token)
      rescue TokenGate::AuthenticationError => e
        render json: {error: e.message}, status: :unauthorized
      end

      def extract_bearer_token
        header = request.headers["Authorization"].to_s
        header.match(/\ABearer\s+(.+)\z/i)&.captures&.first
      end

      def current_api_token
        @current_api_token
      end
    end
  end
end
