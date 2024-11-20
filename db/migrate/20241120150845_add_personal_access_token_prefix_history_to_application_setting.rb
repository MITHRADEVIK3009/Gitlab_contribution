# frozen_string_literal: true

class AddPersonalAccessTokenPrefixHistoryToApplicationSetting < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  def change
    add_column :application_settings, :personal_access_token_prefix_history, :text, array: true, default: []
  end
end
