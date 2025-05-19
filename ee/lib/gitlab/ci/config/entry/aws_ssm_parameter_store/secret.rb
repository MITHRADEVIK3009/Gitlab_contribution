# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Entry
        module AwsSsmParameterStore
          class Secret < ::Gitlab::Config::Entry::Node
            include ::Gitlab::Config::Entry::Validatable
            include ::Gitlab::Config::Entry::Attributable

            ALLOWED_KEYS = %i[name region with_decryption].freeze

            attributes ALLOWED_KEYS

            validations do
              validates :config, type: Hash, allowed_keys: ALLOWED_KEYS
              validates :name, type: String, presence: true
              validates :region, type: String, presence: true
            end

            def value
              {
                name: name,
                region: region
              }
            end
          end
        end
      end
    end
  end
end
