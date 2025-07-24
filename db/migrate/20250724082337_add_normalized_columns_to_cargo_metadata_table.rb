# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddNormalizedColumnsToCargoMetadataTable < Gitlab::Database::Migration[2.3]
  milestone '18.3'
  disable_ddl_transaction!

  def change
    add_column :packages_cargo_metadata, :normalized_name, :text
    add_column :packages_cargo_metadata, :normalized_version, :text

    add_text_limit :packages_cargo_metadata, :normalized_name, 64
    add_text_limit :packages_cargo_metadata, :normalized_version, 255
  end

  def down
    remove_column :packages_cargo_metadata, :normalized_name, if_exists: true
    remove_column :packages_cargo_metadata, :normalized_version, if_exists: true
  end
end
