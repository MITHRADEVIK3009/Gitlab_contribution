# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Entry
        module AwsSsmParameterStore
          ##
          # Entry that represents AWS SSM ParameterStore.
          #
          class Secret < ::Gitlab::Config::Entry::Simplifiable
            strategy :StringStrategy, if: ->(config) { config.is_a?(String) }
            strategy :HashStrategy, if: ->(config) { config.is_a?(Hash) }

            class UnknownStrategy < ::Gitlab::Config::Entry::Node
              def errors
                ["#{location} should be a hash or a string"]
              end
            end

            class StringStrategy < ::Gitlab::Config::Entry::Node
              include ::Gitlab::Config::Entry::Validatable

              validations do
                validates :config, presence: true
                validates :config, type: String
              end

              def value
                {
                  name: config
                }
              end
            end

            class HashStrategy < ::Gitlab::Config::Entry::Node
              include ::Gitlab::Config::Entry::Validatable
              include ::Gitlab::Config::Entry::Attributable

              ALLOWED_KEYS = %i[name region role_arn role_session_name].freeze

              attributes ALLOWED_KEYS

              validations do
                validates :config, type: Hash, allowed_keys: ALLOWED_KEYS
                validates :name, type: String, presence: true
                validates :region, type: String, presence: true, allow_nil: true
                validates :role_arn, type: String, presence: true, allow_nil: true
                validates :role_session_name, type: String, presence: true, allow_nil: true
              end

              def value
                {
                  name: name,
                  region: region,
                  role_arn: role_arn,
                  role_session_name: role_session_name
                }
              end
            end
          end
        end
      end
    end
  end
end
