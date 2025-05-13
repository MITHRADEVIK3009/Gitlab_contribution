# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddProjectIdToPackagesCargoMetadata < Gitlab::Database::Migration[2.3]
  milestone '18.0'
  disable_ddl_transaction!

  INDEX_NAME = "index_packages_cargo_metadata_on_project_id"
  def up
    # rubocop:disable Rails/NotNullColumn -- project_id needs to be not null and can't have a default value
    add_column :packages_cargo_metadata, :project_id, :bigint, null: false
    # rubocop:enable Rails/NotNullColumn
    add_concurrent_index :packages_cargo_metadata, :project_id, name: INDEX_NAME
    add_concurrent_foreign_key :packages_cargo_metadata, :projects, on_delete: :cascade, column: :project_id
  end

  def down
    remove_concurrent_index_by_name :packages_cargo_metadata, name: INDEX_NAME
    remove_foreign_key :packages_cargo_metadata, column: :project_id
    remove_column :packages_cargo_metadata, :project_id
  end
end
