# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddIndexOnCargoMetadataName < Gitlab::Database::Migration[2.3]
  milestone '18.1'
  disable_ddl_transaction!

  INDEX_NAME = 'packages_cargo_medata_on_name'

  def up
    add_concurrent_index :packages_cargo_metadata, :name, name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :packages_cargo_metadata, name: INDEX_NAME
  end
end
