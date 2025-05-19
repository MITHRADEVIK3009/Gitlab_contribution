# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Entry
        module AWSSecretsManager
          class Secret < ::Gitlab::Config::Entry::Node
            include ::Gitlab::Config::Entry::Validatable
            include ::Gitlab::Config::Entry::Attributable

            ALLOWED_KEYS = %i[secret_id region version_id version_stage].freeze

            attributes ALLOWED_KEYS

            validations do
              # Required fields
              validates :secret_id, type: String, presence: true
              validates :region, type: String, presence: true

              # Optional fields
              validates :version_id, type: String, allow_nil: true
              validates :version_stage, type: String, allow_nil: true
            end

            entry :secret_id, Entry::String,
              description: 'Secret ID of the secret in AWS Secrets Manager.'

            entry :region, Entry::String,
              description: 'AWS region where the secret is stored.'

            entry :version_id, Entry::String,
              description: 'Specific version ID of the secret to retrieve.',
              inherit: false

            entry :version_stage, Entry::String,
              description: 'Stage of the secret version to retrieve (e.g., AWSCURRENT).',
              inherit: false

            def value
              {
                secret_id: secret_id,
                version: version_id,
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
