# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Entry
        module AwsSecretsManager
          class Secret < ::Gitlab::Config::Entry::Node
            include ::Gitlab::Config::Entry::Validatable
            include ::Gitlab::Config::Entry::Attributable

            ALLOWED_KEYS = %i[secret_id region version_id version_stage].freeze

            attributes ALLOWED_KEYS

            validations do
              # Required fields
              validates :secret_id, type: String, presence: true

              # Optional fields
              validates :region, type: String, allow_nil: true
              validates :version_id, type: String, allow_nil: true
              validates :version_stage, type: String, allow_nil: true
            end

            def value
              {
                secret_id: secret_id,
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
