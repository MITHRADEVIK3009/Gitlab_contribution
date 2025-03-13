# frozen_string_literal: true

class CreateNotesBulkOperations < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    create_table :notes_bulk_operations do |t|
      t.bigint :bulk_operation_id, null: false
      t.bigint :note_id, null: false

      index_name = 'index_notes_bulk_operations_on_bulk_operation_and_note'
      t.index [:bulk_operation_id, :note_id], unique: true, name: index_name
    end
  end
end
