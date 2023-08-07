# frozen_string_literal: true

module Gitlab
  module Kas
    module Encryptor
      DEFAULT_ENCRYPTED_COOKIE_CIPHER = 'aes-256-gcm'

      def encryptor
        action_dispatch_config = Gitlab::Application.config.action_dispatch
        serializer = ActiveSupport::MessageEncryptor::NullSerializer
        key_generator = ::Gitlab::Application.key_generator

        cipher = action_dispatch_config.encrypted_cookie_cipher || DEFAULT_ENCRYPTED_COOKIE_CIPHER
        salt = action_dispatch_config.authenticated_encrypted_cookie_salt
        key_len = ActiveSupport::MessageEncryptor.key_len(cipher)
        secret = key_generator.generate_key(salt, key_len)

        ActiveSupport::MessageEncryptor.new(secret, cipher: cipher, serializer: serializer)
      end

      module_function :encryptor
    end
  end
end
