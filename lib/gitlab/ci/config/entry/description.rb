# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Entry
        class Description < ::Gitlab::Config::Entry::Node
          include ::Gitlab::Config::Entry::Validatable

          DESCRIPTION_LIMIT = 128

          validations do
            validates :config, 
                      type: String,
                      length: { maximum: DESCRIPTION_LIMIT },
                      allow_nil: true
          end
        end
      end
    end
  end
end
