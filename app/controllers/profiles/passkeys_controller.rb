# frozen_string_literal: true

module Profiles
  class PasskeysController < Profiles::ApplicationController
    before_action :check_feature_flag!

    def new
      setup_passkey_registration
    end

    def create
      passkey = Webauthn::RegisterService.new(
        current_user,
        device_registration_params,
        session[:creation_challenge],
        first_factor: true
      ).execute

      if passkey.persisted?
        redirect_to profile_account_path, notice: _("Your Passkey was registered!")
      else
        setup_passkey_registration

        flash[:notice] = _("There was an error creating your Passkey.")
        render :new
      end

    ensure
      session.delete(:creation_challenge)
    end

    def destroy
      current_user.passkeys.destroy(destroy_params[:id])

      redirect_to profile_account_path, status: :found, notice: _("Your Passkey was removed.")
    end

    private

    def setup_passkey_registration
      current_user.user_detail.update!(webauthn_xid: WebAuthn.generate_user_id) unless current_user.webauthn_xid

      passkey_creation_options = WebAuthn::Credential.options_for_create(
        user: {
          id: current_user.webauthn_xid,
          name: current_user.username
        },
        exclude: current_user.passkeys.map(&:credential_xid),
        authenticator_selection: {
          resident_key: 'required',
          user_verification: 'required'
        },
        rp: { name: 'GitLab' }
      )

      session[:creation_challenge] = passkey_creation_options.challenge

      gon.push(webauthn: { options: passkey_creation_options })
    end

    def device_registration_params
      params.require(:device_registration).permit(:device_response, :name)
    end

    def destroy_params
      params.permit(:id)
    end

    def check_feature_flag!
      access_denied! unless Feature.enabled?(:passkeys, current_user)
    end
  end
end
