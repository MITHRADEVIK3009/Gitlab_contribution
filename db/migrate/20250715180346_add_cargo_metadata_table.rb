# frozen_string_literal: true

class AddCargoMetadataTable < Gitlab::Database::Migration[2.3]
  milestone '18.3'
  disable_ddl_transaction!

  def up
    create_table :packages_cargo_metadata, id: false do |t|
      t.references :package, primary_key: true, index: false, default: nil,
        foreign_key: { to_table: :packages_packages, on_delete: :cascade }, type: :bigint
      t.jsonb :index_content
      t.references :project, foreign_key: { on_delete: :cascade }, index: true, null: false

      t.timestamps_with_timezone null: false
    end
  end

  def down
    drop_table :packages_cargo_metadata
  end
end
