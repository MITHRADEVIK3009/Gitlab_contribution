# frozen_string_literal: true

module EE
  module AccessTokensHelper
    extend ::Gitlab::Utils::Override

    override :expires_at_field_data
    def expires_at_field_data
      {}
    end
  end
end
