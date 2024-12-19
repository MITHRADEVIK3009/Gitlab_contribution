# frozen_string_literal: true

if Gitlab::Auth::Ldap::Config.enabled?
  module OmniAuth::Strategies
    Gitlab::Auth::Ldap::Config.available_servers.each do |server|
      # do not redeclare LDAP
      next if server['provider_name'] == 'ldap'

      const_set(server['provider_class'], Class.new(LDAP))
    end
  end
end

OmniAuth.config.full_host = Gitlab::OmniauthInitializer.full_host

OmniAuth.config.allowed_request_methods = [:post]
# In case of auto sign-in, the GET method is used (users don't get to click on a button)
OmniAuth.config.allowed_request_methods << :get if Gitlab.config.omniauth.auto_sign_in_with_provider.present?
OmniAuth.config.request_validation_phase do |env|
  Gitlab::RequestForgeryProtection.call(env)
end

OmniAuth.config.logger = Gitlab::AppLogger

omniauth_login_counter =
  Gitlab::Metrics.counter(
    :gitlab_omniauth_login_total,
    'Counter of initiated OmniAuth login attempts')

OmniAuth.config.before_request_phase do |env|
  provider = env['omniauth.strategy']&.name
  omniauth_login_counter.increment(omniauth_provider: provider, status: 'initiated')

  # TODO: Extract in step-up authentication feature

  # provider = :openid_connect

  step_up_auth_scope = env['rack.request.query_hash']['step_up_auth_scope']
  # TODO: Investigate on a better rack middleware response even though this might explicitely not be necessary here
  # because this before_request_phase is only called for the omniauth strategies.
  next if step_up_auth_scope.blank?

  session = env['rack.session']
  session['omniauth_step_up_auth'] ||= {}
  session['omniauth_step_up_auth'][provider] ||= {}
  session['omniauth_step_up_auth'][provider][:group_scope] ||= {}
  session['omniauth_step_up_auth'][provider][:group_scope][:state] = :requested
end
