# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Entry
        ##
        # Entry that represents a resource group
        #
        class ResourceGroup < ::Gitlab::Config::Entry::Node
          include ::Gitlab::Config::Entry::Configurable

          ALLOWED_KEYS = %i[key process_mode].freeze

          validations do
            validates :config, hash_or_string: true

            validates :key, presence: true
            validates :key,
              type: {
                with: String,
                message: Gitlab::Regex.resource_group_key_regex_message
              }

            validates :key,
              format: {
                with: Gitlab::Regex.resource_group_key_regex,
                message: Gitlab::Regex.resource_group_key_regex_message
              }

            with_options if: :hash? do
              validates :config, allowed_keys: ALLOWED_KEYS

              with_options allow_nil: true do
                validates :process_mode,
                  type: String,
                  inclusion: {
                    in: %w[unordered oldest_first newest_first],
                    message: 'should be "unordered", "oldest_first" or "newest_first"'
                  }
              end
            end
          end

          def hash?
            @config.is_a?(Hash)
          end

          def string?
            @config.is_a?(String)
          end

          def key
            value[:key]
          end

          def process_mode
            value[:process_mode]
          end

          def value
            case @config
            when String then { key: @config }
            when Hash then
              @config[:process_mode] = 'oldest_first' unless @config.key?(:process_mode)
              @config
            else {}
            end
          end

          def skip_config_hash_validation?
            true
          end
        end
      end
    end
  end
end
