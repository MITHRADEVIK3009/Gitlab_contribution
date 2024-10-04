# frozen_string_literal: true

class Profiles::PasskeysController < Profiles::ApplicationController
  def new
    setup_passkey_registration
  end

  def create
    passkey = WebAuthn::Credential.from_create(Gitlab::Json.parse(device_registration_params[:response]))

    passkey.verify(session[:creation_challenge], user_verification: true)

    if current_user.passkeys.create(
        credential_xid: passkey.id,
        name: device_registration_params[:name],
        public_key: passkey.public_key,
        counter: passkey.sign_count
    )
      redirect_to profile_account_path, notice: _("Your Passkey was registered!")
    else
      setup_passkey_registration

      flash[:notice] = _("There was an error creating your Passkey.")
      render :new
    end
  rescue WebAuthn::Error => e
    setup_passkey_registration

    flash[:notice] = _("There was an error creating your Passkey.")
    render :new
  ensure
    session.delete(:creation_challenge)
  end

  def destroy
    current_user.passkeys.destroy(params[:id])

    redirect_to profile_account_path, notice: _("Your Passkey was removed.")
  end

  private

  def setup_passkey_registration
    current_user.user_detail.update!(webauthn_xid: WebAuthn.generate_user_id) unless current_user.webauthn_xid

    passkey_creation_options = WebAuthn::Credential.options_for_create(
      user: {
        id: current_user.webauthn_xid,
        name: current_user.username
      },
      exclude: current_user.passkeys.pluck(:credential_xid),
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
    params.require(:device_registration).permit(:response, :name)
  end
end
