# frozen_string_literal: true

class CreateNoteBulkOperations < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    create_table :note_bulk_operations do |t|
      t.uuid :bulk_operation_uuid, null: false
      t.bigint :note_id, null: false
      t.references :namespace, null: false, foreign_key: { on_delete: :cascade }, index: true

      index_name = 'index_note_bulk_operations_on_bulk_operation_and_note'
      t.index [:bulk_operation_uuid, :note_id], unique: true, name: index_name
    end
  end
end
