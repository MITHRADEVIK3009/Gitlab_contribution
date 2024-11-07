# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Interpolation
        class Inputs
          class HashInput < BaseInput
            extend ::Gitlab::Utils::Override

            def self.type_name
              'hash'
            end

            override :validate_type
            def validate_type(value, default)
              return if value.is_a?(Hash)

              error("#{default ? 'default' : 'provided'} value is not a hash")
            end
          end
        end
      end
    end
  end
end
