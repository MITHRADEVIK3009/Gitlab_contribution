# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Entry
        class Description < ::Gitlab::Config::Entry::Node
          include ::Gitlab::Config::Entry::Validatable

          DESCRIPTION_LIMIT = 128

          validations do
            validates :config, type: String

            validate do
              if config.is_a?(String) && config.size >= DESCRIPTION_LIMIT
                errors.add(
                  :config, format(
                    "must be equal or less than the limit of %{description_limit} characters",
                    { description_limit: DESCRIPTION_LIMIT })
                )
              end
            end
          end
        end
      end
    end
  end
end
