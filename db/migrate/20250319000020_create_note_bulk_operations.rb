# frozen_string_literal: true

class CreateNoteBulkOperations < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  def change
    create_table :note_bulk_operations do |t|
      t.uuid :bulk_operation_uuid, null: false
      t.bigint :note_id, null: false
      t.bigint :namespace_id, null: false
    end
  end
end
