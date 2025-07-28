# frozen_string_literal: true

class RemoveRedundantProjectIdIndexFromPackagesCargoMetadata < Gitlab::Database::Migration[2.3]
  milestone '18.3'
  disable_ddl_transaction!

  INDEX_NAME = 'index_packages_cargo_metadata_on_project_id'

  def up
    remove_concurrent_index :packages_cargo_metadata, :project_id, name: INDEX_NAME
  end

  def down
    add_concurrent_index :packages_cargo_metadata, :project_id, name: INDEX_NAME
  end
end
