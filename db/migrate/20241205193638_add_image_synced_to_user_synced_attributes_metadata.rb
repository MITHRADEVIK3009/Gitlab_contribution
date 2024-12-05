# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddImageSyncedToUserSyncedAttributesMetadata < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  def change
    add_column :user_synced_attributes_metadata, :image_synced, :boolean
  end
end
