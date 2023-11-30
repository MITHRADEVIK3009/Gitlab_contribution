# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Entry
        ##
        # Entry that represents an array of tags.
        #
        class ResourceGroup < ::Gitlab::Config::Entry::Node
          include ::Gitlab::Config::Entry::Validatable

          ALLOWED_KEYS = %i[name process_mode].freeze

          validations do
            validate do
              errors.add(:config, 'should be a hash or a string') unless hash? || string?
            end

            validates :name, presence: true
            validates :name,
              type: {
                with: String,
                message: Gitlab::Regex.resource_group_name_regex_message
              }

            validates :name,
              format: {
                with: Gitlab::Regex.resource_group_name_regex,
                message: Gitlab::Regex.resource_group_name_regex_message
              }

            with_options if: :hash? do
              validates :config, allowed_keys: ALLOWED_KEYS

              validates :process_mode,
                type: String,
                inclusion: {
                  in: %w[unordered oldest_first newest_first],
                  message: 'should be "unordered", "oldest_first" or "newest_first"'
                }
            end
          end

          def hash?
            @config.is_a?(Hash)
          end

          def string?
            @config.is_a?(String)
          end

          def name
            value[:name]
          end

          def process_mode
            value[:process_mode]
          end

          def value
            case @config
            when String then { name: @config, process_mode: 'oldest_first' }
            when Hash then @config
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
