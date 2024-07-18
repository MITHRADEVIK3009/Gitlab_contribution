# frozen_string_literal: true

# Provides a base class for Admin controllers to subclass
#
# Automatically sets the layout and ensures an administrator is logged in
class Admin::ApplicationController < ApplicationController
  include EnforcesAdminAuthentication

  before_action :check_current_user_auth_mode

  layout 'admin'

  def check_current_user_auth_mode
    return if Feature.disabled?(:omniauth_step_up_auth_for_admin_mode, current_user)

    auth_mode_metadata = current_user_mode.get_auth_mode_metadata
    return if auth_mode_metadata.blank? || auth_mode_metadata[:provider].blank?

    step_up_auth_errors = []

    expected_included_id_token_claims = expected_included_id_token_claims(auth_mode_metadata[:provider], :admin_mode)
    if expected_included_id_token_claims.present? && !included_id_token_claims_deep_included_in_session_data?(
      session_data: auth_mode_metadata[:provider_id_token],
      included_extra_values: expected_included_id_token_claims)
      step_up_auth_errors << format(
        _(
          'Re-authentication requires step-up authentication. ' \
            'Given id token claims: %{given_id_token_claims} . ' \
            'Expected included id token claims: %{expected_included_id_token_claims}'
        ),
        given_id_token_claims: auth_mode_metadata[:provider_id_token].to_h,
        expected_included_id_token_claims: expected_included_id_token_claims.to_h
      )
    end

    if step_up_auth_errors.present?
      current_user_mode.disable_admin_mode!
      redirect_to(new_admin_session_path, notice: step_up_auth_errors.join("\n"))
      return
    end

    expected_required_id_token_claims = expected_required_id_token_claims(auth_mode_metadata[:provider], :admin_mode)
    if expected_required_id_token_claims.present? && !required_extra_values_included_in_session_data?(
      session_data: auth_mode_metadata[:provider_id_token],
      required_extra_values: expected_required_id_token_claims)
      step_up_auth_errors << format(
        _(
          'Re-authentication with authentication context required. ' \
            'Given id token claims: %{given_id_token_claims} . ' \
            'Expected required id token claims: %{expected_required_id_token_claims}'
        ),
        given_id_token_claims: auth_mode_metadata[:provider_id_token].to_h,
        expected_required_id_token_claims: expected_required_id_token_claims.to_h
      )
    end

    return if step_up_auth_errors.blank?

    current_user_mode.disable_admin_mode!
    redirect_to(new_admin_session_path, notice: step_up_auth_errors.join("\n"))
  end

  private

  def expected_required_id_token_claims(provider_name, scope)
    provider_config = Gitlab::Auth::OAuth::Provider.config_for(provider_name)
    provider_config_for_scope = provider_config.fetch('step_up_auth', {})[scope]

    provider_config_for_scope&.dig('enabled') &&
      provider_config_for_scope.dig('id_token', 'required')
  end

  def expected_included_id_token_claims(provider_name, scope)
    provider_config = Gitlab::Auth::OAuth::Provider.config_for(provider_name)
    provider_config_for_scope = provider_config.fetch('step_up_auth', {})[scope]

    return {} unless provider_config_for_scope&.dig('enabled')

    provider_config_for_scope&.dig('id_token', 'included')
  end

  def required_extra_values_included_in_session_data?(session_data:, required_extra_values:)
    session_data = {} if session_data.blank?
    required_extra_values = {} if required_extra_values.blank?

    session_data >= required_extra_values
  end

  def included_id_token_claims_deep_included_in_session_data?(session_data:, included_extra_values:)
    session_data = {} if session_data.blank?
    included_extra_values = {} if included_extra_values.blank?

    included_extra_values.to_h.all? do |key, value|
      session_data_value = session_data[key] || {}

      next Array.wrap(value).any? { |i| session_data_value.include?(i) } if value.is_a?(Array) || value.is_a?(String)
      next value.to_a.any? { |i| session_data_value.include?(i) } if value.is_a?(Hash)

      true
    end
  end
end

Admin::ApplicationController.prepend_mod_with('Admin::ApplicationController')
