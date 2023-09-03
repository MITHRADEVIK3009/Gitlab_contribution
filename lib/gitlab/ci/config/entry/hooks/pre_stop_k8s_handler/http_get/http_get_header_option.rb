# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Entry
        class Hooks
          class PreStopK8sHandler
            class HttpGet
              class HttpGetHeaderOption < ::Gitlab::Config::Entry::Node
                include ::Gitlab::Config::Entry::Configurable
                include ::Gitlab::Config::Entry::Attributable

                REQUIRED_HTTP_HEADERS_OPTIONS = %i[name value].freeze
                # Using a prefix because of `value` attribute
                attributes REQUIRED_HTTP_HEADERS_OPTIONS, prefix: :config

                validations do
                  validates :config, length: { maximum: 2, minimum: 2 }
                  validates :config_name, type: String, presence: true
                  validates :config_value, type: String, presence: true
                end

                def value
                  # Needed since the `Entry::Node` provides `value`
                  {
                    value: config_value.to_s,
                    name: config_name.to_s
                  }.compact
                end
              end
            end
          end
        end
      end
    end
  end
end
