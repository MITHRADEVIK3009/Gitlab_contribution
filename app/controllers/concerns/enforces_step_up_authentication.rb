# frozen_string_literal: true

# == EnforcesStepUpAuthentication
#
# Controller concern to enforce step-up authentication requirements
module EnforcesStepUpAuthentication
  extend ActiveSupport::Concern

  included do
    before_action :check_current_user_auth_mode, except: [:route_not_found] # rubocop:disable Rails/LexicallyScopedActionFilter -- As part of the POC
  end

  def check_current_user_auth_mode
    namespace = step_up_auth_protected_namespace

    return if Feature.disabled?(:omniauth_step_up_auth_for_group_scope, namespace)

    return if namespace.blank? || namespace.require_step_up_authentication_through_omniauth_provider.blank?

    auth_mode_metadata = Gitlab::Auth::CurrentUserMode.new(current_user, request.session).get_auth_mode_metadata

    return unless auth_mode_metadata[:provider] == namespace.require_step_up_authentication_through_omniauth_provider

    required_omniauth_provider = namespace.require_step_up_authentication_through_omniauth_provider

    step_up_auth_errors = []

    expected_included_id_token_claims = expected_included_id_token_claims(required_omniauth_provider, :group_scope)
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

    expected_required_id_token_claims = expected_required_id_token_claims(required_omniauth_provider, :group_scope)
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

    # Include the information where to redirect after the successful step-up authentication
    store_location_for(:redirect, request.fullpath)

    redirect_to(new_admin_session_path, notice: step_up_auth_errors.join("\n"))
  end

  def step_up_auth_protected_namespace
    raise 'Not implemented'
  end

  def expected_required_id_token_claims(provider_name, scope)
    provider_config = Gitlab::Auth::OAuth::Provider.config_for(provider_name)
    provider_config_for_scope = provider_config.fetch('step_up_auth', {})[scope]

    provider_config_for_scope&.dig('id_token', 'required')
  end

  def expected_included_id_token_claims(provider_name, scope)
    provider_config = Gitlab::Auth::OAuth::Provider.config_for(provider_name)
    provider_config_for_scope = provider_config.fetch('step_up_auth', {})[scope]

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
      session_data_value = session_data[key]

      next Array.wrap(value).any? { |i| session_data_value.include?(i) } if value.is_a?(Array) || value.is_a?(String)
      next value.to_a.any? { |i| session_data_value.include?(i) } if value.is_a?(Hash)

      true
    end
  end
end
