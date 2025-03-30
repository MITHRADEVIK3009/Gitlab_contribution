# frozen_string_literal: true

class CreateNotesBulkOperations < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  def change
    create_table :notes_bulk_operations, id: false do |t|
      t.uuid :uuid, null: false, index: { unique: true }, primary_key: true
      t.bigint :namespace_id, null: false
      t.bigint :user_id, null: true

      t.integer :operation_type, default: 0, null: false, limit: 2
      t.integer :status, default: 0, null: false, limit: 2

      t.timestamps_with_timezone
    end
  end
end
