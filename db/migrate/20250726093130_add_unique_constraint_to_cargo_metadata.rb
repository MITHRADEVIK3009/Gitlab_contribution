# frozen_string_literal: true

class AddUniqueConstraintToCargoMetadata < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.3'

  INDEX_NAME = 'index_cargo_metadata_on_project_normalized_name_version'

  def up
    add_concurrent_index :packages_cargo_metadata,
      [:project_id, :normalized_name, :normalized_version],
      unique: true,
      name: INDEX_NAME
  end

  def down
    remove_concurrent_index :packages_cargo_metadata,
      [:project_id, :normalized_name, :normalized_version],
      name: INDEX_NAME
  end
end
