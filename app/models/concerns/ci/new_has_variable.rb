# frozen_string_literal: true

module Ci
  module NewHasVariable
    extend ActiveSupport::Concern
    include Ci::HasVariable

    included do
      attr_encrypted :value,
        mode: :per_attribute_iv,
        algorithm: 'aes-256-gcm',
        key: :encryption_key,
        insecure_mode: false
    end

    def encryption_key
      Settings.attr_encrypted_db_key_base_32
    end
  end
end
