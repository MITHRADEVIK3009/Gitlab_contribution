# frozen_string_literal: true

module Groups
  class EncryptionKeysController < Groups::ApplicationController
    before_action :authorize_admin_group!

    feature_category :pipeline_composition

    def update
      key = @group.group_encryption_keys.build(secret: params[:encryption_key])
      if key.save
        flash[:notice] = s_('GroupSettings|Encryption key was updated for the group')
      else
        flash[:alert] =
          s_('GroupSettings|There was a problem updating the encyrption key. ' \
             'Please make sure it has a minimum length of 32 characters.')
      end

      redirect_to group_settings_ci_cd_path
    end
  end
end
