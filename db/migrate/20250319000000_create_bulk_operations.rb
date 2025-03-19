# frozen_string_literal: true

class CreateBulkOperations < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    create_table :bulk_operations, id: false do |t|
      t.uuid :uuid, null: false, index: { unique: true }, primary_key: true
      t.references :namespace, null: false, foreign_key: { on_delete: :cascade }, index: true
      t.text :operation_type, null: false, limit: 32
      t.text :target_resource, null: true, limit: 32
      t.integer :status, default: 0, null: false, limit: 2
      t.references :user, null: true, index: true

      t.timestamps_with_timezone
    end
  end
end
