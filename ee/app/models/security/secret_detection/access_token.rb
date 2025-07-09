# frozen_string_literal: true

module Security
  module SecretDetection
    class AccessToken < ::Doorkeeper::AccessToken
      # Used to find multiple tokens (by their hashed value)
      scope :with_token_digests, ->(hashed_tokens) do
        return none if hashed_tokens.blank?

        where(token: hashed_tokens)
      end

      # Hashes raw token
      def self.encode(raw_token_value)
        ::Gitlab::DoorkeeperSecretStoring::Token::Pbkdf2Sha512.transform_secret(raw_token_value)
      end
    end
  end
end
