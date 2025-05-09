# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Entry
        module AwsSecretsManager
          class Secret < ::Gitlab::Config::Entry::Node
            include ::Gitlab::Config::Entry::Validatable
            include ::Gitlab::Config::Entry::Attributable

            ALLOWED_KEYS = %i[secret_id version_id version_stage region].freeze

            attributes ALLOWED_KEYS

            validations do
              validates :config, type: Hash, allowed_keys: ALLOWED_KEYS
              validate :validate_secret_id
              validate :validate_version_info
              validate :validate_version_info
              validates :region, type: String, allow_nil: true
            end

            def validate_secret_id
              # We have to override the error messages otherwise the '_id' is stripped off
              if secret_id.blank?
                validator.errors.add(:base, "secret_id can't be blank")
                return
              end

              validator.errors.add(:base, "secret_id should be a string") unless secret_id.is_a?(String)
            end

            def validate_version_info
              # We have to override the error messages otherwise the '_id' is stripped off
              validator.errors.add(:base, "version_id should be a string") unless
                version_id.is_a?(String) || version_id.nil?

              validator.errors.add(:base, "version_stage should be a string") unless
                version_stage.is_a?(String) || version_stage.nil?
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
