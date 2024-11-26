# frozen_string_literal: true

class SessionAddSessionExpireFromCreation < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.7'

  def up
    with_lock_retries do
      add_column :application_settings, :session_expire_from_init, :boolean, default: false, null: false,
        if_not_exists: true
    end
  end

  def down
    with_lock_retries do
      remove_column :application_settings, :session_expire_from_init, if_exists: true
    end
  end
end
