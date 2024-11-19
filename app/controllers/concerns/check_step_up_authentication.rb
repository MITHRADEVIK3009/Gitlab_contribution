# frozen_string_literal: true

# == EnforcesStepUpAuthentication
#
# Controller concern to enforce step-up authentication requirements
module CheckStepUpAuthentication
  extend ActiveSupport::Concern

  def expected_required_id_token_claims(provider_name, scope)
    Gitlab::Auth::OAuth::Provider.config_for(provider_name)&.dig('step_up_auth', scope, 'id_token', 'required')
  end

  def expected_included_id_token_claims(provider_name, scope)
    Gitlab::Auth::OAuth::Provider.config_for(provider_name)&.dig('step_up_auth', scope, 'id_token', 'included')
  end

  def required_id_token_claims_in_session_data?(session_data:, required_extra_values:)
    session_data = {} if session_data.blank?
    return false if required_extra_values.blank?

    session_data >= required_extra_values
  end

  def included_id_token_claims_deep_included_in_session_data?(session_data:, included_extra_values:)
    session_data = {} if session_data.blank?
    return false if included_extra_values.blank?

    included_extra_values.to_h.all? do |key, value|
      session_data_value = session_data[key]

      next Array.wrap(value).any? { |i| session_data_value.include?(i) } if value.is_a?(Array) || value.is_a?(String)
      next value.to_a.any? { |i| session_data_value.include?(i) } if value.is_a?(Hash)

      true
    end
  end
end
