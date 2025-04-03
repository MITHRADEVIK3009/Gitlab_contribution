# frozen_string_literal: true

class AddAvatarSyncedToUserSyncedAtrributesMetadata < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  def change
    add_column :user_synced_attributes_metadata, :avatar_synced, :boolean
  end
end
