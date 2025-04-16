# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Entry
        module AwsSecretsManager
          class Secret < ::Gitlab::Config::Entry::Node
            include ::Gitlab::Config::Entry::Validatable
            include ::Gitlab::Config::Entry::Attributable

            ALLOWED_KEYS = %i[name version_id version_stage region].freeze

            attributes ALLOWED_KEYS

            validations do
              validates :config, type: Hash, allowed_keys: ALLOWED_KEYS
              validates :name, presence: true, type: String
              validates :version_id, type: String, allow_nil: true
              validates :version_stage, type: String, allow_nil: true
              validates :region, type: String, allow_nil: true
            end

            def value
              {
                name: name,
                version_id: version_id,
                version_stage: version_stage,
                region: region
              }
            end
          end
        end
      end
    end
  end
end
